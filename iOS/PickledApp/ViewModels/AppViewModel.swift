import Foundation
import PickledShared

@MainActor
final class AppViewModel: ObservableObject {
    @Published var paddleLibrary: [PaddleModel] = []
    @Published var bag: [PaddleBagItem] = []
    @Published var matches: [Match] = []
    @Published var feed: [FeedItem] = []
    @Published var leaderboard: [LeaderboardEntry] = []
    @Published var profile: UserProfile

    private let libraryProvider: PaddleLibraryProviding
    private let syncClient: any MatchSyncing
    private let connectivity = PhoneConnectivityController()
    private let analytics = PaddleAnalyticsEngine()
    private var connectivityTask: Task<Void, Never>?

    init(
        libraryProvider: PaddleLibraryProviding = BundledPaddleLibraryProvider(),
        syncClient: any MatchSyncing = FirebaseSyncClient()
    ) {
        self.libraryProvider = libraryProvider
        self.syncClient = syncClient
        self.profile = UserProfile(username: "antonio", displayName: "Antonio")
        seedDemoState()
        observeWatchMessages()

        Task {
            await loadPaddleLibrary()
        }
    }

    deinit {
        connectivityTask?.cancel()
    }

    var bestPaddle: PaddleBagItem? {
        guard let id = analytics.bestPaddleID(matches: matches) else { return nil }
        return bag.first { $0.id == id }
    }

    var paddlePerformance: [PaddlePerformance] {
        analytics.performance(matches: matches)
    }

    var totalTrackedShots: Int {
        matches.reduce(0) { $0 + $1.shotEvents.count }
    }

    var totalWorkoutDuration: TimeInterval {
        matches.reduce(0) { total, match in
            total + (match.workoutHealthSummary?.activeDuration ?? match.duration)
        }
    }

    var totalEstimatedActiveEnergy: Double {
        matches.reduce(0) { $0 + ($1.workoutHealthSummary?.estimatedActiveEnergyKilocalories ?? 0) }
    }

    var averageSwingPower: Double {
        let events = matches.flatMap(\.shotEvents)
        guard !events.isEmpty else { return 0 }
        return events.map(\.powerScore).reduce(0, +) / Double(events.count)
    }

    var averageSwingConsistency: Double {
        let events = matches.flatMap(\.shotEvents)
        guard !events.isEmpty else { return 0 }
        return events.map(\.consistencyScore).reduce(0, +) / Double(events.count)
    }

    func addToBag(_ model: PaddleModel) {
        let name = model.isCustomTemplate ? "My Custom Paddle" : "\(model.brand) \(model.model)"
        bag.append(PaddleBagItem(paddleModelID: model.id, displayName: name))
    }

    func recordManualMatch(paddleID: UUID, outcome: MatchOutcome, ourScore: Int, theirScore: Int) {
        let match = Match(
            format: .doubles,
            opponents: [Opponent(name: "Manual entry")],
            score: MatchScore(ourPoints: ourScore, theirPoints: theirScore),
            outcome: outcome,
            paddleBagItemID: paddleID,
            location: "Local court",
            duration: 45 * 60
        )
        matches.insert(match, at: 0)
        sync(match)
    }

    private func observeWatchMessages() {
        connectivityTask = Task { [weak self, connectivity] in
            for await message in connectivity.$latestMessage.values.compactMap({ $0 }) {
                await self?.apply(message)
            }
        }
    }

    func apply(_ message: SessionSyncMessage) {
        switch message {
        case .matchStarted(let match):
            upsert(match)
        case .scoreUpdated(let matchID, let score):
            updateMatch(matchID) { $0.score = score }
        case .shotDetected(let event):
            updateMatch(event.matchID) { match in
                guard !match.shotEvents.contains(where: { $0.id == event.id }) else { return }
                match.shotEvents.append(event)
            }
        case .matchEnded(let match):
            upsert(match)
            sync(match)
        }
    }

    private func upsert(_ match: Match) {
        if let index = matches.firstIndex(where: { $0.id == match.id }) {
            matches[index] = match
        } else {
            matches.insert(match, at: 0)
        }
    }

    private func updateMatch(_ matchID: UUID?, change: (inout Match) -> Void) {
        guard let matchID, let index = matches.firstIndex(where: { $0.id == matchID }) else { return }
        change(&matches[index])
    }

    private func sync(_ match: Match) {
        let userID = profile.id
        Task { [syncClient] in
            do {
                try await syncClient.push(match: match, userID: userID)
            } catch {
                print("AppViewModel: match \(match.id) remains local; Firebase sync failed. \(error.localizedDescription)")
            }
        }
    }

    private func loadPaddleLibrary() async {
        do {
            paddleLibrary = try await libraryProvider.loadPaddles()
        } catch {
            paddleLibrary = [.customTemplate]
        }
    }

    private func seedDemoState() {
        let first = PaddleBagItem(paddleModelID: "six-zero-double-black-diamond-control", displayName: "Six Zero DBD Control")
        let second = PaddleBagItem(paddleModelID: "selkirk-luxx-control-air-invikta", displayName: "Selkirk LUXX")
        bag = [first, second]

        matches = [
            Match(
                date: .now.addingTimeInterval(-86_400),
                format: .doubles,
                opponents: [Opponent(name: "Maya"), Opponent(name: "Jules")],
                score: MatchScore(ourPoints: 11, theirPoints: 7),
                outcome: .win,
                paddleBagItemID: first.id,
                location: "Riverside Courts",
                duration: 38 * 60,
                shotEvents: demoShots(paddleID: first.id, count: 42),
                workoutHealthSummary: WorkoutHealthSummary(
                    activeDuration: 38 * 60,
                    estimatedActiveEnergyKilocalories: 278,
                    averageHeartRate: 132,
                    peakHeartRate: 161
                )
            ),
            Match(
                date: .now.addingTimeInterval(-172_800),
                format: .singles,
                opponents: [Opponent(name: "Nico")],
                score: MatchScore(ourPoints: 8, theirPoints: 11),
                outcome: .loss,
                paddleBagItemID: second.id,
                location: "Downtown Rec",
                duration: 31 * 60,
                shotEvents: demoShots(paddleID: second.id, count: 29),
                workoutHealthSummary: WorkoutHealthSummary(
                    activeDuration: 31 * 60,
                    estimatedActiveEnergyKilocalories: 227,
                    averageHeartRate: 126,
                    peakHeartRate: 153
                )
            )
        ]

        let friend = UserProfile(username: "maya", displayName: "Maya Chen")
        feed = [FeedItem(author: friend, match: matches[0], reactions: ["flame": 3], commentCount: 2)]
        leaderboard = [
            LeaderboardEntry(user: profile, wins: 6, losses: 3, matchesPlayed: 9, totalShots: 390, currentStreak: 2),
            LeaderboardEntry(user: friend, wins: 8, losses: 4, matchesPlayed: 12, totalShots: 512, currentStreak: 1)
        ]
    }

    private func demoShots(paddleID: UUID, count: Int) -> [ShotEvent] {
        (0..<count).map { index in
            let type = ShotType.allCases[index % 5]
            return ShotEvent(
                paddleBagItemID: paddleID,
                timestamp: .now.addingTimeInterval(Double(-index * 20)),
                type: type,
                confidence: 0.78,
                powerScore: type == .slam ? 0.91 : 0.58,
                controlScore: type == .dink ? 0.88 : 0.64,
                consistencyScore: 0.72
            )
        }
    }
}
