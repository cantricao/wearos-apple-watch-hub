import Foundation
import Combine
import PulseFlowCore

@MainActor
final class PulseFlowViewModel: ObservableObject {
    @Published private(set) var metrics = DailyMetrics()
    @Published private(set) var breathState = BreathSessionState()

    private let repository: WellnessRepository
    private var timerTask: Task<Void, Never>?
    private var heartRateTask: Task<Void, Never>?
    private var heartRateStep = 0

    init(repository: WellnessRepository = MockWellnessRepository()) {
        self.repository = repository
    }

    func addHydrationCup() {
        metrics = metrics.adjustingHydration(by: DailyMetrics.cupSizeMl)
    }

    func removeHydrationCup() {
        metrics = metrics.adjustingHydration(by: -DailyMetrics.cupSizeMl)
    }

    func setHydrationMl(_ value: Int) {
        let clamped = min(max(value, 0), metrics.hydrationGoalMl * 2)
        metrics.hydrationMl = clamped
    }

    func selectBreathDuration(_ minutes: Int) {
        stopBreathTimer()
        breathState = BreathSessionState(durationMinutes: minutes)
    }

    func toggleBreathTimer() {
        if breathState.isRunning {
            stopBreathTimer()
            return
        }
        if breathState.isCompleted {
            breathState = BreathSessionState(durationMinutes: breathState.durationMinutes, isRunning: true)
        } else {
            breathState.isRunning = true
        }
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            while let self, !Task.isCancelled, self.breathState.isRunning {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled || !self.breathState.isRunning { break }
                self.breathState = self.breathState.ticked()
            }
        }
    }

    func resetBreathTimer() {
        stopBreathTimer()
        breathState = BreathSessionState(durationMinutes: breathState.durationMinutes)
    }

    func startHeartRateMonitoring() {
        guard heartRateTask == nil else { return }
        heartRateTask = Task { [weak self] in
            while let self, !Task.isCancelled {
                let sample = self.repository.sampleHeartRate(step: self.heartRateStep)
                self.heartRateStep += 1
                self.metrics = self.metrics.recordingHeartRate(sample)
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    func stopHeartRateMonitoring() {
        heartRateTask?.cancel()
        heartRateTask = nil
    }

    private func stopBreathTimer() {
        timerTask?.cancel()
        timerTask = nil
        breathState.isRunning = false
    }

    deinit {
        timerTask?.cancel()
        heartRateTask?.cancel()
    }
}
