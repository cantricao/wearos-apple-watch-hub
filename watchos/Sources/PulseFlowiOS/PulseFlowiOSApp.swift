import SwiftUI
import SwiftData
import PulseFlowCore

@main
struct PulseFlowiOSApp: App {
    @StateObject private var syncManager = WatchSyncManager()
    @StateObject private var workoutScheduler = WorkoutKitScheduler()
    @StateObject private var oauthCoordinator = OAuthCoordinator()

    var body: some Scene {
        WindowGroup {
            CompanionRootView(
                syncManager: syncManager,
                workoutScheduler: workoutScheduler,
                oauthCoordinator: oauthCoordinator
            )
            .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            PersistedMetricsRecord.self,
            PersistedTaskRecord.self,
            PersistedWorkoutRecord.self
        ])
    }
}

private struct CompanionRootView: View {
    @ObservedObject var syncManager: WatchSyncManager
    @ObservedObject var workoutScheduler: WorkoutKitScheduler
    @ObservedObject var oauthCoordinator: OAuthCoordinator

    @State private var hydrationMl: Double = 1250
    @State private var workoutName = "Tempo Intervals"
    @State private var workMinutes: Double = 12
    @State private var recoveryMinutes: Double = 3

    var body: some View {
        TabView {
            NavigationStack {
                Form {
                    Section("Watch Status") {
                        LabeledContent("Reachable", value: syncManager.isPairedWatchReachable ? "Yes" : "No")
                        Text(syncManager.lastSnapshotSummary)
                            .font(.caption)
                        Text(syncManager.syncLog)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Section("Push Hydration") {
                        Slider(value: $hydrationMl, in: 0...4000, step: 250)
                        Button("Push \(Int(hydrationMl)) ml to Watch") {
                            syncManager.pushHydration(Int(hydrationMl))
                        }
                    }
                }
                .navigationTitle("PulseFlow Watch")
            }
            .tabItem {
                Label("Watch", systemImage: "applewatch")
            }

            NavigationStack {
                Form {
                    Section("Custom WorkoutKit Plan") {
                        TextField("Workout Name", text: $workoutName)
                        Stepper("Work: \(Int(workMinutes)) min", value: $workMinutes, in: 2...30)
                        Stepper("Recovery: \(Int(recoveryMinutes)) min", value: $recoveryMinutes, in: 1...10)
                    }
                    Section {
                        Button("Schedule to Apple Watch") {
                            Task {
                                await workoutScheduler.scheduleTempoRun(
                                    name: workoutName,
                                    workMinutes: workMinutes,
                                    recoveryMinutes: recoveryMinutes
                                )
                            }
                        }
                        Text(workoutScheduler.statusMessage)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .navigationTitle("Workouts")
            }
            .tabItem {
                Label("Workouts", systemImage: "figure.run")
            }

            NavigationStack {
                Form {
                    Section("OAuth 2.0 PKCE") {
                        Text(syncManager.oauthStatus)
                            .font(.caption)
                        Button("Complete Demo Sign-In") {
                            syncManager.sendOAuthConfirmation(accountLabel: "demo@pulseflow.app")
                        }
                        Button("Launch OAuth Browser Session") {
                            oauthCoordinator.startSignIn { account in
                                syncManager.sendOAuthConfirmation(accountLabel: account)
                            }
                        }
                    }
                }
                .navigationTitle("Account")
            }
            .tabItem {
                Label("OAuth", systemImage: "person.badge.key")
            }
        }
    }
}
