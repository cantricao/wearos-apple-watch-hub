/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A SwiftUI view that shows a countdown timer.
*/

import SwiftUI
import HealthKit

struct ContentView: View {
    @Environment(WorkoutManager.self) var workoutManager

    var body: some View {
        Group {
            switch workoutManager.state {
            case .notStarted:
                NavigationStack {
                    StartView()
                }
            case .prepared:
                CountDownView()
                    .transition(.opacity)
            case .running, .paused:
                NavigationStack {
                    SessionView()
                }
            case .stopped, .ended:
                NavigationStack {
                    SummaryView()
                }
            @unknown default:
                fatalError("Unknown HKWorkoutSessionState in \(#function)")
            }
        }
        .animation(.easeInOut, value: workoutManager.state)
    }
}

