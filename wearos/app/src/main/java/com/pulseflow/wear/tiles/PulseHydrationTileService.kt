package com.pulseflow.wear.tiles

import androidx.concurrent.futures.CallbackToFutureAdapter
import androidx.wear.protolayout.ActionBuilders
import androidx.wear.protolayout.ColorBuilders.argb
import androidx.wear.protolayout.DimensionBuilders
import androidx.wear.protolayout.LayoutElementBuilders
import androidx.wear.protolayout.ModifiersBuilders
import androidx.wear.protolayout.ResourceBuilders
import androidx.wear.protolayout.TimelineBuilders
import androidx.wear.protolayout.material.ChipColors
import androidx.wear.protolayout.material.CircularProgressIndicator
import androidx.wear.protolayout.material.CompactChip
import androidx.wear.protolayout.material.ProgressIndicatorColors
import androidx.wear.protolayout.material.Text
import androidx.wear.protolayout.material.Typography
import androidx.wear.protolayout.material.layouts.PrimaryLayout
import androidx.wear.tiles.RequestBuilders
import androidx.wear.tiles.TileBuilders
import androidx.wear.tiles.TileService
import com.google.common.util.concurrent.ListenableFuture
import com.pulseflow.wear.MainActivity
import com.pulseflow.wear.data.WellnessStore

/**
 * Active Wear OS Tile built with ProtoLayout (ported from android/wear-os-samples/WearTilesKotlin).
 * NOTE: Avoids deprecated androidx.glance.wear.tiles.GlanceTileService.
 */
class PulseHydrationTileService : TileService() {

    companion object {
        private const val RESOURCES_VERSION = "1"
    }

    override fun onTileRequest(
        requestParams: RequestBuilders.TileRequest
    ): ListenableFuture<TileBuilders.Tile> = CallbackToFutureAdapter.getFuture { completer ->
        val metrics = WellnessStore.loadMetrics(this)
        val deviceParams = requestParams.deviceConfiguration

        val launchAppAction = ActionBuilders.LaunchAction.Builder()
            .setAndroidActivity(
                ActionBuilders.AndroidActivity.Builder()
                    .setClassName(MainActivity::class.java.name)
                    .setPackageName(packageName)
                    .build()
            )
            .build()

        val clickable = ModifiersBuilders.Clickable.Builder()
            .setId("open_pulseflow")
            .setOnClick(launchAppAction)
            .build()

        val contentColumn = LayoutElementBuilders.Column.Builder()
            .setHorizontalAlignment(LayoutElementBuilders.HORIZONTAL_ALIGN_CENTER)
            .addContent(
                Text.Builder(this, "${metrics.hydrationMl} ml")
                    .setTypography(Typography.TYPOGRAPHY_DISPLAY3)
                    .setColor(argb(0xFFF8FAFC.toInt()))
                    .build()
            )
            .addContent(
                Text.Builder(this, "Goal ${metrics.hydrationGoalMl} ml · ${metrics.steps} steps")
                    .setTypography(Typography.TYPOGRAPHY_CAPTION2)
                    .setColor(argb(0xFF94A3B8.toInt()))
                    .build()
            )
            .build()

        val layout = PrimaryLayout.Builder(deviceParams)
            .setPrimaryLabelTextContent(
                Text.Builder(this, "Hydration")
                    .setTypography(Typography.TYPOGRAPHY_CAPTION1)
                    .setColor(argb(0xFF38BDF8.toInt()))
                    .build()
            )
            .setContent(
                LayoutElementBuilders.Box.Builder()
                    .setWidth(DimensionBuilders.expand())
                    .setHeight(DimensionBuilders.expand())
                    .addContent(
                        CircularProgressIndicator.Builder()
                            .setProgress(metrics.hydrationProgress)
                            .setCircularProgressIndicatorColors(
                                ProgressIndicatorColors(
                                    argb(0xFF38BDF8.toInt()),
                                    argb(0x3338BDF8)
                                )
                            )
                            .build()
                    )
                    .addContent(contentColumn)
                    .build()
            )
            .setPrimaryChipContent(
                CompactChip.Builder(this, "Open", clickable, deviceParams)
                    .setChipColors(
                        ChipColors(
                            argb(0xFF38BDF8.toInt()),
                            argb(0xFF000000.toInt())
                        )
                    )
                    .build()
            )
            .build()

        val tile = TileBuilders.Tile.Builder()
            .setResourcesVersion(RESOURCES_VERSION)
            .setFreshnessIntervalMillis(30 * 60 * 1000L)
            .setTileTimeline(
                TimelineBuilders.Timeline.Builder()
                    .addTimelineEntry(
                        TimelineBuilders.TimelineEntry.Builder()
                            .setLayout(
                                LayoutElementBuilders.Layout.Builder()
                                    .setRoot(layout)
                                    .build()
                            )
                            .build()
                    )
                    .build()
            )
            .build()

        completer.set(tile)
        "pulseflow-hydration-tile"
    }

    override fun onTileResourcesRequest(
        requestParams: RequestBuilders.ResourcesRequest
    ): ListenableFuture<ResourceBuilders.Resources> = CallbackToFutureAdapter.getFuture { completer ->
        completer.set(
            ResourceBuilders.Resources.Builder()
                .setVersion(RESOURCES_VERSION)
                .build()
        )
        "pulseflow-hydration-resources"
    }
}
