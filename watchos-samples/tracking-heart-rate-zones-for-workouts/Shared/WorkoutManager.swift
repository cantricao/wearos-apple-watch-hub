/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
The class that wraps the data and operations related to a workout.
*/

import Foundation
import HealthKit
import SwiftUI

/// Display data for the heart rate zone chart, using only plain types so no
/// availability annotations are needed on the view layer.
struct ZoneDisplayData: Sendable {
    let zoneCount: Int
    let currentZoneIndex: Int?      // `nil` when no zone is active
    let durations: [TimeInterval]   // One entry per zone, same order as zones
}

@Observable
@MainActor
class WorkoutManager: NSObject {

    struct SessionStateChange {
        let newState: HKWorkoutSessionState
        let date: Date
    }

    private(set) var state: HKWorkoutSessionState = .notStarted

    var workoutConfiguration: HKWorkoutConfiguration?

    /// Setting this kicks off workout preparation.
    var selectedWorkout: HKWorkoutConfiguration? {
        didSet {
            guard let selectedWorkout else { return }
            Task {
                do {
                    workoutConfiguration = selectedWorkout
                    try await prepareWorkout()
                    metrics.supportsDistance = selectedWorkout.supportsDistance
                } catch {
                    print("Failed to prepare workout: \(error)")
                    state = .notStarted
                    workoutConfiguration = nil
                }
            }
        }
    }

    let healthStore = HKHealthStore()
    private(set) var session: HKWorkoutSession?
    private(set) var builder: HKLiveWorkoutBuilder?
    private var timer: Timer?

    /**
     Buffers the newest session state change so that rapid transitions are
     handled in order without dropping the final `.stopped` event.
     */
    let asyncStreamTuple = AsyncStream.makeStream(of: SessionStateChange.self,
                                                  bufferingPolicy: .bufferingNewest(1))

    static let shared = WorkoutManager()

    override init() {
        super.init()
        Task {
            for await value in asyncStreamTuple.stream {
                await consumeSessionStateChange(value)
            }
        }
    }

    // MARK: - Setup

    func prepareWorkout() async throws {
        guard let configuration = workoutConfiguration else { return }

        session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
        builder = session?.associatedWorkoutBuilder()
        session?.delegate = self
        builder?.delegate = self
        builder?.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore,
                                                      workoutConfiguration: configuration)

        try await setDefaultHeartRateZonesIfNeeded()

        state = .prepared
        session?.prepare()
    }

    func requestAuthorization() {
        let typesToShare: Set = [HKQuantityType.workoutType()]
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.activitySummaryType(),
            HKQuantityType.workoutType(),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.heartRate),
            HKQuantityType(.distanceCycling),
            HKQuantityType(.distanceWalkingRunning),
            HKCharacteristicType(.activityMoveMode)
        ]
        Task {
            do {
                try await healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead)
            } catch {
                print("Failed to request HealthKit authorization: \(error)")
            }
        }
    }

    // MARK: - State Control

    func startWorkout() {
        Task {
            do {
                let startDate = Date()
                session?.startActivity(with: startDate)
                state = .running
                try await builder?.beginCollection(at: startDate)
                startTimer()
            } catch {
                print("Failed to start workout: \(error)")
                state = .notStarted
            }
        }
    }

    func pause() {
        session?.pause()
        stopTimer()
    }

    func resume() {
        session?.resume()
        startTimer()
    }

    func togglePause() {
        switch state {
        case .running: pause()
        case .paused:  resume()
        default:       break
        }
    }

    func endWorkout() {
        state = .stopped
        session?.stopActivity(with: .now)
        stopTimer()
    }

    func resetWorkout() {
        selectedWorkout = nil
        builder = nil
        session = nil
        workout = nil
        metrics = MetricsModel(elapsedTime: 0)
        heartRateZones = nil
        stopTimer()
        state = .notStarted
        session?.end()
    }

    // MARK: - Metrics

    var metrics: MetricsModel = MetricsModel(elapsedTime: 0)
    var workout: HKWorkout?
    var heartRateZones: ZoneDisplayData?

    func updateForStatistics(_ statistics: HKStatistics?) {
        guard let statistics, let activityType = session?.workoutConfiguration.activityType else { return }

        if WorkoutTypes.distanceQuantityType(for: activityType) == statistics.quantityType {
            metrics.distance = statistics.sumQuantity()?.doubleValue(for: .meter())
            return
        }

        switch statistics.quantityType {
        case HKQuantityType(.heartRate):
            let unit = HKUnit.count().unitDivided(by: .minute())
            metrics.heartRate = statistics.mostRecentQuantity()?.doubleValue(for: unit)
        case HKQuantityType(.activeEnergyBurned):
            metrics.activeEnergy = statistics.sumQuantity()?.doubleValue(for: .kilocalorie())
        default:
            break
        }
    }

    // MARK: - Timer

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                self.metrics.elapsedTime = self.builder?.elapsedTime ?? 0
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Private

    private func consumeSessionStateChange(_ change: SessionStateChange) async {
        guard change.newState == .stopped, let builder else { return }
        do {
            try await builder.endCollection(at: change.date)
            let finishedWorkout = try await builder.finishWorkout()
            metrics.elapsedTime = finishedWorkout?.duration ?? 0
            session?.end()
            workout = finishedWorkout
        } catch {
            print("Error finishing workout: \(error)")
            return
        }
        state = .ended
    }
}

// MARK: - HKWorkoutSessionDelegate

extension WorkoutManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession,
                                    didChangeTo toState: HKWorkoutSessionState,
                                    from fromState: HKWorkoutSessionState,
                                    date: Date) {
        Task { @MainActor in
            switch toState {
            case .running:
                self.state = .running
            case .paused:
                self.state = .paused
            default:
                break
            }
        }

        /**
         Yield the new state change to the asynchronous stream synchronously.
         `asynStreamTuple` is a constant, so it's nonisolated.
         */
        asyncStreamTuple.continuation.yield(SessionStateChange(newState: toState, date: date))
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print("Workout session failed: \(error)")
    }
}

// MARK: - Heart Rate Zone Configuration

extension WorkoutManager {
    func setDefaultHeartRateZonesIfNeeded() async throws {

        guard let builder else {
            return
        }
        if try await builder.zoneConfiguration(for: HKQuantityType(.heartRate)) == nil {
            let defaultHeartRateZoneThresholds = [91.0, 114.0, 136.0, 158.0]
            let bpmUnit = HKUnit.count().unitDivided(by: HKUnit.minute())
            let boundaries = defaultHeartRateZoneThresholds.map( { HKQuantity(unit: bpmUnit, doubleValue: $0) })
            let defaultConfiguration = try HKWorkoutZoneConfiguration(quantityType: HKQuantityType(.heartRate),
                                                                      zoneBoundaries: boundaries)
            try await builder.setCustomZoneConfiguration(defaultConfiguration,
                                                         for: HKQuantityType(.heartRate))
        }
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate

extension WorkoutManager: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        guard let event = workoutBuilder.workoutEvents.last else {
            return
        }
        print("workout builder did collect event=\(event)")
    }

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder,
                                    didCollectDataOf collectedTypes: Set<HKSampleType>) {
        Task { @MainActor in
            for type in collectedTypes {
                guard let quantityType = type as? HKQuantityType else { continue }
                updateForStatistics(workoutBuilder.statistics(for: quantityType))
            }
        }
    }

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder,
                                    didEnd workoutActivity: HKWorkoutActivity) {}

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder,
                                    didUpdateWorkoutZone zoneUpdate: HKLiveWorkoutZoneUpdate) {
        guard let zoneGroup = zoneUpdate.zoneGroup else {
            return
        }
        let currentIndex = zoneUpdate.currentZoneDuration?.zone.index
        let data = ZoneDisplayData(
            zoneCount: zoneGroup.configuration.zones.count,
            currentZoneIndex: currentIndex,
            durations: zoneGroup.zoneDurations.map(\.duration)
        )
        Task { @MainActor in
            self.heartRateZones = data
        }
    }
}
