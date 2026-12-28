/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A view model representation that determines the app state to display.
*/

import Foundation
import SwiftUI
import HealthKit

@Observable
@MainActor
class NavigationModel {
    enum NavigationState {
        case startView
        case countdownView
        case sessionView
        case summaryView
    }

    var viewState: NavigationState = .startView

    func observeWorkoutManager(workoutManager: WorkoutManager) {
        withObservationTracking {
            switch workoutManager.state {
            case .notStarted:
                self.viewState = .startView
            case .prepared:
                self.viewState = .countdownView
            case .running, .paused:
                self.viewState = .sessionView
            case .stopped, .ended:
                self.viewState = .summaryView
            @unknown default:
                fatalError("Unknown HKWorkoutSessionState in \(#function)")
            }
        } onChange: {
            Task { @MainActor in
                self.observeWorkoutManager(workoutManager: workoutManager)
            }
        }
    }
}
