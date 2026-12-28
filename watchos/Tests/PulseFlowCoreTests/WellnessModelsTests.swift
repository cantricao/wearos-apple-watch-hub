import XCTest
@testable import PulseFlowCore

final class WellnessModelsTests: XCTestCase {

    func testProgressClampsValuesBetweenZeroAndOne() {
        XCTAssertEqual(DailyMetrics.progress(of: -10, goal: 100), 0.0, accuracy: 0.001)
        XCTAssertEqual(DailyMetrics.progress(of: 50, goal: 100), 0.5, accuracy: 0.001)
        XCTAssertEqual(DailyMetrics.progress(of: 250, goal: 100), 1.0, accuracy: 0.001)
        XCTAssertEqual(DailyMetrics.progress(of: 50, goal: 0), 0.0, accuracy: 0.001)
    }

    func testAdjustHydrationClampsAtBounds() {
        let initial = DailyMetrics(hydrationMl: 250, hydrationGoalMl: 2000)
        XCTAssertEqual(initial.adjustingHydration(by: -1000).hydrationMl, 0)
        XCTAssertEqual(initial.adjustingHydration(by: 5000).hydrationMl, 4000)
        XCTAssertEqual(initial.adjustingHydration(by: 250).hydrationMl, 500)
    }

    func testHeartRateZoneMapping() {
        XCTAssertEqual(DailyMetrics(heartRateBpm: 58).heartRateZone, .resting)
        XCTAssertEqual(DailyMetrics(heartRateBpm: 90).heartRateZone, .warmUp)
        XCTAssertEqual(DailyMetrics(heartRateBpm: 128).heartRateZone, .aerobic)
        XCTAssertEqual(DailyMetrics(heartRateBpm: 162).heartRateZone, .peak)
    }

    func testRecordHeartRateKeepsSevenSamples() {
        let updated = DailyMetrics(recentHeartRates: [60, 61, 62, 63, 64, 65, 66])
            .recordingHeartRate(75)
        XCTAssertEqual(updated.recentHeartRates.count, 7)
        XCTAssertEqual(updated.recentHeartRates.last, 75)
        XCTAssertEqual(updated.recentHeartRates.first, 61)
    }

    func testBreathSessionStateCyclesAndCompletes() {
        var state = BreathSessionState(durationMinutes: 1, elapsedSeconds: 1, isRunning: true)
        XCTAssertEqual(state.currentPhase, .inhale)
        XCTAssertEqual(state.formattedRemaining, "0:59")

        state.elapsedSeconds = 5
        XCTAssertEqual(state.currentPhase, .hold)

        state.elapsedSeconds = 9
        XCTAssertEqual(state.currentPhase, .exhale)

        let almostDone = BreathSessionState(durationMinutes: 1, elapsedSeconds: 59, isRunning: true)
        let finished = almostDone.ticked()
        XCTAssertTrue(finished.isCompleted)
        XCTAssertFalse(finished.isRunning)
        XCTAssertEqual(finished.formattedRemaining, "0:00")
    }

    func testProjectedHydrationTimelineDecaysMonotonically() {
        let points = DailyMetrics(hydrationMl: 1600, hydrationGoalMl: 2000)
            .projectedHydrationTimeline(hours: 8, halfLifeHours: 6.0)
        XCTAssertEqual(points.count, 5)
        XCTAssertEqual(points.first?.projectedMl, 1600)
        XCTAssertLessThan(points.last?.projectedMl ?? 0, points.first?.projectedMl ?? 0)
        for index in 1..<points.count {
            XCTAssertLessThanOrEqual(points[index].projectedMl, points[index - 1].projectedMl)
        }
    }

    func testDefaultTempoRunTotalMinutes() {
        let plan = CustomWorkoutPlan.defaultTempoRun()
        XCTAssertEqual(plan.totalMinutes, 32)
        XCTAssertEqual(plan.steps.count, 5)
    }

    func testWellnessTaskDefaults() {
        let defaults = WellnessTask.defaults()
        XCTAssertEqual(defaults.count, 4)
        XCTAssertEqual(defaults.filter(\.isCompleted).count, 1)
    }

    func testPKCEChallengeMatchesRFC7636Vector() {
        // Official RFC 7636 Appendix B test vector
        let challenge = PKCEHelper.challengeS256(for: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")
        XCTAssertEqual(challenge, "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM")
        let authURL = OAuthConfig().buildAuthorizationURLString(
            codeVerifier: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk",
            state: "state123"
        )
        XCTAssertTrue(authURL.contains("code_challenge_method=S256"))
        XCTAssertTrue(authURL.contains("state=state123"))
    }

    func testAppGroupIdentifier() {
        XCTAssertEqual(PulseAppGroup.identifier, "group.com.pulseflow.shared")
        XCTAssertNotNil(PulseAppGroup.defaults)
    }
}
