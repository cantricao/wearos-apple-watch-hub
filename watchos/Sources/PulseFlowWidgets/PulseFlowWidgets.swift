import SwiftUI
import WidgetKit
import PulseFlowCore

// Modern WidgetKit complications & Smart Stack widgets replacing all three
// deprecated ClockKit samples:
// - Displaying essential information on a watch face
// - Creating and updating a complication's timeline
// - Providing Multiple Complications

struct PulseWidgetEntry: TimelineEntry {
    let date: Date
    let hydrationMl: Int
    let hydrationGoalMl: Int
    let steps: Int
    let completedTasks: Int

    var hydrationProgress: Double {
        DailyMetrics.progress(of: hydrationMl, goal: hydrationGoalMl)
    }

    var litersText: String {
        String(format: "%.1fL", Double(hydrationMl) / 1000.0)
    }
}

struct PulseTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PulseWidgetEntry {
        PulseWidgetEntry(date: .now, hydrationMl: 1250, hydrationGoalMl: 2000, steps: 6420, completedTasks: 1)
    }

    func getSnapshot(in context: Context, completion: @escaping (PulseWidgetEntry) -> Void) {
        completion(loadEntry(at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PulseWidgetEntry>) -> Void) {
        let base = loadEntry(at: .now)
        let metrics = DailyMetrics(hydrationMl: base.hydrationMl, hydrationGoalMl: base.hydrationGoalMl)
        let projectedPoints = metrics.projectedHydrationTimeline(hours: 8, halfLifeHours: 6.0)

        let entries = projectedPoints.map { point in
            let entryDate = Calendar.current.date(byAdding: .hour, value: point.hoursAhead, to: .now) ?? .now
            return PulseWidgetEntry(
                date: entryDate,
                hydrationMl: point.projectedMl,
                hydrationGoalMl: base.hydrationGoalMl,
                steps: base.steps,
                completedTasks: base.completedTasks
            )
        }
        let refresh = Calendar.current.date(byAdding: .hour, value: 2, to: .now) ?? .now
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }

    private func loadEntry(at date: Date) -> PulseWidgetEntry {
        let defaults = PulseAppGroup.defaults
        let hydration = defaults.object(forKey: "hydration_ml") as? Int ?? 1250
        let goal = defaults.object(forKey: "hydration_goal_ml") as? Int ?? 2000
        let steps = defaults.object(forKey: "steps") as? Int ?? 6420
        let completed = defaults.object(forKey: "completed_tasks") as? Int ?? 1
        return PulseWidgetEntry(
            date: date,
            hydrationMl: hydration,
            hydrationGoalMl: goal,
            steps: steps,
            completedTasks: completed
        )
    }
}

struct HydrationWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PulseWidgetEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            Gauge(value: entry.hydrationProgress) {
                Image(systemName: "drop.fill")
            } currentValueLabel: {
                Text(entry.litersText)
                    .font(.caption2)
            }
            .gaugeStyle(.accessoryCircular)
            .tint(.cyan)
        case .accessoryCorner:
            Text(entry.litersText)
                .widgetLabel {
                    Gauge(value: entry.hydrationProgress) {
                        Text("Water")
                    }
                    .tint(.cyan)
                }
        case .accessoryInline:
            Label("Water \(entry.litersText)", systemImage: "drop.fill")
        default:
            VStack(alignment: .leading, spacing: 2) {
                Label("Hydration", systemImage: "drop.fill")
                    .font(.caption2)
                    .foregroundStyle(.cyan)
                Text("\(entry.hydrationMl) / \(entry.hydrationGoalMl) ml")
                    .font(.headline)
                ProgressView(value: entry.hydrationProgress)
                    .tint(.cyan)
            }
        }
    }
}

struct DailyActivityWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PulseWidgetEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            VStack(spacing: 0) {
                Image(systemName: "figure.walk")
                    .font(.caption2)
                Text("\(entry.steps / 1000)k")
                    .font(.caption2.bold())
            }
        case .accessoryInline:
            Label("\(entry.steps) steps", systemImage: "figure.walk")
        default:
            VStack(alignment: .leading, spacing: 2) {
                Label("PulseFlow", systemImage: "figure.walk")
                    .font(.caption2)
                    .foregroundStyle(.teal)
                Text("\(entry.steps) steps")
                    .font(.headline)
                Text("\(entry.completedTasks) habits done")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct HydrationComplicationWidget: Widget {
    let kind = "HydrationComplicationWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PulseTimelineProvider()) { entry in
            HydrationWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Hydration")
        .description("Tracks daily water intake and projected timeline.")
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryRectangular, .accessoryInline])
    }
}

struct DailyActivityComplicationWidget: Widget {
    let kind = "DailyActivityComplicationWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PulseTimelineProvider()) { entry in
            DailyActivityWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Daily Activity")
        .description("Shows daily steps and completed habits.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

@main
struct PulseFlowWidgetsBundle: WidgetBundle {
    var body: some Widget {
        HydrationComplicationWidget()
        DailyActivityComplicationWidget()
    }
}
