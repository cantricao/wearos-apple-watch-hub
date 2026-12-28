import Foundation
import WatchConnectivity
import PulseFlowCore

/// Active WatchConnectivity integration using shared App Group defaults (with clean
/// fallback to `UserDefaults.standard` for unsigned Simulator builds).
final class WatchConnectivityManager: NSObject, WCSessionDelegate {
    var onStatusChange: ((SyncStatus) -> Void)?
    var onAuthMessage: ((String) -> Void)?
    private var sentCount = 0

    func activate() {
        guard WCSession.isSupported() else {
            onStatusChange?(SyncStatus(isPhoneReachable: false, statusMessage: "WatchConnectivity unavailable"))
            return
        }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    func syncSnapshot(metrics: DailyMetrics, completedTasks: Int) {
        persistForWidgets(metrics: metrics, completedTasks: completedTasks)
        guard WCSession.isSupported(), WCSession.default.activationState == .activated else {
            onStatusChange?(
                SyncStatus(
                    isPhoneReachable: false,
                    statusMessage: "Saved locally (no paired iPhone)",
                    syncedPackets: sentCount
                )
            )
            return
        }

        let context: [String: Any] = [
            "hydrationMl": metrics.hydrationMl,
            "hydrationGoalMl": metrics.hydrationGoalMl,
            "steps": metrics.steps,
            "heartRateBpm": metrics.heartRateBpm,
            "completedTasks": completedTasks,
            "updatedAt": Date().timeIntervalSince1970
        ]

        do {
            try WCSession.default.updateApplicationContext(context)
            sentCount += 1
            let reachable = WCSession.default.isReachable
            onStatusChange?(
                SyncStatus(
                    isPhoneReachable: reachable,
                    statusMessage: reachable ? "Synced with iPhone" : "Queued for paired iPhone",
                    syncedPackets: sentCount
                )
            )
        } catch {
            onStatusChange?(
                SyncStatus(
                    isPhoneReachable: WCSession.default.isReachable,
                    statusMessage: "Sync failed: \(error.localizedDescription)",
                    syncedPackets: sentCount
                )
            )
        }
    }

    func requestOAuthOnPhone(authURL: String) -> Bool {
        guard WCSession.isSupported(),
              WCSession.default.activationState == .activated,
              WCSession.default.isReachable else {
            return false
        }
        WCSession.default.sendMessage(["type": "oauth_request", "url": authURL], replyHandler: nil)
        return true
    }

    func persistForWidgets(metrics: DailyMetrics, completedTasks: Int) {
        let defaults = PulseAppGroup.defaults
        defaults.set(metrics.hydrationMl, forKey: "hydration_ml")
        defaults.set(metrics.hydrationGoalMl, forKey: "hydration_goal_ml")
        defaults.set(metrics.steps, forKey: "steps")
        defaults.set(completedTasks, forKey: "completed_tasks")
    }

    // MARK: - WCSessionDelegate

    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        let reachable = session.isReachable
        let message: String
        if let error {
            message = "Activation error: \(error.localizedDescription)"
        } else if reachable {
            message = "iPhone reachable"
        } else {
            message = "Standalone mode"
        }
        onStatusChange?(SyncStatus(isPhoneReachable: reachable, statusMessage: message, syncedPackets: sentCount))
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        onStatusChange?(
            SyncStatus(
                isPhoneReachable: reachable,
                statusMessage: reachable ? "iPhone reachable" : "iPhone unreachable",
                syncedPackets: sentCount
            )
        )
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        if let account = message["oauth_account"] as? String {
            onAuthMessage?(account)
        }
    }
}
