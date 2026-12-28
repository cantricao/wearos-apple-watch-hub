import Foundation
#if canImport(SwiftData)
import SwiftData

/// Durable SwiftData schema for Apple Watch and iOS companion persistence.
/// Wrapped in `canImport(SwiftData)` so `swift test` continues running cleanly on Linux.
@available(iOS 17.0, watchOS 10.0, macOS 14.0, *)
@Model
public final class PersistedMetricsRecord {
    @Attribute(.unique) public var id: Int
    public var steps: Int
    public var stepGoal: Int
    public var activeCalories: Int
    public var calorieGoal: Int
    public var hydrationMl: Int
    public var hydrationGoalMl: Int
    public var heartRateBpm: Int
    public var updatedAt: Date

    public init(
        id: Int = 1,
        steps: Int = 6420,
        stepGoal: Int = 10000,
        activeCalories: Int = 340,
        calorieGoal: Int = 500,
        hydrationMl: Int = 1250,
        hydrationGoalMl: Int = 2000,
        heartRateBpm: Int = 68,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.steps = steps
        self.stepGoal = stepGoal
        self.activeCalories = activeCalories
        self.calorieGoal = calorieGoal
        self.hydrationMl = hydrationMl
        self.hydrationGoalMl = hydrationGoalMl
        self.heartRateBpm = heartRateBpm
        self.updatedAt = updatedAt
    }
}

@available(iOS 17.0, watchOS 10.0, macOS 14.0, *)
@Model
public final class PersistedTaskRecord {
    @Attribute(.unique) public var id: String
    public var title: String
    public var isCompleted: Bool

    public init(id: String, title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }
}

@available(iOS 17.0, watchOS 10.0, macOS 14.0, *)
@Model
public final class PersistedWorkoutRecord {
    @Attribute(.unique) public var id: String
    public var name: String
    public var activityType: String
    public var totalMinutes: Int
    public var updatedAt: Date

    public init(
        id: String,
        name: String,
        activityType: String,
        totalMinutes: Int,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.activityType = activityType
        self.totalMinutes = totalMinutes
        self.updatedAt = updatedAt
    }
}
#endif
