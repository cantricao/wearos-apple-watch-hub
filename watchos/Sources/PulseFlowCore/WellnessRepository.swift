import Foundation

public protocol WellnessRepository: Sendable {
    func sampleHeartRate(step: Int) -> Int
}

/// In-memory sample repository so the watchOS app runs in the simulator
/// without requiring physical sensors. Replace with HealthKit
/// (`HKHealthStore`, `HKLiveWorkoutBuilder`) for production devices.
public struct MockWellnessRepository: WellnessRepository {
    public init() {}

    public func sampleHeartRate(step: Int) -> Int {
        let wave = Int(sin(Double(step) * 0.65) * 9.0)
        return min(max(72 + wave, 58), 92)
    }
}
