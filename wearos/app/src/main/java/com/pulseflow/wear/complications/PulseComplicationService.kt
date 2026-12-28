package com.pulseflow.wear.complications

import android.app.PendingIntent
import android.content.Intent
import android.graphics.drawable.Icon
import androidx.wear.watchface.complications.data.ComplicationData
import androidx.wear.watchface.complications.data.ComplicationType
import androidx.wear.watchface.complications.data.MonochromaticImage
import androidx.wear.watchface.complications.data.PlainComplicationText
import androidx.wear.watchface.complications.data.RangedValueComplicationData
import androidx.wear.watchface.complications.data.ShortTextComplicationData
import androidx.wear.watchface.complications.datasource.ComplicationRequest
import androidx.wear.watchface.complications.datasource.SuspendingComplicationDataSourceService
import com.pulseflow.wear.MainActivity
import com.pulseflow.wear.R
import com.pulseflow.wear.data.WellnessStore

/**
 * Active Wear OS Complication Data Source (ported from android/wear-os-samples/Complications)
 * exposing live hydration progress as SHORT_TEXT and RANGED_VALUE complications.
 */
class PulseComplicationService : SuspendingComplicationDataSourceService() {

    override fun getPreviewData(type: ComplicationType): ComplicationData? {
        return when (type) {
            ComplicationType.SHORT_TEXT -> buildShortText(1250, 2000, null)
            ComplicationType.RANGED_VALUE -> buildRangedValue(1250, 2000, null)
            else -> null
        }
    }

    override suspend fun onComplicationRequest(request: ComplicationRequest): ComplicationData? {
        val metrics = WellnessStore.loadMetrics(this)
        val launchIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return when (request.complicationType) {
            ComplicationType.SHORT_TEXT ->
                buildShortText(metrics.hydrationMl, metrics.hydrationGoalMl, launchIntent)
            ComplicationType.RANGED_VALUE ->
                buildRangedValue(metrics.hydrationMl, metrics.hydrationGoalMl, launchIntent)
            else -> null
        }
    }

    private fun buildShortText(
        hydrationMl: Int,
        goalMl: Int,
        tapAction: PendingIntent?
    ): ShortTextComplicationData {
        val liters = String.format("%.1fL", hydrationMl / 1000f)
        val desc = PlainComplicationText.Builder("Hydration $hydrationMl of $goalMl ml").build()
        return ShortTextComplicationData.Builder(
            text = PlainComplicationText.Builder(liters).build(),
            contentDescription = desc
        )
            .setMonochromaticImage(
                MonochromaticImage.Builder(
                    Icon.createWithResource(this, R.drawable.ic_water_drop)
                ).build()
            )
            .setTapAction(tapAction)
            .build()
    }

    private fun buildRangedValue(
        hydrationMl: Int,
        goalMl: Int,
        tapAction: PendingIntent?
    ): RangedValueComplicationData {
        val clampedValue = hydrationMl.toFloat().coerceIn(0f, goalMl.toFloat().coerceAtLeast(1f))
        val liters = String.format("%.1fL", hydrationMl / 1000f)
        val desc = PlainComplicationText.Builder("Hydration $hydrationMl of $goalMl ml").build()
        return RangedValueComplicationData.Builder(
            value = clampedValue,
            min = 0f,
            max = goalMl.toFloat().coerceAtLeast(1f),
            contentDescription = desc
        )
            .setText(PlainComplicationText.Builder(liters).build())
            .setMonochromaticImage(
                MonochromaticImage.Builder(
                    Icon.createWithResource(this, R.drawable.ic_water_drop)
                ).build()
            )
            .setTapAction(tapAction)
            .build()
    }
}
