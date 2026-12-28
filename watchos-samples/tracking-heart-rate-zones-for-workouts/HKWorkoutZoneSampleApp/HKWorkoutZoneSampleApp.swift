/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
HealthKit workout zones sample iOS application.
*/

import SwiftUI

@main
struct HKWorkoutZoneSampleApp: App {
    @State private var workoutManager = WorkoutManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(workoutManager)
        }
    }
}
