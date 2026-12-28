import Foundation
import Combine
import WidgetKit
import PulseFlowCore

@MainActor
final class PulseFlowViewModel: ObservableObject {
    @Published private(set) var metrics = DailyMetrics()
    @Published private(set) var breathState = BreathSessionState()
    @Published private(set) var tasks = WellnessTask.defaults()
    @Published private(set) var workoutPlan = CustomWorkoutPlan.defaultTempoRun()
    @Published private(set) var syncStatus = SyncStatus()
    @Published private(set) var bleState = BleSensorState()

    private let repository: WellnessRepository
    private let connectivity = WatchConnectivityManager()
    private let bluetooth = BluetoothSensorManager()
    private var timerTask: Task<Void, Never>?
    private var heartRateTask: Task<Void, Never>?
    private var heartRateStep = 0

    init(repository: WellnessRepository = MockWellnessRepository()) {
        self.repository = repository
        connectivity.onStatusChange = { [weak self] status in
            Task { @MainActor in
                self?.syncStatus = status
            }
        }
        bluetooth.onStateChange = { [weak self] state in
            Task { @MainActor in
                self?.bleState = state
            }
        }
        connectivity.activate()
        persistAndReloadWidgets()
    }

    func addHydrationCup() {
        metrics = metrics.adjustingHydration(by: DailyMetrics.cupSizeMl)
        persistAndReloadWidgets()
    }

    func removeHydrationCup() {
        metrics = metrics.adjustingHydration(by: -DailyMetrics.cupSizeMl)
        persistAndReloadWidgets()
    }

    func setHydrationMl(_ value: Int) {
        let clamped = min(max(value, 0), metrics.hydrationGoalMl * 2)
        metrics.hydrationMl = clamped
        persistAndReloadWidgets()
    }

    func toggleTask(_ id: String) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].isCompleted.toggle()
        persistAndReloadWidgets()
    }

    func syncWithPhone() {
        let completed = tasks.filter(\.isCompleted).count
        connectivity.syncSnapshot(metrics: metrics, completedTasks: completed)
        WidgetCenter.shared.reloadAllTimelines()
    }

    func toggleBleScan() {
        bluetooth.toggleScan(currentlyScanning: bleState.isScanning)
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

    func handleBackgroundRefresh() {
        persistAndReloadWidgets()
    }

    private func persistAndReloadWidgets() {
        let completed = tasks.filter(\.isCompleted).count
        connectivity.persistForWidgets(metrics: metrics, completedTasks: completed)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func stopBreathTimer() {
        timerTask?.cancel()
        timerTask = nil
        breathState.isRunning = false
    }

    deinit {
        timerTask?.cancel()
        heartRateTask?.cancel()
        bluetooth.stopScan()
    }
}
