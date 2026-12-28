import SwiftUI
import SwiftData
import PulseFlowCore

@main
struct PulseFlowWatchApp: App {
    @StateObject private var viewModel = PulseFlowViewModel()

    var body: some Scene {
        WindowGroup {
            RootHostView(viewModel: viewModel)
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

private struct RootHostView: View {
    @ObservedObject var viewModel: PulseFlowViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        DashboardView(viewModel: viewModel)
            .onAppear {
                viewModel.attachModelContext(modelContext)
            }
            .onChange(of: scenePhase) { _, newPhase in
                viewModel.handleScenePhaseChange(newPhase)
            }
    }
}
