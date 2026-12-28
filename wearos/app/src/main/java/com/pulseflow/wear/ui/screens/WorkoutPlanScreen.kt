package com.pulseflow.wear.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.wear.compose.foundation.lazy.TransformingLazyColumn
import androidx.wear.compose.foundation.lazy.items
import androidx.wear.compose.foundation.lazy.rememberTransformingLazyColumnState
import androidx.wear.compose.material3.Card
import androidx.wear.compose.material3.CardDefaults
import androidx.wear.compose.material3.ListHeader
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.TimeText
import com.pulseflow.wear.model.CustomWorkoutPlan
import com.pulseflow.wear.ui.theme.PulseColors

@Composable
fun WorkoutPlanScreen(plan: CustomWorkoutPlan) {
    val listState = rememberTransformingLazyColumnState()

    ScreenScaffold(
        scrollState = listState,
        timeText = { TimeText() }
    ) {
        TransformingLazyColumn(
            state = listState,
            contentPadding = PaddingValues(horizontal = 12.dp, vertical = 28.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp),
            modifier = Modifier.fillMaxSize()
        ) {
            item {
                ListHeader {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            text = plan.name,
                            style = MaterialTheme.typography.titleSmall,
                            color = PulseColors.Calories
                        )
                        Text(
                            text = "${plan.activityType} · ${plan.totalMinutes} min",
                            style = MaterialTheme.typography.labelSmall,
                            color = PulseColors.OnSurfaceMuted
                        )
                    }
                }
            }

            items(plan.steps, key = { it.id }) { interval ->
                Card(
                    onClick = {},
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = PulseColors.Surface)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column {
                            Text(
                                text = interval.kind.label,
                                style = MaterialTheme.typography.titleSmall,
                                fontWeight = FontWeight.SemiBold,
                                color = PulseColors.OnSurface
                            )
                            Text(
                                text = "Zone: ${interval.targetZone.label}",
                                style = MaterialTheme.typography.labelSmall,
                                color = PulseColors.OnSurfaceMuted
                            )
                        }
                        Text(
                            text = "${interval.durationMinutes}m",
                            style = MaterialTheme.typography.titleMedium,
                            color = PulseColors.Calories
                        )
                    }
                }
            }
        }
    }
}
