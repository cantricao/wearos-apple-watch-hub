import SwiftUI
import Charts
import PulseFlowCore

/// Ported from Apple's "Building a productivity app for Apple Watch" using SwiftUI + Swift Charts
/// (excluding deprecated ClockKit complications).
struct TasksView: View {
    @ObservedObject var viewModel: PulseFlowViewModel

    private var completedCount: Int {
        viewModel.tasks.filter(\.isCompleted).count
    }

    var body: some View {
        List {
            Section {
                Chart(Array(viewModel.metrics.weeklyTaskScores.enumerated()), id: \.offset) { idx, count in
                    BarMark(
                        x: .value("Day", idx + 1),
                        y: .value("Done", count)
                    )
                    .foregroundStyle(idx == viewModel.metrics.weeklyTaskScores.count - 1 ? PulseTheme.steps : PulseTheme.steps.opacity(0.45))
                    .cornerRadius(3)
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .frame(height: 46)
                .accessibilityLabel("Weekly habit completions chart")
                .listRowBackground(Color.clear)
            } header: {
                Text("Habits (\(completedCount)/\(viewModel.tasks.count))")
                    .foregroundStyle(PulseTheme.steps)
            }

            Section {
                ForEach(viewModel.tasks) { task in
                    Button {
                        viewModel.toggleTask(task.id)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(task.isCompleted ? PulseTheme.steps : PulseTheme.textMuted)
                            Text(task.title)
                                .font(.footnote)
                                .strikethrough(task.isCompleted)
                                .foregroundStyle(task.isCompleted ? PulseTheme.textMuted : PulseTheme.textPrimary)
                        }
                    }
                    .accessibilityValue(task.isCompleted ? "Completed" : "Not completed")
                }
            }
        }
        .navigationTitle("Habits")
        .pulseContainerBackground(tint: PulseTheme.steps, oledTrueBlack: viewModel.oledTrueBlack)
    }
}
