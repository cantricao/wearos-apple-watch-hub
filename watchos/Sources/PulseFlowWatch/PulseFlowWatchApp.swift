import SwiftUI

@main
struct PulseFlowWatchApp: App {
    @StateObject private var viewModel = PulseFlowViewModel()

    var body: some Scene {
        WindowGroup {
            DashboardView(viewModel: viewModel)
                .preferredColorScheme(.dark)
        }
    }
}
