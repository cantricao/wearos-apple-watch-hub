package com.pulseflow.wear.model

enum class HeartRateZone(val label: String) {
    RESTING("Resting"),
    WARM_UP("Warm-up"),
    AEROBIC("Aerobic"),
    PEAK("Peak")
}

enum class BreathPhase(val label: String, val durationSeconds: Int) {
    INHALE("Inhale", 4),
    HOLD("Hold", 4),
    EXHALE("Exhale", 4)
}

data class DailyMetrics(
    val steps: Int = 6420,
    val stepGoal: Int = 10000,
    val activeCalories: Int = 340,
    val calorieGoal: Int = 500,
    val hydrationMl: Int = 1250,
    val hydrationGoalMl: Int = 2000,
    val heartRateBpm: Int = 68,
    val recentHeartRates: List<Int> = listOf(64, 66, 68, 72, 70, 67, 68)
) {
    val stepProgress: Float
        get() = progressOf(steps, stepGoal)

    val calorieProgress: Float
        get() = progressOf(activeCalories, calorieGoal)

    val hydrationProgress: Float
        get() = progressOf(hydrationMl, hydrationGoalMl)

    val heartRateZone: HeartRateZone
        get() = when {
            heartRateBpm < 65 -> HeartRateZone.RESTING
            heartRateBpm < 105 -> HeartRateZone.WARM_UP
            heartRateBpm < 145 -> HeartRateZone.AEROBIC
            else -> HeartRateZone.PEAK
        }

    fun adjustHydration(deltaMl: Int): DailyMetrics {
        val updated = (hydrationMl + deltaMl).coerceIn(0, hydrationGoalMl * 2)
        return copy(hydrationMl = updated)
    }

    fun recordHeartRate(bpm: Int): DailyMetrics {
        val clamped = bpm.coerceIn(40, 220)
        val history = (recentHeartRates + clamped).takeLast(7)
        return copy(heartRateBpm = clamped, recentHeartRates = history)
    }

    companion object {
        const val CUP_SIZE_ML = 250

        fun progressOf(value: Int, goal: Int): Float {
            if (goal <= 0) return 0f
            return (value.toFloat() / goal.toFloat()).coerceIn(0f, 1f)
        }
    }
}

data class BreathSessionState(
    val durationMinutes: Int = 1,
    val elapsedSeconds: Int = 0,
    val isRunning: Boolean = false
) {
    val totalSeconds: Int
        get() = durationMinutes.coerceAtLeast(1) * 60

    val remainingSeconds: Int
        get() = (totalSeconds - elapsedSeconds).coerceAtLeast(0)

    val progress: Float
        get() = DailyMetrics.progressOf(elapsedSeconds, totalSeconds)

    val isCompleted: Boolean
        get() = elapsedSeconds >= totalSeconds

    val currentPhase: BreathPhase
        get() {
            val cycleLength = BreathPhase.entries.sumOf { it.durationSeconds }
            val offset = elapsedSeconds % cycleLength
            var cursor = 0
            for (phase in BreathPhase.entries) {
                cursor += phase.durationSeconds
                if (offset < cursor) return phase
            }
            return BreathPhase.INHALE
        }

    fun formattedRemaining(): String {
        val minutes = remainingSeconds / 60
        val seconds = remainingSeconds % 60
        return "%d:%02d".format(minutes, seconds)
    }

    fun tick(): BreathSessionState {
        if (!isRunning || isCompleted) return copy(isRunning = false)
        val next = elapsedSeconds + 1
        return copy(
            elapsedSeconds = next,
            isRunning = next < totalSeconds
        )
    }
}
