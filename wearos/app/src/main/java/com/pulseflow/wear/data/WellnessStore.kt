package com.pulseflow.wear.data

import android.content.ComponentName
import android.content.Context
import androidx.wear.tiles.TileService
import androidx.wear.watchface.complications.datasource.ComplicationDataSourceUpdateRequester
import com.pulseflow.wear.complications.PulseComplicationService
import com.pulseflow.wear.model.DailyMetrics
import com.pulseflow.wear.tiles.PulseHydrationTileService

/**
 * Lightweight shared preferences store so Complications and Tiles can read
 * the latest wellness snapshot even when the Compose UI process is inactive.
 */
object WellnessStore {
    private const val PREFS_NAME = "pulseflow_snapshot"
    private const val KEY_HYDRATION_ML = "hydration_ml"
    private const val KEY_HYDRATION_GOAL_ML = "hydration_goal_ml"
    private const val KEY_STEPS = "steps"
    private const val KEY_HEART_RATE = "heart_rate_bpm"
    private const val KEY_LAST_SYNC_NOTE = "last_sync_note"

    fun saveMetrics(context: Context, metrics: DailyMetrics) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putInt(KEY_HYDRATION_ML, metrics.hydrationMl)
            .putInt(KEY_HYDRATION_GOAL_ML, metrics.hydrationGoalMl)
            .putInt(KEY_STEPS, metrics.steps)
            .putInt(KEY_HEART_RATE, metrics.heartRateBpm)
            .apply()
        requestSurfaceUpdates(context)
    }

    fun loadMetrics(context: Context): DailyMetrics {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val defaults = DailyMetrics()
        return defaults.copy(
            hydrationMl = prefs.getInt(KEY_HYDRATION_ML, defaults.hydrationMl),
            hydrationGoalMl = prefs.getInt(KEY_HYDRATION_GOAL_ML, defaults.hydrationGoalMl),
            steps = prefs.getInt(KEY_STEPS, defaults.steps),
            heartRateBpm = prefs.getInt(KEY_HEART_RATE, defaults.heartRateBpm)
        )
    }

    fun saveLastSyncNote(context: Context, note: String) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_LAST_SYNC_NOTE, note)
            .apply()
    }

    fun loadLastSyncNote(context: Context): String? =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_LAST_SYNC_NOTE, null)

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
