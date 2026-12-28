package com.pulseflow.wear.data

import android.content.Context
import com.google.android.gms.wearable.CapabilityClient
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import com.pulseflow.wear.model.DailyMetrics
import com.pulseflow.wear.model.SyncStatus
import kotlinx.coroutines.tasks.await

/**
 * Active Wearable DataLayer integration (DataClient, MessageClient, CapabilityClient)
 * ported from android/wear-os-samples/DataLayer with safe fallback on standalone emulators.
 */
class WearDataLayerManager(private val context: Context) {

    companion object {
        const val PHONE_CAPABILITY = "pulseflow_phone"
        const val DATA_PATH_METRICS = "/pulseflow/metrics"
        const val MESSAGE_PATH_SYNC = "/pulseflow/sync"
    }

    suspend fun discoverPhoneNode(): SyncStatus {
        return try {
            val capabilityInfo = Wearable.getCapabilityClient(context)
                .getCapability(PHONE_CAPABILITY, CapabilityClient.FILTER_REACHABLE)
                .await()
            val phoneNode = capabilityInfo.nodes.firstOrNull { it.isNearby }
                ?: capabilityInfo.nodes.firstOrNull()
                ?: Wearable.getNodeClient(context).connectedNodes.await().firstOrNull()

            if (phoneNode != null) {
                SyncStatus(
                    isPhoneConnected = true,
                    nodeName = phoneNode.displayName,
                    statusMessage = "Connected to ${phoneNode.displayName}"
                )
            } else {
                SyncStatus(
                    isPhoneConnected = false,
                    statusMessage = "No paired phone reachable"
                )
            }
        } catch (t: Throwable) {
            SyncStatus(
                isPhoneConnected = false,
                statusMessage = "Play Services Wear API unavailable"
            )
        }
    }

    suspend fun syncSnapshot(metrics: DailyMetrics, completedTasks: Int): SyncStatus {
        val status = discoverPhoneNode()
        return try {
            val dataRequest = PutDataMapRequest.create(DATA_PATH_METRICS).apply {
                dataMap.putInt("hydration_ml", metrics.hydrationMl)
                dataMap.putInt("hydration_goal_ml", metrics.hydrationGoalMl)
                dataMap.putInt("steps", metrics.steps)
                dataMap.putInt("heart_rate_bpm", metrics.heartRateBpm)
                dataMap.putInt("completed_tasks", completedTasks)
                dataMap.putLong("updated_at_ms", System.currentTimeMillis())
            }.asPutDataRequest().setUrgent()

            Wearable.getDataClient(context).putDataItem(dataRequest).await()

            val nodes = Wearable.getNodeClient(context).connectedNodes.await()
            val payload = "hydration=${metrics.hydrationMl};steps=${metrics.steps};tasks=$completedTasks"
                .toByteArray(Charsets.UTF_8)
            var sent = 0
            nodes.forEach { node ->
                Wearable.getMessageClient(context)
                    .sendMessage(node.id, MESSAGE_PATH_SYNC, payload)
                    .await()
                sent++
            }
            WellnessStore.saveLastSyncNote(context, "Synced $sent node(s)")
            status.copy(
                syncedPackets = sent,
                statusMessage = if (sent > 0) "Synced to $sent phone node(s)" else "Queued locally via DataClient"
            )
        } catch (_: Throwable) {
            WellnessStore.saveLastSyncNote(context, "Queued offline")
            status.copy(statusMessage = "Saved locally (offline mode)")
        }
    }
}
