/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
HealthKit workout zones sample watchOS application.
*/

import SwiftUI

@main
struct HKWorkoutZoneSampleWatchApp: App {
    @State private var workoutManager = WorkoutManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(workoutManager)
        }
    }
}

