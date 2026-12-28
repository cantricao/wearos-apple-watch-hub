/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A SwiftUI view that shows a list of various workouts to start.
*/

import SwiftUI
import HealthKit

struct StartView: View {
    @Environment(WorkoutManager.self) var workoutManager

    var body: some View {
        List(WorkoutTypes.workoutConfigurations, id: \.self) { config in
            Button {
                workoutManager.selectedWorkout = config
            } label: {
                Label(config.name, systemImage: config.symbol)
                    .foregroundStyle(.primary)
            }
        }
        .navigationTitle("Select Workout")
        .onAppear {
            workoutManager.requestAuthorization()
        }
    }
}

#Preview {
    NavigationStack {
        StartView()
            .environment(WorkoutManager())
    }
}
