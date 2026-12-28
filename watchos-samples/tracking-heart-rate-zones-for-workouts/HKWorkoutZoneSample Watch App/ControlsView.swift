/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A SwiftUI view that shows the workout controls.
*/

import SwiftUI
import HealthKit

struct ControlsView: View {
    @Environment(WorkoutManager.self) var workoutManager

    var body: some View {
        VStack(spacing: 10) {
            Button {
                workoutManager.togglePause()
            } label: {
                Image(systemName: workoutManager.state == .running ? "pause.fill" : "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.yellow)

            Button {
                withAnimation { workoutManager.endWorkout() }
            } label: {
                Image(systemName: "xmark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
        }
        .padding(.horizontal)
    }
}

#Preview {
    ControlsView()
        .environment(WorkoutManager())
}
