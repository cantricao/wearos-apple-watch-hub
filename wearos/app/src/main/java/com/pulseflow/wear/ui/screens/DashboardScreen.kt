package com.pulseflow.wear.ui.screens

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.wear.compose.foundation.lazy.TransformingLazyColumn
import androidx.wear.compose.foundation.lazy.rememberTransformingLazyColumnState
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.FilledTonalButton
import androidx.wear.compose.material3.Icon
import androidx.wear.compose.material3.ListHeader
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.TimeText
import com.pulseflow.wear.R
import com.pulseflow.wear.model.DailyMetrics
import com.pulseflow.wear.ui.theme.PulseColors

@Composable
fun DashboardScreen(
    metrics: DailyMetrics,
    completedTasks: Int,
    totalTasks: Int,
    workoutName: String,
    syncLabel: String,
    onOpenHydration: () -> Unit,
    onOpenBreath: () -> Unit,
    onOpenHeartRate: () -> Unit,
    onOpenTasks: () -> Unit,
    onOpenWorkout: () -> Unit,
    onOpenVoiceNote: () -> Unit,
    onOpenConnect: () -> Unit
) {
    val listState = rememberTransformingLazyColumnState()

    ScreenScaffold(
        scrollState = listState,
        timeText = { TimeText() }
    ) {
        TransformingLazyColumn(
            state = listState,
            contentPadding = PaddingValues(horizontal = 12.dp, vertical = 28.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp),
            modifier = Modifier.fillMaxSize()
        ) {
            item {
                Column(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    ActivityRings(
                        stepProgress = metrics.stepProgress,
                        calorieProgress = metrics.calorieProgress,
                        hydrationProgress = metrics.hydrationProgress,
                        steps = metrics.steps
                    )
                    Spacer(modifier = Modifier.height(6.dp))
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(10.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        RingStat(color = PulseColors.Steps, label = "${metrics.steps}")
                        RingStat(color = PulseColors.Calories, label = "${metrics.activeCalories} kcal")
                    }
                }
            }

            item {
                ListHeader {
                    Text(
                        text = "PulseFlow",
                        style = MaterialTheme.typography.titleSmall,
                        color = PulseColors.OnSurfaceMuted
                    )
                }
            }

            item {
                QuickNavButton(
                    iconRes = R.drawable.ic_water_drop,
                    iconTint = PulseColors.Hydration,
                    title = "Hydration",
                    subtitle = "${metrics.hydrationMl} / ${metrics.hydrationGoalMl} ml",
                    onClick = onOpenHydration
                )
            }

            item {
                QuickNavButton(
                    iconRes = R.drawable.ic_check,
                    iconTint = PulseColors.Steps,
                    title = "Daily Habits",
                    subtitle = "$completedTasks / $totalTasks complete",
                    onClick = onOpenTasks
                )
            }

            item {
                QuickNavButton(
                    iconRes = R.drawable.ic_workout,
                    iconTint = PulseColors.Calories,
                    title = "Workout Plan",
                    subtitle = workoutName,
                    onClick = onOpenWorkout
                )
            }

            item {
                QuickNavButton(
                    iconRes = R.drawable.ic_breath,
                    iconTint = PulseColors.Breath,
                    title = "Breathe",
                    subtitle = "Guided box timer",
                    onClick = onOpenBreath
                )
            }

            item {
                QuickNavButton(
                    iconRes = R.drawable.ic_heart,
                    iconTint = PulseColors.HeartRate,
                    title = "Heart Rate",
                    subtitle = "${metrics.heartRateBpm} BPM · ${metrics.heartRateZone.label}",
                    onClick = onOpenHeartRate
                )
            }

            item {
                QuickNavButton(
                    iconRes = R.drawable.ic_mic,
                    iconTint = PulseColors.Steps,
                    title = "Voice Note",
                    subtitle = "Quick audio memo",
                    onClick = onOpenVoiceNote
                )
            }

            item {
                QuickNavButton(
                    iconRes = R.drawable.ic_sync,
                    iconTint = PulseColors.Hydration,
                    title = "Connect",
                    subtitle = "$syncLabel · OAuth & WFF",
                    onClick = onOpenConnect
                )
            }
        }
    }
}

@Composable
private fun ActivityRings(
    stepProgress: Float,
    calorieProgress: Float,
    hydrationProgress: Float,
    steps: Int
) {
    val summary = "$steps steps, ${(calorieProgress * 100).toInt()} percent calories, ${(hydrationProgress * 100).toInt()} percent hydration"
    Box(
        modifier = Modifier
            .size(108.dp)
            .semantics(mergeDescendants = true) { contentDescription = summary },
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val strokeWidth = 8.dp.toPx()
            val gap = 4.dp.toPx()
            val rings = listOf(
                Triple(0f, stepProgress, PulseColors.Steps),
                Triple(strokeWidth + gap, calorieProgress, PulseColors.Calories),
                Triple((strokeWidth + gap) * 2, hydrationProgress, PulseColors.Hydration)
            )
            rings.forEach { (inset, progress, color) ->
                val pad = strokeWidth / 2f + inset
                val diameter = size.minDimension - pad * 2f
                val topLeft = Offset(pad, pad)
                val arcSize = Size(diameter, diameter)
                drawArc(
                    color = color.copy(alpha = 0.22f),
                    startAngle = -90f,
                    sweepAngle = 360f,
                    useCenter = false,
                    topLeft = topLeft,
                    size = arcSize,
                    style = Stroke(width = strokeWidth, cap = StrokeCap.Round)
                )
                drawArc(
                    color = color,
                    startAngle = -90f,
                    sweepAngle = 360f * progress,
                    useCenter = false,
                    topLeft = topLeft,
                    size = arcSize,
                    style = Stroke(width = strokeWidth, cap = StrokeCap.Round)
                )
            }
        }

        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Text(
                text = steps.toString(),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold,
                color = PulseColors.OnSurface
            )
            Text(
                text = "steps",
                style = MaterialTheme.typography.labelSmall,
                color = PulseColors.OnSurfaceMuted
            )
        }
    }
}

@Composable
private fun RingStat(color: Color, label: String) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Canvas(modifier = Modifier.size(6.dp)) {
            drawCircle(color = color)
        }
        Spacer(modifier = Modifier.width(4.dp))
        Text(
            text = label,
            style = MaterialTheme.typography.labelSmall,
            color = PulseColors.OnSurfaceMuted
        )
    }
}

@Composable
private fun QuickNavButton(
    iconRes: Int,
    iconTint: Color,
    title: String,
    subtitle: String,
    onClick: () -> Unit
) {
    FilledTonalButton(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        colors = ButtonDefaults.filledTonalButtonColors(
            containerColor = PulseColors.Surface
        ),
        icon = {
            Icon(
                painter = painterResource(iconRes),
                contentDescription = null,
                tint = iconTint,
                modifier = Modifier.size(20.dp)
            )
        },
        label = {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall,
                color = PulseColors.OnSurface
            )
        },
        secondaryLabel = {
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = PulseColors.OnSurfaceMuted
            )
        }
    )
}
