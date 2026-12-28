/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A SwiftUI view that displays a a graph of heart rate zone durations.
*/

import SwiftUI
import HealthKit

struct HeartRateZoneView: View {
    @Environment(WorkoutManager.self) var workoutManager

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            zoneHeader
                #if os(iOS)
                .frame(minHeight: 44)
                #endif
            if let zones = workoutManager.heartRateZones {
                ZoneBarChart(zones: zones)
            } else {
                Spacer()
                Text("Waiting for\nzone data")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .font(.caption)
                    .frame(maxWidth: .infinity)
                Spacer()
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var zoneHeader: some View {
        HStack(spacing: 6) {
            if let zones = workoutManager.heartRateZones,
               let currentIndex = zones.currentZoneIndex {
                Circle()
                    .fill(zoneColor(index: currentIndex, total: zones.zoneCount))
                    #if os(iOS)
                    .frame(width: 16, height: 16)
                    #else
                    .frame(width: 12, height: 12)
                    #endif
                Text("Zone \(currentIndex + 1)")
                    #if os(iOS)
                    .font(.title)
                    #else
                    .font(.title3)
                    #endif
                    .fontWeight(.semibold)
            } else {
                Text("Heart Rate Zones")
                    #if os(iOS)
                    .font(.title3)
                    #else
                    .font(.headline)
                    #endif
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let heartRate = workoutManager.metrics.heartRate {
                Label("\(Int(heartRate))", systemImage: "heart.fill")
                    #if os(iOS)
                    .font(.title3)
                    #else
                    .font(.subheadline)
                    #endif
                    .foregroundStyle(.red)
            }
        }
    }
}

// MARK: - Bar Chart

struct ZoneBarChart: View {
    let zones: ZoneDisplayData

    @State private var totalColumnHeight: CGFloat = 0

    private let indicatorHeight: CGFloat = 12
    #if os(iOS)
    private let labelHeight: CGFloat = 20
    #else
    private let labelHeight: CGFloat = 14
    #endif
    private let totalSpacing: CGFloat = 6
    private var barAreaHeight: CGFloat {
        totalColumnHeight - indicatorHeight - labelHeight - totalSpacing
    }

    private var maxDuration: TimeInterval {
        zones.durations.max() ?? 1
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(0..<zones.zoneCount, id: \.self) { zoneIndex in
                let isCurrent = zones.currentZoneIndex == zoneIndex
                let noActiveZone = zones.currentZoneIndex == nil
                let color = zoneColor(index: zoneIndex, total: zones.zoneCount)
                let duration = zones.durations.indices.contains(zoneIndex) ? zones.durations[zoneIndex] : 0
                let proportion = CGFloat(maxDuration > 0 ? duration / maxDuration : 0)
                let barHeight = max(4, proportion * barAreaHeight)

                VStack(spacing: 2) {
                    // Down-arrow indicator above the current zone bar
                    Image(systemName: "arrowtriangle.down.fill")
                        .font(.system(size: 7))
                        .foregroundStyle(color)
                        .opacity(isCurrent ? 1 : 0)
                        .frame(height: indicatorHeight)

                    // The spacer pushes the bar to the bottom of the column.
                    Spacer(minLength: 0)

                    // The zone bar has full opacity during the summary (no active zone), and dims when inactive during workout.
                    RoundedRectangle(cornerRadius: 3)
                        .fill(color.opacity(isCurrent || noActiveZone ? 1.0 : 0.4))
                        .frame(height: barHeight)
                        .overlay(
                            RoundedRectangle(cornerRadius: 3)
                                .strokeBorder(color, lineWidth: 1.5)
                                .opacity(isCurrent ? 1 : 0)
                        )

                    // The zone number label.
                    Text("\(zoneIndex + 1)")
                        #if os(iOS)
                        .font(.system(size: 14, weight: isCurrent ? .bold : .regular))
                        #else
                        .font(.system(size: 9, weight: isCurrent ? .bold : .regular))
                        #endif
                        .foregroundStyle(isCurrent || noActiveZone ? .primary : .secondary)
                        .frame(height: labelHeight)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { totalColumnHeight = $0 }
    }
}

// MARK: - Preview

#Preview("Active zone") {
    let workoutManager = WorkoutManager()
    workoutManager.metrics = MetricsModel(elapsedTime: 900,
                                          heartRate: 162,
                                          activeEnergy: 350,
                                          distance: nil,
                                          supportsDistance: false)
    workoutManager.heartRateZones = ZoneDisplayData(
        zoneCount: 5,
        currentZoneIndex: 3,
        durations: [420, 180, 60, 110, 30]
    )
    return HeartRateZoneView()
        .frame(maxHeight: .infinity)
        .environment(workoutManager)
}

#Preview("Waiting for data") {
    HeartRateZoneView()
        .environment(WorkoutManager())
}
