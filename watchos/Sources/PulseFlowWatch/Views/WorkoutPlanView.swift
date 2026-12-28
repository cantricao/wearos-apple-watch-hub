import SwiftUI
import PulseFlowCore

/// Previews structured interval workouts mirroring WorkoutKit's CustomWorkout model.
/// Authoring/scheduling WorkoutPlan via WorkoutScheduler runs in a paired iOS companion app.
struct WorkoutPlanView: View {
    let plan: CustomWorkoutPlan
    var oledTrueBlack: Bool = true

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.name)
                        .font(.headline)
                        .foregroundStyle(PulseTheme.calories)
                    Text("\(plan.activityType) · \(plan.totalMinutes) min")
                        .font(.caption2)
                        .foregroundStyle(PulseTheme.textMuted)
                }
                .listRowBackground(Color.clear)
            }

            Section("Intervals") {
                ForEach(plan.steps) { interval in
                    HStack {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(interval.kind.rawValue)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(PulseTheme.textPrimary)
                            Text("Zone: \(interval.targetZone.rawValue)")
                                .font(.caption2)
                                .foregroundStyle(PulseTheme.textMuted)
                        }
                        Spacer()
                        Text("\(interval.durationMinutes)m")
                            .font(.headline)
                            .foregroundStyle(PulseTheme.calories)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .navigationTitle("Workout")
        .pulseContainerBackground(tint: PulseTheme.calories, oledTrueBlack: oledTrueBlack)
    }
}
