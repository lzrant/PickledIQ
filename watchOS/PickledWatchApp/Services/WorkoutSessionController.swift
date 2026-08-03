import Foundation

#if canImport(HealthKit)
import HealthKit

final class WorkoutSessionController: NSObject, HKWorkoutSessionDelegate {
    private let healthStore = HKHealthStore()
    private var session: HKWorkoutSession?

    func start() {
        let configuration = HKWorkoutConfiguration()
        if #available(watchOS 10.0, *) {
            configuration.activityType = .pickleball
        } else {
            configuration.activityType = .tennis
        }
        configuration.locationType = .outdoor

        do {
            session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            session?.delegate = self
            session?.startActivity(with: .now)
        } catch {
            session = nil
        }
    }

    func stop() {
        session?.end()
        session = nil
    }

    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {}
    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {}
}
#else
final class WorkoutSessionController {
    func start() {}
    func stop() {}
}
#endif
