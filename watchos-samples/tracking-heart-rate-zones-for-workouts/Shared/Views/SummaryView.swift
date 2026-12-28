/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A SwiftUI view that shows the workout summary information.
*/

import SwiftUI
import HealthKit

struct SummaryView: View {
    @Environment(WorkoutManager.self) var workoutManager

    var durationFormatter: DateComponentsFormatter {
        let dateComponentsFormatter = DateComponentsFormatter()
        dateComponentsFormatter.allowedUnits = [.hour, .minute, .second]
        dateComponentsFormatter.zeroFormattingBehavior = .pad
        return dateComponentsFormatter
    }

    var body: some View {
        if workoutManager.workout == nil {
            VStack {
                Spacer()
                ProgressView("Saving workout")
                    .tint(.accentColor)
                Spacer()
            }
        } else {
            List {
                // The workout type header.
                Label(
                    workoutManager.workoutConfiguration?.name ?? "Workout",
                    systemImage: workoutManager.workoutConfiguration?.symbol ?? "figure.walk"
                )
                .foregroundStyle(Color.accentColor)
                #if os(iOS)
                .font(.title3)
                #else
                .font(.headline)
                #endif

                SummaryMetricRow(
                    title: "Duration",
                    value: durationFormatter.string(from: workoutManager.workout?.duration ?? 0) ?? "--",
                    color: .yellow
                )

                if workoutManager.workoutConfiguration?.supportsDistance ?? false {
                    SummaryMetricRow(
                        title: "Distance",
                        value: Measurement(
                            value: workoutManager.workout?.totalDistance?.doubleValue(for: .meter()) ?? 0,
                            unit: UnitLength.meters
                        ).formatted(.measurement(width: .abbreviated, usage: .road)),
                        color: .green
                    )
                }

                SummaryMetricRow(
                    title: "Energy",
                    value: Measurement(
                        value: workoutManager.workout?
                            .statistics(for: HKQuantityType(.activeEnergyBurned))?
                            .sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0,
                        unit: UnitEnergy.kilocalories
                    ).formatted(.measurement(width: .abbreviated, usage: .workout)),
                    color: .pink
                )

                if let workout = workoutManager.workout,
                   let heartRateZoneGroup = workout.zoneGroupsByType?[HKQuantityType(.heartRate)] {
                    let zones = ZoneDisplayData(
                        zoneCount: heartRateZoneGroup.configuration.zones.count,
                        currentZoneIndex: nil,
                        durations: heartRateZoneGroup.zoneDurations.map(\.duration)
                    )
                    
#if os(watchOS)
                    let title = "HR Zones"
#else
                    let title = "Heart Rate Zones"
#endif

                    NavigationLink {
                        ZoneDetailView(title: title, zones: zones)
                    } label: {
                        Label("Heart Rate Zones", systemImage: "heart.fill")
                            .foregroundStyle(.red)
                            #if os(iOS)
                            .font(.title3)
                            #else
                            .font(.headline)
                            #endif
                    }
                }

#if os(watchOS)
                Button(action: {
                    withAnimation { workoutManager.resetWorkout() }
                }) {
                    Text("Done").frame(maxWidth: .infinity)
                }
#endif
            }
#if !os(watchOS)
            .navigationTitle("Summary")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        withAnimation { workoutManager.resetWorkout() }
                    }
                }
            }
#endif
        }
    }
}

// MARK: - Zone Detail View

private struct ZoneDetailView: View {
    let title: String
    let zones: ZoneDisplayData

    var body: some View {
        #if os(watchOS)
        List {
            ZoneBarChart(zones: zones)
                .frame(height: 160)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

            ForEach(0..<zones.zoneCount, id: \.self) { zoneIndex in
                let duration = zones.durations.indices.contains(zoneIndex) ? zones.durations[zoneIndex] : 0
                HStack(spacing: 8) {
                    Circle()
                        .fill(zoneColor(index: zoneIndex, total: zones.zoneCount))
                        .frame(width: 10, height: 10)
                    Text("Zone \(zoneIndex + 1)")
                        .font(.caption)
                    Spacer()
                    Text(formatZoneDuration(duration))
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(duration > 0 ? .primary : .secondary)
                }
            }
        }
        .navigationTitle(title)
        #else
        List {
            ZoneBarChart(zones: zones)
                .frame(height: 280)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

            ForEach(0..<zones.zoneCount, id: \.self) { zoneIndex in
                let duration = zones.durations.indices.contains(zoneIndex) ? zones.durations[zoneIndex] : 0
                HStack(spacing: 8) {
                    Circle()
                        .fill(zoneColor(index: zoneIndex, total: zones.zoneCount))
                        .frame(width: 14, height: 14)
                    Text("Zone \(zoneIndex + 1)")
                        .font(.headline)
                    Spacer()
                    Text(formatZoneDuration(duration))
                        .font(.system(.headline, design: .monospaced))
                        .foregroundStyle(duration > 0 ? .primary : .secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle(title)
        #endif
    }
}

// MARK: - Shared Helpers

/// Interpolates zone color from blue (lowest) to red (highest).
/// Shared by `SummaryView` and `HeartRateZoneView`.
func zoneColor(index: Int, total: Int) -> Color {
    let normalized = total > 1 ? Double(index) / Double(total - 1) : 0.5
    let hue = 0.65 * (1.0 - normalized)
    return Color(hue: hue, saturation: 0.85, brightness: 0.95)
}

private func formatZoneDuration(_ seconds: TimeInterval) -> String {
    let total = Int(seconds)
    return String(format: "%d:%02d", total / 60, total % 60)
}

// MARK: - Metric Row

private struct SummaryMetricRow: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                #if os(iOS)
                .font(.subheadline)
                #else
                .font(.caption2)
                #endif
                .foregroundStyle(.secondary)
            Text(value)
                #if os(iOS)
                .font(.system(.title2, design: .rounded).monospacedDigit().lowercaseSmallCaps())
                #else
                .font(.system(.body, design: .rounded).monospacedDigit().lowercaseSmallCaps())
                #endif
                .foregroundStyle(color)
        }
        #if os(iOS)
        .padding(.vertical, 6)
        #endif
    }
}

#Preview {
    NavigationStack {
        SummaryView()
            .environment(WorkoutManager())
    }
}
