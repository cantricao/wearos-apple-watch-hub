import Foundation
import HealthKit

/// Real HealthKit integration reading daily steps, active calories, and live heart rate
/// on Apple Watch hardware. Gracefully reports fallback status when HealthKit is
/// unavailable or unauthorized (e.g., fresh Simulator instances).
final class HealthKitManager: NSObject, HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    private let store = HKHealthStore()
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?

    var onHeartRateSample: ((Int) -> Void)?
    var onDailyStats: ((Int, Int) -> Void)?
    var onSourceChange: ((String) -> Void)?

    func requestAuthorizationAndRefresh() {
        guard HKHealthStore.isHealthDataAvailable() else {
            onSourceChange?("Mock (HealthKit unavailable)")
            return
        }

        let readTypes: Set<HKObjectType> = [
            HKQuantityType(.heartRate),
            HKQuantityType(.stepCount),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.dietaryWater)
        ]
        let shareTypes: Set<HKSampleType> = [
            HKQuantityType(.dietaryWater),
            HKObjectType.workoutType()
        ]

        store.requestAuthorization(toShare: shareTypes, read: readTypes) { [weak self] granted, _ in
            guard let self else { return }
            if granted {
                self.onSourceChange?("HealthKit ready")
                self.fetchTodayTotals()
            } else {
                self.onSourceChange?("Simulated (HealthKit denied)")
            }
        }
    }

    func fetchTodayTotals() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        var latestSteps = 0
        var latestCalories = 0

        let stepsQuery = HKStatisticsQuery(
            quantityType: HKQuantityType(.stepCount),
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { [weak self] _, result, _ in
            if let sum = result?.sumQuantity() {
                latestSteps = Int(sum.doubleValue(for: .count()))
                self?.onDailyStats?(latestSteps, latestCalories)
            }
        }

        let energyQuery = HKStatisticsQuery(
            quantityType: HKQuantityType(.activeEnergyBurned),
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { [weak self] _, result, _ in
            if let sum = result?.sumQuantity() {
                latestCalories = Int(sum.doubleValue(for: .kilocalorie()))
                self?.onDailyStats?(latestSteps, latestCalories)
            }
        }

        store.execute(stepsQuery)
        store.execute(energyQuery)
    }

    func saveHydration(deltaMl: Int) {
        guard deltaMl > 0, HKHealthStore.isHealthDataAvailable() else { return }
        let quantity = HKQuantity(unit: .literUnit(with: .milli), doubleValue: Double(deltaMl))
        let sample = HKQuantitySample(
            type: HKQuantityType(.dietaryWater),
            quantity: quantity,
            start: Date(),
            end: Date()
        )
        store.save(sample) { _, _ in }
    }

    func startLiveHeartRateIfSupported() -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else { return false }
        let config = HKWorkoutConfiguration()
        config.activityType = .mindAndBody
        config.locationType = .indoor

        do {
            let workoutSession = try HKWorkoutSession(healthStore: store, configuration: config)
            let workoutBuilder = workoutSession.associatedWorkoutBuilder()
            workoutBuilder.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: config)
            workoutSession.delegate = self
            workoutBuilder.delegate = self
            session = workoutSession
            builder = workoutBuilder

            let startDate = Date()
            workoutSession.startActivity(with: startDate)
            workoutBuilder.beginCollection(withStart: startDate) { [weak self] success, _ in
                if success {
                    self?.onSourceChange?("HealthKit (Live)")
                } else {
                    self?.onSourceChange?("Simulated HR (fallback)")
                }
            }
            return true
        } catch {
            return false
        }
    }

    func stopLiveHeartRate() {
        builder?.endCollection(withEnd: Date()) { _, _ in }
        session?.end()
        builder = nil
        session = nil
    }

    // MARK: - HKWorkoutSessionDelegate

    func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {}

    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        onSourceChange?("Simulated HR (session error)")
    }

    // MARK: - HKLiveWorkoutBuilderDelegate

    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let hrType = HKQuantityType(.heartRate)
        guard collectedTypes.contains(hrType),
              let stats = workoutBuilder.statistics(for: hrType),
              let quantity = stats.mostRecentQuantity()
        else { return }
        let unit = HKUnit.count().unitDivided(by: .minute())
        let bpm = Int(quantity.doubleValue(for: unit))
        if (30...240).contains(bpm) {
            onHeartRateSample?(bpm)
        }
    }

    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}
}
