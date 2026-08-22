import Foundation
import PickledShared

#if canImport(HealthKit)
import HealthKit

final class WorkoutSessionController: NSObject, HKWorkoutSessionDelegate {
    private let healthStore = HKHealthStore()
    private var session: HKWorkoutSession?
    private var startedAt: Date?

    func start() {
        let configuration = HKWorkoutConfiguration()
        if #available(watchOS 10.0, *) {
            configuration.activityType = .pickleball
        } else {
            configuration.activityType = .tennis
        }
        configuration.locationType = .outdoor

        do {
            startedAt = Date()
            session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            session?.delegate = self
            session?.startActivity(with: Date())
        } catch {
            startedAt = nil
            session = nil
        }
    }

    func stop() -> WorkoutHealthSummary {
        let duration = startedAt.map { Date().timeIntervalSince($0) } ?? 0
        session?.end()
        session = nil
        startedAt = nil
        return WorkoutSessionController.summary(for: duration)
    }

    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {}
    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {}

    private static func summary(for duration: TimeInterval) -> WorkoutHealthSummary {
        WorkoutHealthSummary(
            activeDuration: duration,
            estimatedActiveEnergyKilocalories: estimatedPickleballCalories(for: duration)
        )
    }

    private static func estimatedPickleballCalories(for duration: TimeInterval) -> Double {
        let hours = max(duration, 0) / 3_600
        return hours * 440
    }
}
#else
final class WorkoutSessionController {
    func start() {}
    func stop() -> WorkoutHealthSummary {
        WorkoutHealthSummary()
    }
}
#endif
