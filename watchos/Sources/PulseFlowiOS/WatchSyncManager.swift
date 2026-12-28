import Foundation
import WatchConnectivity
import PulseFlowCore

/// iOS-side WatchConnectivity manager relaying hydration/steps/tasks and OAuth results
/// between iPhone and the paired Apple Watch.
@MainActor
final class WatchSyncManager: NSObject, ObservableObject, WCSessionDelegate {
    @Published var isPairedWatchReachable = false
    @Published var lastSnapshotSummary = "No watch snapshot received yet"
    @Published var oauthStatus = "Not signed in"
    @Published var syncLog = "Ready"

    override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        } else {
            syncLog = "WatchConnectivity unsupported"
        }
    }

    func pushHydration(_ hydrationMl: Int) {
        PulseAppGroup.defaults.set(hydrationMl, forKey: "hydration_ml")
        guard WCSession.isSupported(), WCSession.default.activationState == .activated else {
            syncLog = "Saved \(hydrationMl) ml locally (no watch)"
            return
        }
        do {
            try WCSession.default.updateApplicationContext([
                "hydrationMl": hydrationMl,
                "updatedAt": Date().timeIntervalSince1970
            ])
            syncLog = "Queued \(hydrationMl) ml to WatchConnectivity"
        } catch {
            syncLog = "Sync failed: \(error.localizedDescription)"
        }
    }

    func sendOAuthConfirmation(accountLabel: String) {
        oauthStatus = "Signed in as \(accountLabel)"
        guard WCSession.isSupported(), WCSession.default.isReachable else {
            syncLog = "OAuth saved on iPhone (\(accountLabel))"
            return
        }
        WCSession.default.sendMessage(["oauth_account": accountLabel], replyHandler: nil)
        syncLog = "Forwarded OAuth (\(accountLabel)) to watch"
    }

    // MARK: - WCSessionDelegate

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        Task { @MainActor in
            self.isPairedWatchReachable = session.isReachable
            if let error {
                self.syncLog = "Activation error: \(error.localizedDescription)"
            }
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in
            self.isPairedWatchReachable = session.isReachable
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        let hydration = applicationContext["hydrationMl"] as? Int ?? 0
        let steps = applicationContext["steps"] as? Int ?? 0
        let hr = applicationContext["heartRateBpm"] as? Int ?? 0
        Task { @MainActor in
            self.lastSnapshotSummary = "Hydration \(hydration) ml · Steps \(steps) · HR \(hr) BPM"
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        if let type = message["type"] as? String, type == "oauth_request" {
            Task { @MainActor in
                self.oauthStatus = "Watch requested OAuth sign-in"
            }
        }
    }
}
