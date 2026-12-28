import SwiftUI

struct ActivityRingsView: View {
    let stepProgress: Double
    let calorieProgress: Double
    let hydrationProgress: Double
    let steps: Int

    var body: some View {
        ZStack {
            RingShape(progress: stepProgress, color: PulseTheme.steps, lineWidth: 8)
            RingShape(progress: calorieProgress, color: PulseTheme.calories, lineWidth: 8)
                .padding(11)
            RingShape(progress: hydrationProgress, color: PulseTheme.hydration, lineWidth: 8)
                .padding(22)

            VStack(spacing: 0) {
                Text("\(steps)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(PulseTheme.textPrimary)
                Text("steps")
                    .font(.system(size: 9))
                    .foregroundStyle(PulseTheme.textMuted)
            }
        }
        .frame(width: 98, height: 98)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(steps) steps, \(Int(calorieProgress * 100)) percent calories, \(Int(hydrationProgress * 100)) percent hydration")
    }
}

private struct RingShape: View {
    let progress: Double
    let color: Color
    let lineWidth: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.22), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.35), value: progress)
        }
    }
}
