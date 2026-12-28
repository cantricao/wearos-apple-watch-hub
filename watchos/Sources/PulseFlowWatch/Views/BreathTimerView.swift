import SwiftUI
import WatchKit
import PulseFlowCore

struct BreathTimerView: View {
    @ObservedObject var viewModel: PulseFlowViewModel

    private var orbScale: CGFloat {
        let state = viewModel.breathState
        guard state.isRunning else { return 0.58 }
        switch state.currentPhase {
        case .inhale: return 1.0
        case .hold: return 0.96
        case .exhale: return 0.55
        }
    }

    private var statusText: String {
        let state = viewModel.breathState
        if state.isCompleted { return "Session complete" }
        if state.isRunning { return state.currentPhase.rawValue }
        return "Ready"
    }

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(PulseTheme.breath.opacity(0.22))
                Circle()
                    .fill(PulseTheme.breath.opacity(0.72))
                    .scaleEffect(orbScale)
                    .animation(.easeInOut(duration: 1.2), value: orbScale)
                Text(viewModel.breathState.isCompleted ? "Done" : viewModel.breathState.formattedRemaining)
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(PulseTheme.textPrimary)
            }
            .frame(width: 66, height: 66)

            Text(statusText)
                .font(.caption2)
                .foregroundStyle(PulseTheme.breath)

            HStack(spacing: 4) {
                ForEach([1, 3, 5], id: \.self) { minutes in
                    let selected = viewModel.breathState.durationMinutes == minutes
                    Button("\(minutes)m") {
                        viewModel.selectBreathDuration(minutes)
                    }
                    .font(.caption2)
                    .buttonStyle(.borderedProminent)
                    .tint(selected ? PulseTheme.breath : PulseTheme.surfaceVariant)
                    .foregroundStyle(selected ? .black : PulseTheme.textPrimary)
                }
            }

            HStack(spacing: 8) {
                Button(viewModel.breathState.isRunning ? "Pause" : "Start") {
                    WKInterfaceDevice.current().play(.start)
                    viewModel.toggleBreathTimer()
                }
                .font(.caption2.weight(.semibold))
                .buttonStyle(.borderedProminent)
                .tint(PulseTheme.breath)
                .foregroundStyle(.black)

                Button("Reset") {
                    WKInterfaceDevice.current().play(.click)
                    viewModel.resetBreathTimer()
                }
                .font(.caption2)
                .buttonStyle(.bordered)
            }
        }
        .padding(.horizontal, 6)
        .navigationTitle("Breathe")
        .pulseContainerBackground(tint: PulseTheme.breath, oledTrueBlack: viewModel.oledTrueBlack)
    }
}
