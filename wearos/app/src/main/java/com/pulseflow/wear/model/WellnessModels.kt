package com.pulseflow.wear.model

import java.security.MessageDigest
import java.util.Base64
import kotlin.math.exp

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

enum class WorkoutStepKind(val label: String) {
    WARM_UP("Warm-up"),
    WORK("Interval"),
    RECOVERY("Recovery"),
    COOL_DOWN("Cool-down")
}

data class WellnessTask(
    val id: String,
    val title: String,
    val isCompleted: Boolean = false
) {
    companion object {
        fun defaults(): List<WellnessTask> = listOf(
            WellnessTask("hydrate", "Drink 2L water", isCompleted = false),
            WellnessTask("walk", "10k daily steps", isCompleted = false),
            WellnessTask("breathe", "3-minute focus breath", isCompleted = true),
            WellnessTask("stretch", "Evening stretch", isCompleted = false)
        )
    }
}

data class WorkoutInterval(
    val id: String,
    val kind: WorkoutStepKind,
    val durationMinutes: Int,
    val targetZone: HeartRateZone
)

data class CustomWorkoutPlan(
    val id: String,
    val name: String,
    val activityType: String,
    val steps: List<WorkoutInterval>
) {
    val totalMinutes: Int
        get() = steps.sumOf { it.durationMinutes }

    companion object {
        fun defaultTempoRun(): CustomWorkoutPlan = CustomWorkoutPlan(
            id = "tempo_run",
            name = "Tempo Intervals",
            activityType = "Running",
            steps = listOf(
                WorkoutInterval("w1", WorkoutStepKind.WARM_UP, 5, HeartRateZone.WARM_UP),
                WorkoutInterval("w2", WorkoutStepKind.WORK, 12, HeartRateZone.AEROBIC),
                WorkoutInterval("w3", WorkoutStepKind.RECOVERY, 3, HeartRateZone.WARM_UP),
                WorkoutInterval("w4", WorkoutStepKind.WORK, 8, HeartRateZone.PEAK),
                WorkoutInterval("w5", WorkoutStepKind.COOL_DOWN, 4, HeartRateZone.RESTING)
            )
        )
    }
}

data class HydrationTimelinePoint(
    val hoursAhead: Int,
    val projectedMl: Int,
    val progress: Float
)

data class SyncStatus(
    val isPhoneConnected: Boolean = false,
    val nodeName: String? = null,
    val statusMessage: String = "Standalone mode",
    val syncedPackets: Int = 0
)

data class AuthSessionState(
    val isSignedIn: Boolean = false,
    val accountLabel: String? = null,
    val statusMessage: String = "Not connected"
)

data class OAuthConfig(
    val authorizationEndpoint: String = "https://example.com/oauth2/authorize",
    val clientId: String = "pulseflow-watch-sample",
    val redirectUri: String = "https://pulseflow.example/oauth/callback",
    val scope: String = "wellness.read"
) {
    fun buildAuthorizationUri(codeVerifier: String, state: String): String {
        val challenge = pkceChallengeS256(codeVerifier)
        return buildString {
            append(authorizationEndpoint)
            append("?response_type=code")
            append("&client_id=").append(clientId)
            append("&redirect_uri=").append(redirectUri)
            append("&scope=").append(scope)
            append("&code_challenge=").append(challenge)
            append("&code_challenge_method=S256")
            append("&state=").append(state)
        }
    }

    companion object {
        fun pkceChallengeS256(codeVerifier: String): String {
            val digest = MessageDigest.getInstance("SHA-256")
                .digest(codeVerifier.toByteArray(Charsets.US_ASCII))
            return Base64.getUrlEncoder().withoutPadding().encodeToString(digest)
        }
    }
}

data class VoiceNoteState(
    val isRecording: Boolean = false,
    val isPlaying: Boolean = false,
    val hasRecording: Boolean = false,
    val durationSeconds: Int = 0,
    val hasMicrophone: Boolean = true,
    val hasSpeaker: Boolean = true,
    val statusMessage: String = "Tap record to capture a quick memo"
)

data class BleSensorState(
    val isScanning: Boolean = false,
    val connectedDeviceName: String? = null,
    val statusMessage: String = "Using built-in / simulated sensor"
)

data class DailyMetrics(
    val steps: Int = 6420,
    val stepGoal: Int = 10000,
    val activeCalories: Int = 340,
    val calorieGoal: Int = 500,
    val hydrationMl: Int = 1250,
    val hydrationGoalMl: Int = 2000,
    val heartRateBpm: Int = 68,
    val recentHeartRates: List<Int> = listOf(64, 66, 68, 72, 70, 67, 68),
    val weeklyTaskScores: List<Int> = listOf(2, 3, 4, 2, 3, 4, 1)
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

    /**
     * Generates projected hydration decay points across the next [hours] hours,
     * useful for complication / WidgetKit timeline previews.
     */
    fun projectedHydrationTimeline(hours: Int = 8, halfLifeHours: Double = 6.0): List<HydrationTimelinePoint> {
        val count = hours.coerceAtLeast(1)
        return (0..count step 2).map { hour ->
            val factor = exp(-0.693147 * hour / halfLifeHours)
            val projected = (hydrationMl * factor).toInt().coerceAtLeast(0)
            HydrationTimelinePoint(
                hoursAhead = hour,
                projectedMl = projected,
                progress = progressOf(projected, hydrationGoalMl)
            )
        }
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
