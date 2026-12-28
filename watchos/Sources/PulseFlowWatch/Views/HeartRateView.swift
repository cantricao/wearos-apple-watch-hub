import SwiftUI
import PulseFlowCore

struct HeartRateView: View {
    @ObservedObject var viewModel: PulseFlowViewModel
    @State private var isPulsing = false

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "heart.fill")
                    .foregroundStyle(PulseTheme.heartRate)
                    .scaleEffect(isPulsing ? 1.14 : 0.92)
                    .animation(
                        .easeInOut(duration: 60.0 / Double(max(viewModel.metrics.heartRateBpm, 45)))
                            .repeatForever(autoreverses: true),
                        value: isPulsing
                    )
                Text(viewModel.sensorSource)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(PulseTheme.heartRate)
                    .lineLimit(1)
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(viewModel.metrics.heartRateBpm)")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundStyle(PulseTheme.textPrimary)
                Text("BPM")
                    .font(.caption2)
                    .foregroundStyle(PulseTheme.textMuted)
            }

            Text("Zone: \(viewModel.metrics.heartRateZone.rawValue)")
                .font(.caption2)
                .foregroundStyle(PulseTheme.textMuted)

            HeartRateBars(samples: viewModel.metrics.recentHeartRates)
                .frame(height: 32)
                .padding(.top, 4)
        }
        .padding(.horizontal, 8)
        .onAppear {
            isPulsing = true
            viewModel.startHeartRateMonitoring()
        }
        .onDisappear {
            viewModel.stopHeartRateMonitoring()
        }
        .navigationTitle("Heart Rate")
        .pulseContainerBackground(tint: PulseTheme.heartRate, oledTrueBlack: viewModel.oledTrueBlack)
    }
}

private struct HeartRateBars: View {
    let samples: [Int]

    var body: some View {
        let minVal = (samples.min() ?? 60) - 6
        let maxVal = (samples.max() ?? 80) + 6
        let range = max(maxVal - minVal, 1)

        HStack(alignment: .bottom, spacing: 5) {
            ForEach(Array(samples.enumerated()), id: \.offset) { index, bpm in
                let ratio = min(max(Double(bpm - minVal) / Double(range), 0.18), 1.0)
                RoundedRectangle(cornerRadius: 3)
                    .fill(index == samples.count - 1 ? PulseTheme.heartRate : PulseTheme.heartRate.opacity(0.42))
                    .frame(maxWidth: .infinity)
                    .frame(height: max(6, 32 * ratio))
            }
        }
    }
}
