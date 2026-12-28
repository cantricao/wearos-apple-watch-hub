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
 * Periodic background refresh worker giving Wear OS parity with watchOS
 * `.backgroundTask(.appRefresh(...))`. Refreshes Complications, Tiles, and DataLayer snapshot.
 */
class PulseRefreshWorker(
    appContext: Context,
    params: WorkerParameters
) : CoroutineWorker(appContext, params) {

    override suspend fun doWork(): Result {
        val metrics = WellnessStore.loadMetrics(applicationContext)
        WellnessStore.requestSurfaceUpdates(applicationContext)
        runCatching {
            WearDataLayerManager(applicationContext).syncSnapshot(metrics, completedTasks = 0)
        }
        return Result.success()
    }

    companion object {
        private const val WORK_NAME = "pulseflow_periodic_refresh"

        fun schedule(context: Context) {
            val request = PeriodicWorkRequestBuilder<PulseRefreshWorker>(30, TimeUnit.MINUTES)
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
