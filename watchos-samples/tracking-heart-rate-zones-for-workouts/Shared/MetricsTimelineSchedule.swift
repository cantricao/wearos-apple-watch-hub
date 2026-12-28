/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A timeline schedule to update the Metrics view.
*/

import SwiftUI

struct MetricsTimelineSchedule: TimelineSchedule {
    let startDate: Date
    let isPaused: Bool

    func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnyIterator<Date> {
        var base = PeriodicTimelineSchedule(from: self.startDate, by: 1.0)
            .entries(from: startDate, mode: mode)
        return AnyIterator { isPaused ? nil : base.next() }
    }
}

