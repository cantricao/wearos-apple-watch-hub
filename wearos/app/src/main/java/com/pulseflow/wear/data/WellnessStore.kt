package com.pulseflow.wear.data

import android.content.ComponentName
import android.content.Context
import androidx.wear.tiles.TileService
import androidx.wear.watchface.complications.datasource.ComplicationDataSourceUpdateRequester
import com.pulseflow.wear.complications.PulseComplicationService
import com.pulseflow.wear.data.local.DailyMetricsEntity
import com.pulseflow.wear.data.local.PulseFlowDatabase
import com.pulseflow.wear.data.local.SyncLogEntity
import com.pulseflow.wear.data.local.WellnessTaskEntity
import com.pulseflow.wear.data.local.WorkoutPlanEntity
import com.pulseflow.wear.model.CustomWorkoutPlan
import com.pulseflow.wear.model.DailyMetrics
import com.pulseflow.wear.model.WellnessTask
import com.pulseflow.wear.tiles.PulseHydrationTileService
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * Dual-layer persistence: writes durable structured data to Room ([PulseFlowDatabase])
 * while maintaining a lightweight SharedPreferences snapshot so Complications and Tiles
 * render synchronously with minimal latency. Tracks a dirty-sync flag so background
 * workers only wake the DataLayer radio when user data actually changes.
 */
object WellnessStore {
    private const val PREFS_NAME = "pulseflow_snapshot"
    private const val KEY_HYDRATION_ML = "hydration_ml"
    private const val KEY_HYDRATION_GOAL_ML = "hydration_goal_ml"
    private const val KEY_STEPS = "steps"
    private const val KEY_ACTIVE_CALORIES = "active_calories"
    private const val KEY_HEART_RATE = "heart_rate_bpm"
    private const val KEY_LAST_SYNC_NOTE = "last_sync_note"
    private const val KEY_LATEST_WORKOUT_NAME = "latest_workout_name"
    private const val KEY_OAUTH_STATUS = "oauth_status"
    private const val KEY_SYNC_DIRTY = "sync_dirty"

    private val ioScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    fun saveMetrics(context: Context, metrics: DailyMetrics, markDirty: Boolean = true) {
        val app = context.applicationContext
        val editor = app.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putInt(KEY_HYDRATION_ML, metrics.hydrationMl)
            .putInt(KEY_HYDRATION_GOAL_ML, metrics.hydrationGoalMl)
            .putInt(KEY_STEPS, metrics.steps)
            .putInt(KEY_ACTIVE_CALORIES, metrics.activeCalories)
            .putInt(KEY_HEART_RATE, metrics.heartRateBpm)
        if (markDirty) editor.putBoolean(KEY_SYNC_DIRTY, true)
        editor.apply()

        ioScope.launch {
            runCatching {
                PulseFlowDatabase.getInstance(app).dao().upsertMetrics(
                    DailyMetricsEntity(
                        steps = metrics.steps,
                        stepGoal = metrics.stepGoal,
                        activeCalories = metrics.activeCalories,
                        calorieGoal = metrics.calorieGoal,
                        hydrationMl = metrics.hydrationMl,
                        hydrationGoalMl = metrics.hydrationGoalMl,
                        heartRateBpm = metrics.heartRateBpm
                    )
                )
            }
        }
        requestSurfaceUpdates(app)
    }

    fun loadMetrics(context: Context): DailyMetrics {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val defaults = DailyMetrics()
        return defaults.copy(
            hydrationMl = prefs.getInt(KEY_HYDRATION_ML, defaults.hydrationMl),
            hydrationGoalMl = prefs.getInt(KEY_HYDRATION_GOAL_ML, defaults.hydrationGoalMl),
            steps = prefs.getInt(KEY_STEPS, defaults.steps),
            activeCalories = prefs.getInt(KEY_ACTIVE_CALORIES, defaults.activeCalories),
            heartRateBpm = prefs.getInt(KEY_HEART_RATE, defaults.heartRateBpm)
        )
    }

    fun saveTasks(context: Context, tasks: List<WellnessTask>, markDirty: Boolean = true) {
        val app = context.applicationContext
        if (markDirty) {
            app.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_SYNC_DIRTY, true)
                .apply()
        }
        ioScope.launch {
            runCatching {
                PulseFlowDatabase.getInstance(app).dao().upsertTasks(
                    tasks.map { WellnessTaskEntity(it.id, it.title, it.isCompleted) }
                )
            }
        }
    }

    suspend fun loadTasksFromDb(context: Context): List<WellnessTask> {
        return runCatching {
            val entities = PulseFlowDatabase.getInstance(context.applicationContext)
                .dao()
                .getTasksOnce()
            if (entities.isEmpty()) {
                val defaults = WellnessTask.defaults()
                saveTasks(context, defaults, markDirty = false)
                defaults
            } else {
                entities.map { WellnessTask(it.id, it.title, it.isCompleted) }
            }
        }.getOrDefault(WellnessTask.defaults())
    }

    suspend fun loadLatestWorkoutNameFromDb(context: Context): String? {
        return runCatching {
            PulseFlowDatabase.getInstance(context.applicationContext)
                .dao()
                .getLatestWorkoutPlan()
                ?.name
        }.getOrNull() ?: loadLatestWorkoutName(context)
    }

    fun saveWorkoutSummary(context: Context, plan: CustomWorkoutPlan) {
        val app = context.applicationContext
        app.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_LATEST_WORKOUT_NAME, plan.name)
            .apply()
        ioScope.launch {
            runCatching {
                PulseFlowDatabase.getInstance(app).dao().upsertWorkoutPlan(
                    WorkoutPlanEntity(
                        id = plan.id,
                        name = plan.name,
                        activityType = plan.activityType,
                        totalMinutes = plan.totalMinutes,
                        summary = "${plan.steps.size} intervals · ${plan.totalMinutes} min"
                    )
                )
            }
        }
    }

    fun isSyncDirty(context: Context): Boolean =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getBoolean(KEY_SYNC_DIRTY, false)

    fun clearSyncDirty(context: Context) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_SYNC_DIRTY, false)
            .apply()
    }

    fun saveLastSyncNote(context: Context, note: String, path: String = "/pulseflow/sync") {
        val app = context.applicationContext
        app.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_LAST_SYNC_NOTE, note)
            .apply()
        ioScope.launch {
            runCatching {
                PulseFlowDatabase.getInstance(app).dao().insertSyncLog(
                    SyncLogEntity(path = path, summary = note)
                )
            }
        }
    }

    fun saveOAuthStatus(context: Context, status: String) {
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_OAUTH_STATUS, status)
            .apply()
    }

    fun loadLastSyncNote(context: Context): String? =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_LAST_SYNC_NOTE, null)

    fun loadLatestWorkoutName(context: Context): String? =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_LATEST_WORKOUT_NAME, null)

    fun loadOAuthStatus(context: Context): String? =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_OAUTH_STATUS, null)

    fun requestSurfaceUpdates(context: Context) {
        runCatching {
            ComplicationDataSourceUpdateRequester
                .create(context, ComponentName(context, PulseComplicationService::class.java))
                .requestUpdateAll()
        }
        runCatching {
            TileService.getUpdater(context)
                .requestUpdate(PulseHydrationTileService::class.java)
        }
    }
}
