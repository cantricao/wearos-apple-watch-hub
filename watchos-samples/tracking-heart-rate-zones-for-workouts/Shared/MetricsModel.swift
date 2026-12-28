/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A view model reprentation for collected types.
*/

import Foundation

struct MetricsModel {
    var elapsedTime: TimeInterval
    var heartRate: Double?
    var activeEnergy: Double?
    var distance: Double?

    var supportsDistance: Bool = false
}

extension MetricsModel: Codable, Hashable, Equatable {
    func getHeartRate() -> String {
        guard let value = heartRate else { return "--" }
        return value.formatted(.number.precision(.fractionLength(0)))
    }

    func getActiveEnergy() -> String {
        guard let value = activeEnergy else { return "--" }
        return Measurement(value: value, unit: UnitEnergy.kilocalories)
            .formatted(.measurement(width: .abbreviated, usage: .workout,
                                    numberFormatStyle: .number.precision(.fractionLength(0))))
    }

    func getDistance() -> String {
        guard let value = distance else { return "--" }
        return Measurement(value: value, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .road))
    }
}
