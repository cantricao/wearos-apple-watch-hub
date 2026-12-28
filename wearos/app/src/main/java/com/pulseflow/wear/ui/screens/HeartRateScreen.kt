package com.pulseflow.wear.ui.screens

import android.Manifest
import android.content.pm.PackageManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import androidx.wear.compose.material3.Icon
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.TimeText
import com.pulseflow.wear.R
import com.pulseflow.wear.model.DailyMetrics
import com.pulseflow.wear.ui.theme.PulseColors

@Composable
fun HeartRateScreen(
    metrics: DailyMetrics,
    sensorSource: String,
    onStartMonitoring: () -> Unit,
    onStopMonitoring: () -> Unit
) {
    val context = LocalContext.current
    val permissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestPermission()
    ) { _ ->
        onStopMonitoring()
        onStartMonitoring()
    }

    LaunchedEffect(Unit) {
        if (ContextCompat.checkSelfPermission(context, Manifest.permission.BODY_SENSORS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            permissionLauncher.launch(Manifest.permission.BODY_SENSORS)
        }
    }

    DisposableEffect(Unit) {
        onStartMonitoring()
        onDispose { onStopMonitoring() }
    }

    val pulseTransition = rememberInfiniteTransition(label = "pulse")
    val heartScale by pulseTransition.animateFloat(
        initialValue = 0.92f,
        targetValue = 1.12f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = (60_000 / metrics.heartRateBpm.coerceAtLeast(45))),
            repeatMode = RepeatMode.Reverse
        ),
        label = "heartScale"
    )

    ScreenScaffold(timeText = { TimeText() }) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 20.dp, vertical = 26.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    painter = painterResource(R.drawable.ic_heart),
                    contentDescription = "Heart Rate",
                    tint = PulseColors.HeartRate,
                    modifier = Modifier
                        .size(22.dp)
                        .graphicsLayer {
                            scaleX = heartScale
                            scaleY = heartScale
                        }
                )
                Spacer(modifier = Modifier.width(6.dp))
                Text(
                    text = sensorSource,
                    style = MaterialTheme.typography.labelSmall,
                    color = PulseColors.HeartRate,
                    textAlign = TextAlign.Center
                )
            }

            Spacer(modifier = Modifier.height(6.dp))
            Row(verticalAlignment = Alignment.Bottom) {
                Text(
                    text = metrics.heartRateBpm.toString(),
                    style = MaterialTheme.typography.displayMedium,
                    fontWeight = FontWeight.Bold,
                    color = PulseColors.OnSurface
                )
                Spacer(modifier = Modifier.width(4.dp))
                Text(
                    text = "BPM",
                    style = MaterialTheme.typography.labelMedium,
                    color = PulseColors.OnSurfaceMuted,
                    modifier = Modifier.padding(bottom = 6.dp)
                )
            }

            Text(
                text = "Zone: ${metrics.heartRateZone.label}",
                style = MaterialTheme.typography.bodySmall,
                color = PulseColors.OnSurfaceMuted
            )

            Spacer(modifier = Modifier.height(10.dp))
            HeartRateBarChart(
                samples = metrics.recentHeartRates,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(34.dp)
            )
        }
    }
}

@Composable
private fun HeartRateBarChart(samples: List<Int>, modifier: Modifier = Modifier) {
    val min = (samples.minOrNull() ?: 60) - 6
    val max = (samples.maxOrNull() ?: 80) + 6
    val range = (max - min).coerceAtLeast(1)

    Canvas(modifier = modifier) {
        if (samples.isEmpty()) return@Canvas
        val gap = 6.dp.toPx()
        val barWidth = ((size.width - gap * (samples.size - 1)) / samples.size).coerceAtLeast(4f)
        samples.forEachIndexed { index, bpm ->
            val ratio = ((bpm - min).toFloat() / range.toFloat()).coerceIn(0.18f, 1f)
            val barHeight = size.height * ratio
            val x = index * (barWidth + gap)
            val y = size.height - barHeight
            drawRoundRect(
                color = if (index == samples.lastIndex) {
                    PulseColors.HeartRate
                } else {
                    PulseColors.HeartRate.copy(alpha = 0.42f)
                },
                topLeft = Offset(x, y),
                size = Size(barWidth, barHeight),
                cornerRadius = CornerRadius(4.dp.toPx(), 4.dp.toPx())
            )
        }
    }
}
