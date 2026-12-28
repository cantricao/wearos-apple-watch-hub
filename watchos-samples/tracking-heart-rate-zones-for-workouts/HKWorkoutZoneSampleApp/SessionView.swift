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
        Image(systemName: "\(workoutManager.workoutConfiguration?.symbol ?? "figure.walk").circle.fill")
                    .font(.system(size: 72))
                    .foregroundColor(.accentColor)
        VStack(alignment: .custom) {
            TabView {
                MetricsView()
                    .tag(0)
                HeartRateZoneView()
                    .frame(maxHeight: 500)
                    .tag(1)
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
        ControlsView()
    }
}

#Preview {
    NavigationStack {
        SessionView()
            .environment(WorkoutManager())
    }
}
