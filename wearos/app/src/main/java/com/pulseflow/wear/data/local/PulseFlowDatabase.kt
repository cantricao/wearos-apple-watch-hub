package com.pulseflow.wear.data.local

import android.content.Context
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase
import kotlinx.coroutines.flow.Flow

@Entity(tableName = "daily_metrics")
data class DailyMetricsEntity(
    @PrimaryKey val id: Int = 1,
    val steps: Int,
    val stepGoal: Int,
    val activeCalories: Int,
    val calorieGoal: Int,
    val hydrationMl: Int,
    val hydrationGoalMl: Int,
    val heartRateBpm: Int,
    val updatedAtMs: Long = System.currentTimeMillis()
)

@Entity(tableName = "wellness_tasks")
data class WellnessTaskEntity(
    @PrimaryKey val id: String,
    val title: String,
    val isCompleted: Boolean
)

@Entity(tableName = "workout_plans")
data class WorkoutPlanEntity(
    @PrimaryKey val id: String,
    val name: String,
    val activityType: String,
    val totalMinutes: Int,
    val summary: String,
    val updatedAtMs: Long = System.currentTimeMillis()
)

@Entity(tableName = "sync_logs")
data class SyncLogEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val path: String,
    val summary: String,
    val createdAtMs: Long = System.currentTimeMillis()
)

@Dao
interface PulseFlowDao {
    @Query("SELECT * FROM daily_metrics WHERE id = 1 LIMIT 1")
    fun observeMetrics(): Flow<DailyMetricsEntity?>

    @Query("SELECT * FROM daily_metrics WHERE id = 1 LIMIT 1")
    suspend fun getMetricsOnce(): DailyMetricsEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertMetrics(entity: DailyMetricsEntity)

    @Query("SELECT * FROM wellness_tasks ORDER BY id ASC")
    fun observeTasks(): Flow<List<WellnessTaskEntity>>

    @Query("SELECT * FROM wellness_tasks ORDER BY id ASC")
    suspend fun getTasksOnce(): List<WellnessTaskEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertTasks(tasks: List<WellnessTaskEntity>)

    @Query("SELECT * FROM workout_plans ORDER BY updatedAtMs DESC LIMIT 1")
    suspend fun getLatestWorkoutPlan(): WorkoutPlanEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertWorkoutPlan(plan: WorkoutPlanEntity)

    @Insert
    suspend fun insertSyncLog(log: SyncLogEntity)
}

@Database(
    entities = [
        DailyMetricsEntity::class,
        WellnessTaskEntity::class,
        WorkoutPlanEntity::class,
        SyncLogEntity::class
    ],
    version = 1,
    exportSchema = false
)
abstract class PulseFlowDatabase : RoomDatabase() {
    abstract fun dao(): PulseFlowDao

    companion object {
        @Volatile
        private var INSTANCE: PulseFlowDatabase? = null

        fun getInstance(context: Context): PulseFlowDatabase {
            return INSTANCE ?: synchronized(this) {
                INSTANCE ?: Room.databaseBuilder(
                    context.applicationContext,
                    PulseFlowDatabase::class.java,
                    "pulseflow_wear.db"
                ).fallbackToDestructiveMigration(dropAllTables = true).build().also { INSTANCE = it }
            }
        }
    }
}
