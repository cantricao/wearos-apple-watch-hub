package com.pulseflow.phone

import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.WearableListenerService

/**
 * Stores incoming watch snapshots in SharedPreferences so the phone UI displays
 * the latest synced state immediately.
 */
class PhoneWearableListenerService : WearableListenerService() {
    override fun onMessageReceived(messageEvent: MessageEvent) {
        if (messageEvent.path == "/pulseflow/sync") {
            val payload = messageEvent.data.toString(Charsets.UTF_8)
            getSharedPreferences("phone_sync_state", MODE_PRIVATE)
                .edit()
                .putString("last_payload", payload)
                .apply()
        }
    }

    override fun onDataChanged(dataEvents: DataEventBuffer) {
        dataEvents.forEach { event ->
            if (event.dataItem.uri.path == "/pulseflow/metrics") {
                val map = DataMapItem.fromDataItem(event.dataItem).dataMap
                val summary = "Hydration ${map.getInt("hydration_ml")} ml · Steps ${map.getInt("steps")} · HR ${map.getInt("heart_rate_bpm")} BPM"
                getSharedPreferences("phone_sync_state", MODE_PRIVATE)
                    .edit()
                    .putString("last_payload", summary)
                    .apply()
            }
        }
    }
}
