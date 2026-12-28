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

public enum WorkoutStepKind: String, Equatable, Sendable {
    case warmUp = "Warm-up"
    case work = "Interval"
    case recovery = "Recovery"
    case coolDown = "Cool-down"
}

public struct WellnessTask: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public var isCompleted: Bool

    public init(id: String, title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }

    public static func defaults() -> [WellnessTask] {
        [
            WellnessTask(id: "hydrate", title: "Drink 2L water", isCompleted: false),
            WellnessTask(id: "walk", title: "10k daily steps", isCompleted: false),
            WellnessTask(id: "breathe", title: "3-minute focus breath", isCompleted: true),
            WellnessTask(id: "stretch", title: "Evening stretch", isCompleted: false)
        ]
    }
}

public struct WorkoutInterval: Identifiable, Equatable, Sendable {
    public let id: String
    public let kind: WorkoutStepKind
    public let durationMinutes: Int
    public let targetZone: HeartRateZone

    public init(id: String, kind: WorkoutStepKind, durationMinutes: Int, targetZone: HeartRateZone) {
        self.id = id
        self.kind = kind
        self.durationMinutes = durationMinutes
        self.targetZone = targetZone
    }
}

public struct CustomWorkoutPlan: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let activityType: String
    public let steps: [WorkoutInterval]

    public init(id: String, name: String, activityType: String, steps: [WorkoutInterval]) {
        self.id = id
        self.name = name
        self.activityType = activityType
        self.steps = steps
    }

    public var totalMinutes: Int {
        steps.reduce(0) { $0 + $1.durationMinutes }
    }

    public static func defaultTempoRun() -> CustomWorkoutPlan {
        CustomWorkoutPlan(
            id: "tempo_run",
            name: "Tempo Intervals",
            activityType: "Running",
            steps: [
                WorkoutInterval(id: "w1", kind: .warmUp, durationMinutes: 5, targetZone: .warmUp),
                WorkoutInterval(id: "w2", kind: .work, durationMinutes: 12, targetZone: .aerobic),
                WorkoutInterval(id: "w3", kind: .recovery, durationMinutes: 3, targetZone: .warmUp),
                WorkoutInterval(id: "w4", kind: .work, durationMinutes: 8, targetZone: .peak),
                WorkoutInterval(id: "w5", kind: .coolDown, durationMinutes: 4, targetZone: .resting)
            ]
        )
    }
}

public struct HydrationTimelinePoint: Equatable, Sendable {
    public let hoursAhead: Int
    public let projectedMl: Int
    public let progress: Double

    public init(hoursAhead: Int, projectedMl: Int, progress: Double) {
        self.hoursAhead = hoursAhead
        self.projectedMl = projectedMl
        self.progress = progress
    }
}

public struct SyncStatus: Equatable, Sendable {
    public var isPhoneReachable: Bool
    public var statusMessage: String
    public var syncedPackets: Int

    public init(
        isPhoneReachable: Bool = false,
        statusMessage: String = "Standalone mode",
        syncedPackets: Int = 0
    ) {
        self.isPhoneReachable = isPhoneReachable
        self.statusMessage = statusMessage
        self.syncedPackets = syncedPackets
    }
}

public struct BleSensorState: Equatable, Sendable {
    public var isScanning: Bool
    public var connectedDeviceName: String?
    public var statusMessage: String

    public init(
        isScanning: Bool = false,
        connectedDeviceName: String? = nil,
        statusMessage: String = "Built-in / simulated sensor"
    ) {
        self.isScanning = isScanning
        self.connectedDeviceName = connectedDeviceName
        self.statusMessage = statusMessage
    }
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
    public var weeklyTaskScores: [Int]

    public init(
        steps: Int = 6420,
        stepGoal: Int = 10000,
        activeCalories: Int = 340,
        calorieGoal: Int = 500,
        hydrationMl: Int = 1250,
        hydrationGoalMl: Int = 2000,
        heartRateBpm: Int = 68,
        recentHeartRates: [Int] = [64, 66, 68, 72, 70, 67, 68],
        weeklyTaskScores: [Int] = [2, 3, 4, 2, 3, 4, 1]
    ) {
        self.steps = steps
        self.stepGoal = stepGoal
        self.activeCalories = activeCalories
        self.calorieGoal = calorieGoal
        self.hydrationMl = hydrationMl
        self.hydrationGoalMl = hydrationGoalMl
        self.heartRateBpm = heartRateBpm
        self.recentHeartRates = recentHeartRates
        self.weeklyTaskScores = weeklyTaskScores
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

    /// Projects hydration levels over future hours for WidgetKit timeline entries
    /// (modern replacement for deprecated ClockKit timeline batching).
    public func projectedHydrationTimeline(hours: Int = 8, halfLifeHours: Double = 6.0) -> [HydrationTimelinePoint] {
        let clampedHours = max(hours, 1)
        return stride(from: 0, through: clampedHours, by: 2).map { hour in
            let factor = exp(-0.693147 * Double(hour) / halfLifeHours)
            let projected = max(Int(Double(hydrationMl) * factor), 0)
            return HydrationTimelinePoint(
                hoursAhead: hour,
                projectedMl: projected,
                progress: Self.progress(of: projected, goal: hydrationGoalMl)
            )
        }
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
