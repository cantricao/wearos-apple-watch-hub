package com.pulseflow.wear.ui.screens

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.CompactButton
import androidx.wear.compose.material3.FilledTonalButton
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.TimeText
import com.pulseflow.wear.model.BreathPhase
import com.pulseflow.wear.model.BreathSessionState
import com.pulseflow.wear.ui.theme.PulseColors

@Composable
fun BreathTimerScreen(
    state: BreathSessionState,
    onToggle: () -> Unit,
    onReset: () -> Unit,
    onSelectDuration: (Int) -> Unit
) {
    val haptics = LocalHapticFeedback.current
    val targetScale = when {
        !state.isRunning -> 0.58f
        state.currentPhase == BreathPhase.INHALE -> 1.0f
        state.currentPhase == BreathPhase.HOLD -> 0.96f
        else -> 0.55f
    }
    val orbScale by animateFloatAsState(
        targetValue = targetScale,
        animationSpec = tween(durationMillis = 1200),
        label = "breathOrb"
    )

    ScreenScaffold(timeText = { TimeText() }) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 16.dp, vertical = 22.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Box(
                modifier = Modifier.size(68.dp),
                contentAlignment = Alignment.Center
            ) {
                Canvas(modifier = Modifier.fillMaxSize()) {
                    val maxRadius = size.minDimension / 2f
                    drawCircle(
                        color = PulseColors.Breath.copy(alpha = 0.22f),
                        radius = maxRadius
                    )
                    drawCircle(
                        color = PulseColors.Breath.copy(alpha = 0.72f),
                        radius = maxRadius * orbScale
                    )
                }
                Text(
                    text = if (state.isCompleted) "Done" else state.formattedRemaining(),
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.Bold,
                    color = PulseColors.OnSurface
                )
            }

            Spacer(modifier = Modifier.height(6.dp))
            Text(
                text = when {
                    state.isCompleted -> "Session complete"
                    state.isRunning -> state.currentPhase.label
                    else -> "Ready"
                },
                style = MaterialTheme.typography.labelMedium,
                color = PulseColors.Breath
            )

            Spacer(modifier = Modifier.height(8.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                listOf(1, 3, 5).forEach { minutes ->
                    val selected = state.durationMinutes == minutes
                    CompactButton(
                        onClick = { onSelectDuration(minutes) },
                        colors = ButtonDefaults.buttonColors(
                            containerColor = if (selected) PulseColors.Breath else PulseColors.SurfaceVariant,
                            contentColor = if (selected) PulseColors.Background else PulseColors.OnSurface
                        )
                    ) {
                        Text(text = "${minutes}m", style = MaterialTheme.typography.labelSmall)
                    }
                }
            }

            Spacer(modifier = Modifier.height(8.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(
                    onClick = {
                        haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                        onToggle()
                    },
                    colors = ButtonDefaults.buttonColors(
                        containerColor = PulseColors.Breath,
                        contentColor = PulseColors.Background
                    )
                ) {
                    Text(
                        text = if (state.isRunning) "Pause" else "Start",
                        style = MaterialTheme.typography.labelMedium,
                        fontWeight = FontWeight.SemiBold
                    )
                }
                FilledTonalButton(
                    onClick = onReset,
                    colors = ButtonDefaults.filledTonalButtonColors(
                        containerColor = PulseColors.SurfaceVariant
                    )
                ) {
                    Text(
                        text = "Reset",
                        style = MaterialTheme.typography.labelMedium,
                        color = PulseColors.OnSurface
                    )
                }
            }
        }
    }
}
