/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A structure to handle workout configurations and HealthKit extensions
*/

import Foundation
import HealthKit

struct WorkoutTypes {
    /// Add new activity types here to expand supported workouts.
    static let supported: [HKWorkoutActivityType] = [
        .running,
        .cycling,
        .highIntensityIntervalTraining,
        .rowing
    ]

    static var workoutConfigurations: [HKWorkoutConfiguration] {
        supported.map { activityType -> HKWorkoutConfiguration in
            let configuration = HKWorkoutConfiguration()
            configuration.activityType = activityType
            configuration.locationType = .outdoor
            return configuration
        }
    }

    static func distanceQuantityType(for activityType: HKWorkoutActivityType) -> HKQuantityType? {
        switch activityType {
        case .running, .cycling:
            return HKQuantityType(.distanceWalkingRunning)
        default:
            return nil
        }
    }
}

// MARK: - HKWorkoutConfiguration helpers

extension HKWorkoutConfiguration {
    var name: String { "\(activityType.name)" }

    var symbol: String {
        switch activityType {
        case .running:  return "figure.run"
        case .cycling:  return "figure.outdoor.cycle"
        case .highIntensityIntervalTraining: return "figure.highintensity.intervaltraining"
        case .rowing: return "figure.indoor.rowing"
        default:        return activityType.symbol
        }
    }

    var supportsDistance: Bool {
        WorkoutTypes.distanceQuantityType(for: activityType) != nil && locationType == .outdoor
    }
}

// MARK: - HKWorkoutActivityType helpers

extension HKWorkoutActivityType {
    var name: String {
        switch self {
        case .running: return "Running"
        case .cycling: return "Cycling"
        case .highIntensityIntervalTraining: return "High Intensity Interval Training"
        case .rowing: return "Rowing"
        default:       return ""
        }
    }

    var symbol: String {
        switch self {
        case .running:                       return "figure.run"
        case .cycling:  return "figure.outdoor.cycle"
        case .highIntensityIntervalTraining: return "figure.highintensity.intervaltraining"
        case .rowing: return "figure.indoor.rowing"
        default:       return "exclamationmark.questionmark"
        }
    }
}

extension HKWorkoutSessionLocationType: @retroactive CustomStringConvertible {
    public var description: String {
        switch self {
        case .indoor:  return "Indoor"
        case .outdoor: return "Outdoor"
        case .unknown: return "Unknown"
        @unknown default: fatalError("Unknown HKWorkoutSessionLocationType in \(#function)")
        }
    }
}
