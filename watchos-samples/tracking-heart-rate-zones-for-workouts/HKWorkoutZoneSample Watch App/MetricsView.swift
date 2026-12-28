/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A SwiftUI view that shows the workout metrics.
*/

import SwiftUI
import HealthKit

struct MetricsView: View {
    @Environment(WorkoutManager.self) var workoutManager

    var body: some View {
        TimelineView(
            MetricsTimelineSchedule(
                startDate: workoutManager.builder?.startDate ?? Date(),
                isPaused: workoutManager.session?.state == .paused
            )
        ) { _ in
            VStack(alignment: .leading, spacing: 6) {
                MetricRow(icon: "timer", iconColor: .yellow) {
                    ElapsedTimeView(elapsedTime: workoutManager.builder?.elapsedTime ?? 0)
                }

                MetricRow(icon: "heart.fill", iconColor: .red) {
                    Text(workoutManager.metrics.getHeartRate() + " bpm")
                }

                if workoutManager.metrics.supportsDistance {
                    MetricRow(icon: "lines.measurement.horizontal", iconColor: .green) {
                        Text(workoutManager.metrics.getDistance())
                    }
                }
            }
            .font(.system(.body, design: .rounded).monospacedDigit().lowercaseSmallCaps())
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct MetricRow<Label: View>: View {
    let icon: String
    let iconColor: Color
    @ViewBuilder let label: Label

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(iconColor)
                .frame(width: 20)
            label
        }
    }
}

#Preview {
    let workoutManager = WorkoutManager()
    let configuration = HKWorkoutConfiguration()
    configuration.activityType = .running
    configuration.locationType = .outdoor
    workoutManager.selectedWorkout = configuration
    workoutManager.metrics = MetricsModel(elapsedTime: 720,
                                          heartRate: 145,
                                          activeEnergy: 200,
                                          distance: 3200,
                                          supportsDistance: true)
    
    return MetricsView().environment(workoutManager)
}
