package com.pulseflow.wear.data

import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.WearableListenerService

/**
 * Receives companion phone sync messages on `/pulseflow/...` paths.
 */
class PulseWearableListenerService : WearableListenerService() {
    override fun onMessageReceived(messageEvent: MessageEvent) {
        if (messageEvent.path == WearDataLayerManager.MESSAGE_PATH_SYNC) {
            val payload = messageEvent.data.toString(Charsets.UTF_8)
            WellnessStore.saveLastSyncNote(applicationContext, "Received: $payload")
        }
    }
}
