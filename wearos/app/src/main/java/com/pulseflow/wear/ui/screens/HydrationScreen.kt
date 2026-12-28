package com.pulseflow.wear.ui.screens

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.focusable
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
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.rotary.onRotaryScrollEvent
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.CustomAccessibilityAction
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.customActions
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.CircularProgressIndicator
import androidx.wear.compose.material3.FilledTonalButton
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ProgressIndicatorDefaults
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.TimeText
import com.pulseflow.wear.model.DailyMetrics
import com.pulseflow.wear.ui.theme.PulseColors

@Composable
fun HydrationScreen(
    metrics: DailyMetrics,
    onAddCup: () -> Unit,
    onRemoveCup: () -> Unit
) {
    val focusRequester = remember { FocusRequester() }
    val haptics = LocalHapticFeedback.current
    var rotaryAccumulator by remember { mutableFloatStateOf(0f) }

    val animatedProgress by animateFloatAsState(
        targetValue = metrics.hydrationProgress,
        label = "hydrationProgress"
    )

    LaunchedEffect(Unit) {
        focusRequester.requestFocus()
    }

    ScreenScaffold(timeText = { TimeText() }) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .semantics {
                    contentDescription = "Daily hydration"
                    stateDescription = "${metrics.hydrationMl} of ${metrics.hydrationGoalMl} milliliters"
                    customActions = listOf(
                        CustomAccessibilityAction("Add 250 milliliters") {
                            onAddCup()
                            true
                        },
                        CustomAccessibilityAction("Remove 250 milliliters") {
                            onRemoveCup()
                            true
                        }
                    )
                }
                .onRotaryScrollEvent { event ->
                    rotaryAccumulator += event.verticalScrollPixels
                    if (rotaryAccumulator >= 40f) {
                        rotaryAccumulator = 0f
                        onAddCup()
                        haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                    } else if (rotaryAccumulator <= -40f) {
                        rotaryAccumulator = 0f
                        onRemoveCup()
                        haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                    }
                    true
                }
                .focusRequester(focusRequester)
                .focusable()
                .padding(10.dp),
            contentAlignment = Alignment.Center
        ) {
            CircularProgressIndicator(
                progress = { animatedProgress },
                modifier = Modifier.fillMaxSize(),
                strokeWidth = 7.dp,
                colors = ProgressIndicatorDefaults.colors(
                    indicatorColor = PulseColors.Hydration,
                    trackColor = PulseColors.Hydration.copy(alpha = 0.2f)
                )
            )

            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center
            ) {
                Text(
                    text = "Hydration",
                    style = MaterialTheme.typography.labelSmall,
                    color = PulseColors.Hydration
                )
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = "${metrics.hydrationMl} ml",
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Bold,
                    color = PulseColors.OnSurface
                )
                Text(
                    text = "of ${metrics.hydrationGoalMl} ml goal",
                    style = MaterialTheme.typography.labelSmall,
                    color = PulseColors.OnSurfaceMuted
                )
                Spacer(modifier = Modifier.height(10.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    FilledTonalButton(
                        onClick = {
                            haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                            onRemoveCup()
                        },
                        modifier = Modifier
                            .size(44.dp)
                            .semantics { contentDescription = "Remove 250 milliliters" },
                        colors = ButtonDefaults.filledTonalButtonColors(
                            containerColor = PulseColors.SurfaceVariant
                        )
                    ) {
                        Text(text = "−", color = PulseColors.OnSurface)
                    }
                    Button(
                        onClick = {
                            haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                            onAddCup()
                        },
                        modifier = Modifier
                            .size(44.dp)
                            .semantics { contentDescription = "Add 250 milliliters" },
                        colors = ButtonDefaults.buttonColors(
                            containerColor = PulseColors.Hydration,
                            contentColor = PulseColors.Background
                        )
                    ) {
                        Text(text = "+", fontWeight = FontWeight.Bold)
                    }
                }
                Spacer(modifier = Modifier.height(6.dp))
                Text(
                    text = "Rotate crown ±250 ml",
                    style = MaterialTheme.typography.labelSmall,
                    color = PulseColors.OnSurfaceMuted
                )
            }
        }
    }
}
