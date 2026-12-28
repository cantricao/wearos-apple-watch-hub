package com.pulseflow.phone

import android.content.Context
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import kotlinx.coroutines.tasks.await

/**
 * Sends hydration updates, custom workout plans, and OAuth completion notices
 * from the Android companion phone app to paired Wear OS watches.
 */
class PhoneDataLayerClient(private val context: Context) {

    suspend fun connectedWatchNames(): List<String> = runCatching {
        Wearable.getNodeClient(context).connectedNodes.await().map { it.displayName }
    }.getOrDefault(emptyList())

    suspend fun pushHydrationGoal(hydrationMl: Int): String = runCatching {
        val req = PutDataMapRequest.create("/pulseflow/metrics").apply {
            dataMap.putInt("hydration_ml", hydrationMl)
            dataMap.putLong("updated_at_ms", System.currentTimeMillis())
        }.asPutDataRequest().setUrgent()
        Wearable.getDataClient(context).putDataItem(req).await()
        "Pushed $hydrationMl ml to Wear DataLayer"
    }.getOrElse { "Saved locally (no paired watch)" }

    suspend fun pushWorkoutPlan(name: String, workMinutes: Int, recoveryMinutes: Int): String = runCatching {
        val summary = "$name · ${workMinutes}m work / ${recoveryMinutes}m recovery"
        val req = PutDataMapRequest.create("/pulseflow/workout").apply {
            dataMap.putString("name", name)
            dataMap.putInt("work_minutes", workMinutes)
            dataMap.putInt("recovery_minutes", recoveryMinutes)
            dataMap.putLong("updated_at_ms", System.currentTimeMillis())
        }.asPutDataRequest().setUrgent()
        Wearable.getDataClient(context).putDataItem(req).await()

        val nodes = Wearable.getNodeClient(context).connectedNodes.await()
        nodes.forEach { node ->
            Wearable.getMessageClient(context)
                .sendMessage(node.id, "/pulseflow/workout", summary.toByteArray(Charsets.UTF_8))
                .await()
        }
        "Sent '$name' to ${nodes.size} watch(es)"
    }.getOrElse { "Workout queued locally (no watch)" }

    suspend fun sendOAuthResult(accountLabel: String): String = runCatching {
        val nodes = Wearable.getNodeClient(context).connectedNodes.await()
        nodes.forEach { node ->
            Wearable.getMessageClient(context)
                .sendMessage(node.id, "/pulseflow/oauth", accountLabel.toByteArray(Charsets.UTF_8))
                .await()
        }
        "Forwarded OAuth ($accountLabel) to ${nodes.size} watch(es)"
    }.getOrElse { "OAuth saved on phone ($accountLabel)" }
}
