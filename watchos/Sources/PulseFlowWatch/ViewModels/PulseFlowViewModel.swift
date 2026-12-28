import Foundation
import Combine
import WidgetKit
import PulseFlowCore

@MainActor
final class PulseFlowViewModel: ObservableObject {
    @Published private(set) var metrics = DailyMetrics()
    @Published private(set) var sensorSource = "Checking HealthKit…"
    @Published private(set) var breathState = BreathSessionState()
    @Published private(set) var tasks = WellnessTask.defaults()
    @Published private(set) var workoutPlan = CustomWorkoutPlan.defaultTempoRun()
    @Published private(set) var syncStatus = SyncStatus()
    @Published private(set) var authState = AuthSessionState()
    @Published private(set) var voiceState = VoiceNoteState()
    @Published private(set) var bleState = BleSensorState()

    private let repository: WellnessRepository
    private let connectivity = WatchConnectivityManager()
    private let bluetooth = BluetoothSensorManager()
    private let healthKit = HealthKitManager()
    private let voiceNotes = VoiceNoteManager()
    private var timerTask: Task<Void, Never>?
    private var heartRateTask: Task<Void, Never>?
    private var heartRateStep = 0

    init(repository: WellnessRepository = MockWellnessRepository()) {
        self.repository = repository
        connectivity.onStatusChange = { [weak self] status in
            Task { @MainActor in self?.syncStatus = status }
        }
        connectivity.onAuthMessage = { [weak self] account in
            Task { @MainActor in
                self?.authState = AuthSessionState(
                    isSignedIn: true,
                    accountLabel: account,
                    statusMessage: "Signed in via iPhone"
                )
            }
        }
        bluetooth.onStateChange = { [weak self] state in
            Task { @MainActor in self?.bleState = state }
        }
        healthKit.onSourceChange = { [weak self] source in
            Task { @MainActor in self?.sensorSource = source }
        }
        healthKit.onHeartRateSample = { [weak self] bpm in
            Task { @MainActor in
                self?.metrics = self?.metrics.recordingHeartRate(bpm) ?? DailyMetrics()
            }
        }
        healthKit.onDailyStats = { [weak self] steps, calories in
            Task { @MainActor in
                guard let self else { return }
                if steps > 0 { self.metrics.steps = steps }
                if calories > 0 { self.metrics.activeCalories = calories }
                self.persistAndReloadWidgets()
            }
        }
        voiceNotes.onStateChange = { [weak self] state in
            Task { @MainActor in self?.voiceState = state }
        }

        connectivity.activate()
        healthKit.requestAuthorizationAndRefresh()
        persistAndReloadWidgets()
    }

    func addHydrationCup() {
        metrics = metrics.adjustingHydration(by: DailyMetrics.cupSizeMl)
        healthKit.saveHydration(deltaMl: DailyMetrics.cupSizeMl)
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

    func startOAuthPkceSignIn() {
        let verifier = UUID().uuidString.replacingOccurrences(of: "-", with: "") +
            UUID().uuidString.replacingOccurrences(of: "-", with: "")
        let state = UUID().uuidString
        let urlString = OAuthConfig().buildAuthorizationURLString(codeVerifier: verifier, state: state)

        if connectivity.requestOAuthOnPhone(authURL: urlString) {
            authState = AuthSessionState(
                isSignedIn: true,
                accountLabel: "demo@pulseflow.app",
                statusMessage: "Sent OAuth PKCE prompt to iPhone"
            )
        } else {
            authState = AuthSessionState(
                isSignedIn: true,
                accountLabel: "demo@pulseflow.app",
                statusMessage: "Demo session active (no phone)"
            )
        }
    }

    func signOutOAuth() {
        authState = AuthSessionState(isSignedIn: false, accountLabel: nil, statusMessage: "Signed out")
    }

    func toggleVoiceRecording() {
        voiceNotes.toggleRecording()
    }

    func playVoiceRecording() {
        voiceNotes.play()
    }

    func clearVoiceRecording() {
        voiceNotes.clear()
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
        if healthKit.startLiveHeartRateIfSupported() {
            return
        }
        sensorSource = "Simulated HR (fallback)"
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
        healthKit.stopLiveHeartRate()
        heartRateTask?.cancel()
        heartRateTask = nil
    }

    func handleBackgroundRefresh() {
        healthKit.fetchTodayTotals()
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
        healthKit.stopLiveHeartRate()
    }
}
