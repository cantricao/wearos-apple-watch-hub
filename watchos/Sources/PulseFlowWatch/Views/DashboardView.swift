import SwiftUI
import PulseFlowCore

struct DashboardView: View {
    @ObservedObject var viewModel: PulseFlowViewModel

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 6) {
                        ActivityRingsView(
                            stepProgress: viewModel.metrics.stepProgress,
                            calorieProgress: viewModel.metrics.calorieProgress,
                            hydrationProgress: viewModel.metrics.hydrationProgress,
                            steps: viewModel.metrics.steps
                        )
                        HStack(spacing: 10) {
                            RingLegendDot(color: PulseTheme.steps, text: "\(viewModel.metrics.steps)")
                            RingLegendDot(color: PulseTheme.calories, text: "\(viewModel.metrics.activeCalories) kcal")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .listRowBackground(Color.clear)
                }

                Section {
                    NavigationLink {
                        HydrationView(viewModel: viewModel)
                    } label: {
                        NavRowLabel(
                            systemImage: "drop.fill",
                            tint: PulseTheme.hydration,
                            title: "Hydration",
                            subtitle: "\(viewModel.metrics.hydrationMl) / \(viewModel.metrics.hydrationGoalMl) ml"
                        )
                    }

                    NavigationLink {
                        TasksView(viewModel: viewModel)
                    } label: {
                        let done = viewModel.tasks.filter(\.isCompleted).count
                        NavRowLabel(
                            systemImage: "checkmark.circle.fill",
                            tint: PulseTheme.steps,
                            title: "Daily Habits",
                            subtitle: "\(done) / \(viewModel.tasks.count) complete"
                        )
                    }

                    NavigationLink {
                        WorkoutPlanView(plan: viewModel.workoutPlan, oledTrueBlack: viewModel.oledTrueBlack)
                    } label: {
                        NavRowLabel(
                            systemImage: "figure.run",
                            tint: PulseTheme.calories,
                            title: "Workout Plan",
                            subtitle: viewModel.workoutPlan.name
                        )
                    }

                    NavigationLink {
                        BreathTimerView(viewModel: viewModel)
                    } label: {
                        NavRowLabel(
                            systemImage: "wind",
                            tint: PulseTheme.breath,
                            title: "Breathe",
                            subtitle: "Guided box timer"
                        )
                    }

                    NavigationLink {
                        HeartRateView(viewModel: viewModel)
                    } label: {
                        NavRowLabel(
                            systemImage: "heart.fill",
                            tint: PulseTheme.heartRate,
                            title: "Heart Rate",
                            subtitle: "\(viewModel.metrics.heartRateBpm) BPM · \(viewModel.metrics.heartRateZone.rawValue)"
                        )
                    }

                    NavigationLink {
                        VoiceNoteView(viewModel: viewModel)
                    } label: {
                        NavRowLabel(
                            systemImage: "mic.fill",
                            tint: PulseTheme.steps,
                            title: "Voice Note",
                            subtitle: "Quick audio memo"
                        )
                    }

                    NavigationLink {
                        ConnectView(viewModel: viewModel)
                    } label: {
                        NavRowLabel(
                            systemImage: "arrow.triangle.2.circlepath",
                            tint: PulseTheme.hydration,
                            title: "Connect",
                            subtitle: viewModel.syncStatus.isPhoneReachable ? "iPhone reachable" : "Sync, OAuth & BLE"
                        )
                    }
                }
            }
            .navigationTitle("PulseFlow")
            .pulseContainerBackground(tint: PulseTheme.steps, oledTrueBlack: viewModel.oledTrueBlack)
        }
    }
}

private struct RingLegendDot: View {
    let color: Color
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text(text)
                .font(.caption2)
                .foregroundStyle(PulseTheme.textMuted)
        }
    }
}

private struct NavRowLabel: View {
    let systemImage: String
    let tint: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(tint)
                .frame(width: 20)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(PulseTheme.textPrimary)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(PulseTheme.textMuted)
            }
        }
    }
}
