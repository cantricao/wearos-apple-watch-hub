package com.pulseflow.wear.data

import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.WearableListenerService

/**
 * Receives companion phone sync messages, workout plan pushes, and OAuth completion notices.
 */
class PulseWearableListenerService : WearableListenerService() {
    override fun onMessageReceived(messageEvent: MessageEvent) {
        val payload = messageEvent.data.toString(Charsets.UTF_8)
        when (messageEvent.path) {
            WearDataLayerManager.MESSAGE_PATH_SYNC -> {
                WellnessStore.saveLastSyncNote(applicationContext, "Synced: $payload", messageEvent.path)
            }
            "/pulseflow/oauth" -> {
                WellnessStore.saveOAuthStatus(applicationContext, payload)
                WellnessStore.saveLastSyncNote(applicationContext, "OAuth: $payload", messageEvent.path)
            }
            "/pulseflow/workout" -> {
                WellnessStore.saveLastSyncNote(applicationContext, "Workout updated: $payload", messageEvent.path)
            }
        }
    }

    override fun onDataChanged(dataEvents: DataEventBuffer) {
        dataEvents.forEach { event ->
            val path = event.dataItem.uri.path ?: return@forEach
            if (path == "/pulseflow/workout") {
                val map = DataMapItem.fromDataItem(event.dataItem).dataMap
                val name = map.getString("name") ?: "Custom Workout"
                WellnessStore.saveLastSyncNote(applicationContext, "Received workout: $name", path)
            } else if (path == WearDataLayerManager.DATA_PATH_METRICS) {
                val map = DataMapItem.fromDataItem(event.dataItem).dataMap
                val hydration = map.getInt("hydration_ml", -1)
                if (hydration >= 0) {
                    val updated = WellnessStore.loadMetrics(applicationContext).copy(hydrationMl = hydration)
                    WellnessStore.saveMetrics(applicationContext, updated)
                }
            }
        }
    }
}
