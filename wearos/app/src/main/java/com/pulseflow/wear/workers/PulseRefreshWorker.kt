package com.pulseflow.wear.workers

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import com.pulseflow.wear.data.WearDataLayerManager
import com.pulseflow.wear.data.WellnessStore
import java.util.concurrent.TimeUnit

/**
 * Battery-conscious periodic refresh worker (parity with watchOS `.backgroundTask(.appRefresh)`).
 * Runs every 60 minutes, refreshes watch surfaces, and only wakes the DataLayer radio when
 * local metrics or tasks have changed since the last sync.
 */
class PulseRefreshWorker(
    appContext: Context,
    params: WorkerParameters
) : CoroutineWorker(appContext, params) {

    override suspend fun doWork(): Result {
        if (!WellnessStore.isSyncDirty(applicationContext)) {
            return Result.success()
        }
        val metrics = WellnessStore.loadMetrics(applicationContext)
        val completedTasks = WellnessStore.loadTasksFromDb(applicationContext).count { it.isCompleted }
        WellnessStore.requestSurfaceUpdates(applicationContext)
        val synced = runCatching {
            val status = WearDataLayerManager(applicationContext).syncSnapshot(metrics, completedTasks)
            status.syncedPackets > 0
        }.getOrDefault(false)
        if (synced) {
            WellnessStore.clearSyncDirty(applicationContext)
        }
        return Result.success()
    }

    companion object {
        private const val WORK_NAME = "pulseflow_periodic_refresh"

        fun schedule(context: Context) {
            val request = PeriodicWorkRequestBuilder<PulseRefreshWorker>(60, TimeUnit.MINUTES)
                .build()
            WorkManager.getInstance(context.applicationContext)
                .enqueueUniquePeriodicWork(
                    WORK_NAME,
                    ExistingPeriodicWorkPolicy.KEEP,
                    request
                )
        }
    }
}
