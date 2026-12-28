import SwiftUI
import SwiftData
import PulseFlowCore

@main
struct PulseFlowWatchApp: App {
    @StateObject private var viewModel = PulseFlowViewModel()

    var body: some Scene {
        WindowGroup {
            DashboardView(viewModel: viewModel)
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            PersistedMetricsRecord.self,
            PersistedTaskRecord.self,
            PersistedWorkoutRecord.self
        ])
        .backgroundTask(.appRefresh("com.pulseflow.refresh")) {
            await viewModel.handleBackgroundRefresh()
        }
    }
}
