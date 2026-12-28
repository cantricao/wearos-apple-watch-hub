import Foundation
import WorkoutKit
import HealthKit

/// Builds and schedules custom WorkoutKit interval workouts directly to Apple Watch
/// from the paired iPhone companion app (iOS 17+).
@MainActor
final class WorkoutKitScheduler: ObservableObject {
    @Published var statusMessage = "Ready to schedule WorkoutKit plan"

    func scheduleTempoRun(name: String, workMinutes: Double, recoveryMinutes: Double) async {
        let warmup = WorkoutStep(goal: .time(5, .minutes))
        let work = IntervalStep(.work, goal: .time(workMinutes, .minutes))
        let recovery = IntervalStep(.recovery, goal: .time(recoveryMinutes, .minutes))
        let block = IntervalBlock(steps: [work, recovery], iterations: 2)
        let cooldown = WorkoutStep(goal: .time(4, .minutes))

        let custom = CustomWorkout(
            activity: .running,
            location: .outdoor,
            displayName: name,
            warmup: warmup,
            blocks: [block],
            cooldown: cooldown
        )
        let plan = WorkoutPlan(.custom(custom))

        let authState = await WorkoutScheduler.shared.requestAuthorization()
        guard authState == .authorized else {
            statusMessage = "WorkoutKit authorization: \(String(describing: authState))"
            return
        }

        let targetDate = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: targetDate)
        await WorkoutScheduler.shared.schedule(plan, at: components)
        statusMessage = "Scheduled '\(name)' to Apple Watch Workout app"
    }
}
