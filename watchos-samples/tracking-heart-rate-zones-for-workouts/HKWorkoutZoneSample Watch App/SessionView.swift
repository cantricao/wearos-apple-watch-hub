/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A SwiftUI view that displays the current workout session.
*/

import SwiftUI
import HealthKit

struct SessionView: View {
    @Environment(WorkoutManager.self) var workoutManager

    var body: some View {
        TabView {
            MetricsView()
                .tag(0)
            HeartRateZoneView()
                .frame(maxHeight: 200)
                .tag(1)
            ControlsView()
                .tag(2)
        }
        .tabViewStyle(.verticalPage)
        .navigationTitle(workoutManager.workoutConfiguration?.name ?? "Workout")
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    NavigationStack {
        SessionView()
            .environment(WorkoutManager())
    }
}
