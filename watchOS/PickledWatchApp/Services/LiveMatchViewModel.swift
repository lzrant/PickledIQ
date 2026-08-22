import Foundation
import PickledShared

@MainActor
final class LiveMatchViewModel: ObservableObject {
    @Published var score = MatchScore()
    @Published var shotCount = 0
    @Published var latestShot: ShotType = .unknown
    @Published var isRunning = false

    let paddleName = "Selected Paddle"

    private let paddleID = UUID()
    private let motionPipeline = MotionCapturePipeline(classifier: PlaceholderShotClassifier())
    private let workout = WorkoutSessionController()
    private let connectivity = WatchConnectivitySender()
    private var match: Match?

    func startMatch() {
        guard !isRunning else { return }
        let newMatch = Match(format: .doubles, opponents: [], score: score, outcome: .incomplete, paddleBagItemID: paddleID)
        match = newMatch
        isRunning = true
        workout.start()
        connectivity.send(.matchStarted(newMatch))
        motionPipeline.start(paddleID: paddleID) { [weak self] event in
            Task { @MainActor in
                guard let self else { return }
                var trackedEvent = event
                trackedEvent.matchID = self.match?.id
                self.shotCount += 1
                self.latestShot = trackedEvent.type
                self.match?.shotEvents.append(trackedEvent)
                self.connectivity.send(.shotDetected(trackedEvent))
            }
        }
    }

    func endMatch() {
        guard var match else { return }
        isRunning = false
        motionPipeline.stop()
        let workoutSummary = workout.stop()
        match.score = score
        match.outcome = score.ourPoints == score.theirPoints ? .draw : (score.ourPoints > score.theirPoints ? .win : .loss)
        match.duration = workoutSummary.activeDuration
        match.workoutHealthSummary = workoutSummary
        connectivity.send(.matchEnded(match))
        self.match = nil
    }

    func incrementUs() {
        score.ourPoints += 1
        sendScore()
    }

    func incrementThem() {
        score.theirPoints += 1
        sendScore()
    }

    private func sendScore() {
        guard let match else { return }
        connectivity.send(.scoreUpdated(matchID: match.id, score: score))
    }
}
