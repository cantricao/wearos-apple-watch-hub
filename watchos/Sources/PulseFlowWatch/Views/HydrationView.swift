import SwiftUI
import WatchKit
import PulseFlowCore

struct HydrationView: View {
    @ObservedObject var viewModel: PulseFlowViewModel
    @State private var crownValue: Double = 1250
    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(PulseTheme.hydration.opacity(0.2), lineWidth: 7)
                .accessibilityHidden(true)
            Circle()
                .trim(from: 0, to: viewModel.metrics.hydrationProgress)
                .stroke(PulseTheme.hydration, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.25), value: viewModel.metrics.hydrationProgress)
                .accessibilityHidden(true)

            VStack(spacing: 4) {
                Text("Hydration")
                    .font(.caption2)
                    .foregroundStyle(PulseTheme.hydration)
                Text("\(viewModel.metrics.hydrationMl) ml")
                    .font(.system(.title3, design: .rounded).bold())
                    .foregroundStyle(PulseTheme.textPrimary)
                Text("of \(viewModel.metrics.hydrationGoalMl) ml goal")
                    .font(.system(size: 10))
                    .foregroundStyle(PulseTheme.textMuted)

                HStack(spacing: 12) {
                    Button {
                        WKInterfaceDevice.current().play(.click)
                        viewModel.removeHydrationCup()
                        crownValue = Double(viewModel.metrics.hydrationMl)
                    } label: {
                        Image(systemName: "minus")
                            .font(.headline)
                    }
                    .buttonStyle(.bordered)
                    .frame(width: 44, height: 34)
                    .accessibilityLabel("Remove 250 milliliters")

                    Button {
                        WKInterfaceDevice.current().play(.success)
                        viewModel.addHydrationCup()
                        crownValue = Double(viewModel.metrics.hydrationMl)
                    } label: {
                        Image(systemName: "plus")
                            .font(.headline)
                            .foregroundStyle(.black)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(PulseTheme.hydration)
                    .frame(width: 44, height: 34)
                    .accessibilityLabel("Add 250 milliliters")
                }
                .padding(.top, 4)

                Text("Turn Crown ±250 ml")
                    .font(.system(size: 9))
                    .foregroundStyle(PulseTheme.textMuted)
            }
        }
        .padding(6)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Daily hydration")
        .accessibilityValue("\(viewModel.metrics.hydrationMl) of \(viewModel.metrics.hydrationGoalMl) milliliters")
        .accessibilityHint("Swipe up or down, or turn the Digital Crown, to adjust by 250 milliliters.")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                viewModel.addHydrationCup()
            case .decrement:
                viewModel.removeHydrationCup()
            @unknown default:
                break
            }
            crownValue = Double(viewModel.metrics.hydrationMl)
        }
        .focusable(true)
        .focused($isFocused)
        .digitalCrownRotation(
            $crownValue,
            from: 0,
            through: Double(viewModel.metrics.hydrationGoalMl * 2),
            by: Double(DailyMetrics.cupSizeMl),
            sensitivity: .medium,
            isContinuous: false,
            isHapticFeedbackEnabled: true
        )
        .onChange(of: crownValue) { _, newValue in
            viewModel.setHydrationMl(Int(newValue.rounded()))
        }
        .onAppear {
            crownValue = Double(viewModel.metrics.hydrationMl)
            isFocused = true
        }
        .navigationTitle("Hydration")
        .pulseContainerBackground(tint: PulseTheme.hydration, oledTrueBlack: viewModel.oledTrueBlack, opacity: 0.2)
    }
}
