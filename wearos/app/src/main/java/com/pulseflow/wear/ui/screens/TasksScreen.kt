package com.pulseflow.wear.ui.screens

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.wear.compose.foundation.lazy.TransformingLazyColumn
import androidx.wear.compose.foundation.lazy.items
import androidx.wear.compose.foundation.lazy.rememberTransformingLazyColumnState
import androidx.wear.compose.material3.CheckboxButton
import androidx.wear.compose.material3.ListHeader
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.TimeText
import com.pulseflow.wear.model.WellnessTask
import com.pulseflow.wear.ui.theme.PulseColors

@Composable
fun TasksScreen(
    tasks: List<WellnessTask>,
    weeklyScores: List<Int>,
    onToggleTask: (String) -> Unit
) {
    val listState = rememberTransformingLazyColumnState()
    val completed = tasks.count { it.isCompleted }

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
                    Text(
                        text = "Habits ($completed/${tasks.size})",
                        style = MaterialTheme.typography.titleSmall,
                        color = PulseColors.Steps
                    )
                }
            }

            item {
                WeeklyTrendChart(
                    scores = weeklyScores,
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(34.dp)
                        .padding(horizontal = 10.dp)
                        .semantics {
                            contentDescription = "Weekly habit completions chart"
                        }
                )
            }

            items(tasks, key = { it.id }) { task ->
                CheckboxButton(
                    checked = task.isCompleted,
                    onCheckedChange = { onToggleTask(task.id) },
                    modifier = Modifier.fillMaxWidth(),
                    label = {
                        Text(
                            text = task.title,
                            style = MaterialTheme.typography.bodyMedium,
                            color = PulseColors.OnSurface
                        )
                    }
                )
            }
        }
    }
}

@Composable
private fun WeeklyTrendChart(scores: List<Int>, modifier: Modifier = Modifier) {
    val maxVal = (scores.maxOrNull() ?: 4).coerceAtLeast(1)
    Canvas(modifier = modifier) {
        if (scores.isEmpty()) return@Canvas
        val gap = 5.dp.toPx()
        val width = ((size.width - gap * (scores.size - 1)) / scores.size).coerceAtLeast(4f)
        scores.forEachIndexed { index, value ->
            val ratio = (value.toFloat() / maxVal.toFloat()).coerceIn(0.15f, 1f)
            val barHeight = size.height * ratio
            drawRoundRect(
                color = if (index == scores.lastIndex) PulseColors.Steps else PulseColors.Steps.copy(alpha = 0.4f),
                topLeft = Offset(index * (width + gap), size.height - barHeight),
                size = Size(width, barHeight),
                cornerRadius = CornerRadius(3.dp.toPx(), 3.dp.toPx())
            )
        }
    }
}
