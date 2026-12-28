package com.pulseflow.wear

import com.pulseflow.wear.model.BreathPhase
import com.pulseflow.wear.model.BreathSessionState
import com.pulseflow.wear.model.DailyMetrics
import com.pulseflow.wear.model.HeartRateZone
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class WellnessModelsTest {

    @Test
    fun `progressOf clamps values between zero and one`() {
        assertEquals(0f, DailyMetrics.progressOf(-10, 100), 0.001f)
        assertEquals(0.5f, DailyMetrics.progressOf(50, 100), 0.001f)
        assertEquals(1f, DailyMetrics.progressOf(250, 100), 0.001f)
        assertEquals(0f, DailyMetrics.progressOf(50, 0), 0.001f)
    }

    @Test
    fun `adjustHydration clamps at zero and twice the goal`() {
        val initial = DailyMetrics(hydrationMl = 250, hydrationGoalMl = 2000)
        assertEquals(0, initial.adjustHydration(-1000).hydrationMl)
        assertEquals(4000, initial.adjustHydration(5000).hydrationMl)
        assertEquals(500, initial.adjustHydration(250).hydrationMl)
    }

    @Test
    fun `heartRateZone maps BPM thresholds accurately`() {
        assertEquals(HeartRateZone.RESTING, DailyMetrics(heartRateBpm = 58).heartRateZone)
        assertEquals(HeartRateZone.WARM_UP, DailyMetrics(heartRateBpm = 90).heartRateZone)
        assertEquals(HeartRateZone.AEROBIC, DailyMetrics(heartRateBpm = 128).heartRateZone)
        assertEquals(HeartRateZone.PEAK, DailyMetrics(heartRateBpm = 162).heartRateZone)
    }

    @Test
    fun `recordHeartRate keeps at most seven samples`() {
        val updated = DailyMetrics(recentHeartRates = listOf(60, 61, 62, 63, 64, 65, 66))
            .recordHeartRate(75)
        assertEquals(7, updated.recentHeartRates.size)
        assertEquals(75, updated.recentHeartRates.last())
        assertEquals(61, updated.recentHeartRates.first())
    }

    @Test
    fun `breathSessionState cycles phases and stops upon completion`() {
        val inhale = BreathSessionState(durationMinutes = 1, elapsedSeconds = 1, isRunning = true)
        assertEquals(BreathPhase.INHALE, inhale.currentPhase)
        assertEquals("0:59", inhale.formattedRemaining())

        val hold = inhale.copy(elapsedSeconds = 5)
        assertEquals(BreathPhase.HOLD, hold.currentPhase)

        val exhale = inhale.copy(elapsedSeconds = 9)
        assertEquals(BreathPhase.EXHALE, exhale.currentPhase)

        val almostDone = BreathSessionState(durationMinutes = 1, elapsedSeconds = 59, isRunning = true)
        val finished = almostDone.tick()
        assertTrue(finished.isCompleted)
        assertFalse(finished.isRunning)
        assertEquals("0:00", finished.formattedRemaining())
    }
}
