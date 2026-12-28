import Foundation

public enum HeartRateZone: String, Equatable, Sendable {
    case resting = "Resting"
    case warmUp = "Warm-up"
    case aerobic = "Aerobic"
    case peak = "Peak"
}

public enum BreathPhase: String, CaseIterable, Equatable, Sendable {
    case inhale = "Inhale"
    case hold = "Hold"
    case exhale = "Exhale"

    public var durationSeconds: Int { 4 }
}

public struct DailyMetrics: Equatable, Sendable {
    public static let cupSizeMl = 250

    public var steps: Int
    public var stepGoal: Int
    public var activeCalories: Int
    public var calorieGoal: Int
    public var hydrationMl: Int
    public var hydrationGoalMl: Int
    public var heartRateBpm: Int
    public var recentHeartRates: [Int]

    public init(
        steps: Int = 6420,
        stepGoal: Int = 10000,
        activeCalories: Int = 340,
        calorieGoal: Int = 500,
        hydrationMl: Int = 1250,
        hydrationGoalMl: Int = 2000,
        heartRateBpm: Int = 68,
        recentHeartRates: [Int] = [64, 66, 68, 72, 70, 67, 68]
    ) {
        self.steps = steps
        self.stepGoal = stepGoal
        self.activeCalories = activeCalories
        self.calorieGoal = calorieGoal
        self.hydrationMl = hydrationMl
        self.hydrationGoalMl = hydrationGoalMl
        self.heartRateBpm = heartRateBpm
        self.recentHeartRates = recentHeartRates
    }

    public var stepProgress: Double { Self.progress(of: steps, goal: stepGoal) }
    public var calorieProgress: Double { Self.progress(of: activeCalories, goal: calorieGoal) }
    public var hydrationProgress: Double { Self.progress(of: hydrationMl, goal: hydrationGoalMl) }

    public var heartRateZone: HeartRateZone {
        switch heartRateBpm {
        case ..<65: return .resting
        case ..<105: return .warmUp
        case ..<145: return .aerobic
        default: return .peak
        }
    }

    public func adjustingHydration(by deltaMl: Int) -> DailyMetrics {
        var copy = self
        let maxHydration = hydrationGoalMl * 2
        copy.hydrationMl = min(max(hydrationMl + deltaMl, 0), maxHydration)
        return copy
    }

    public func recordingHeartRate(_ bpm: Int) -> DailyMetrics {
        var copy = self
        let clamped = min(max(bpm, 40), 220)
        copy.heartRateBpm = clamped
        copy.recentHeartRates = Array((recentHeartRates + [clamped]).suffix(7))
        return copy
    }

    public static func progress(of value: Int, goal: Int) -> Double {
        guard goal > 0 else { return 0 }
        return min(max(Double(value) / Double(goal), 0), 1)
    }
}

public struct BreathSessionState: Equatable, Sendable {
    public var durationMinutes: Int
    public var elapsedSeconds: Int
    public var isRunning: Bool

    public init(durationMinutes: Int = 1, elapsedSeconds: Int = 0, isRunning: Bool = false) {
        self.durationMinutes = durationMinutes
        self.elapsedSeconds = elapsedSeconds
        self.isRunning = isRunning
    }

    public var totalSeconds: Int { max(durationMinutes, 1) * 60 }
    public var remainingSeconds: Int { max(totalSeconds - elapsedSeconds, 0) }
    public var progress: Double { DailyMetrics.progress(of: elapsedSeconds, goal: totalSeconds) }
    public var isCompleted: Bool { elapsedSeconds >= totalSeconds }

    public var currentPhase: BreathPhase {
        let cycleLength = BreathPhase.allCases.reduce(0) { $0 + $1.durationSeconds }
        let offset = elapsedSeconds % cycleLength
        var cursor = 0
        for phase in BreathPhase.allCases {
            cursor += phase.durationSeconds
            if offset < cursor { return phase }
        }
        return .inhale
    }

    public var formattedRemaining: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    public func ticked() -> BreathSessionState {
        guard isRunning, !isCompleted else {
            return BreathSessionState(
                durationMinutes: durationMinutes,
                elapsedSeconds: elapsedSeconds,
                isRunning: false
            )
        }
        let next = elapsedSeconds + 1
        return BreathSessionState(
            durationMinutes: durationMinutes,
            elapsedSeconds: next,
            isRunning: next < totalSeconds
        )
    }
}
