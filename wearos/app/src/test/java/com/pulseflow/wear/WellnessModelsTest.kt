package com.pulseflow.wear

import com.pulseflow.wear.model.BreathPhase
import com.pulseflow.wear.model.BreathSessionState
import com.pulseflow.wear.model.CustomWorkoutPlan
import com.pulseflow.wear.model.DailyMetrics
import com.pulseflow.wear.model.HeartRateZone
import com.pulseflow.wear.model.OAuthConfig
import com.pulseflow.wear.model.WellnessTask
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

    @Test
    fun `projectedHydrationTimeline decays monotonically`() {
        val points = DailyMetrics(hydrationMl = 1600, hydrationGoalMl = 2000)
            .projectedHydrationTimeline(hours = 8, halfLifeHours = 6.0)
        assertEquals(5, points.size)
        assertEquals(1600, points.first().projectedMl)
        assertTrue(points.last().projectedMl < points.first().projectedMl)
        assertTrue(points.zipWithNext().all { (a, b) -> b.projectedMl <= a.projectedMl })
    }

    @Test
    fun `defaultTempoRun sums interval durations`() {
        val plan = CustomWorkoutPlan.defaultTempoRun()
        assertEquals(32, plan.totalMinutes)
        assertEquals(5, plan.steps.size)
    }

    @Test
    fun `oauth pkce challenge uses RFC 7636 S256 vector`() {
        // Official RFC 7636 Appendix B test vector
        val challenge = OAuthConfig.pkceChallengeS256("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")
        assertEquals("E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM", challenge)
        val url = OAuthConfig().buildAuthorizationUri("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk", "state123")
        assertTrue(url.contains("code_challenge_method=S256"))
        assertTrue(url.contains("state=state123"))
    }

    @Test
    fun `wellnessTask defaults contain four habits`() {
        val defaults = WellnessTask.defaults()
        assertEquals(4, defaults.size)
        assertEquals(1, defaults.count { it.isCompleted })
    }
}
