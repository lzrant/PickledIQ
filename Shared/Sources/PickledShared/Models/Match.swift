import Foundation

public enum MatchFormat: String, Codable, CaseIterable, Identifiable, Sendable {
    case singles
    case doubles

    public var id: String { rawValue }
}

public enum MatchOutcome: String, Codable, CaseIterable, Identifiable, Sendable {
    case win
    case loss
    case draw
    case incomplete

    public var id: String { rawValue }
}

public struct Opponent: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var isLeftHanded: Bool?

    public init(id: UUID = UUID(), name: String, isLeftHanded: Bool? = nil) {
        self.id = id
        self.name = name
        self.isLeftHanded = isLeftHanded
    }
}

public struct MatchScore: Codable, Hashable, Sendable {
    public var ourPoints: Int
    public var theirPoints: Int
    public var games: [GameScore]

    public init(ourPoints: Int = 0, theirPoints: Int = 0, games: [GameScore] = []) {
        self.ourPoints = ourPoints
        self.theirPoints = theirPoints
        self.games = games
    }
}

public struct GameScore: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var ourPoints: Int
    public var theirPoints: Int

    public init(id: UUID = UUID(), ourPoints: Int, theirPoints: Int) {
        self.id = id
        self.ourPoints = ourPoints
        self.theirPoints = theirPoints
    }
}

public struct WorkoutHealthSummary: Codable, Hashable, Sendable {
    public var activeDuration: TimeInterval
    public var estimatedActiveEnergyKilocalories: Double
    public var averageHeartRate: Double?
    public var peakHeartRate: Double?

    public init(
        activeDuration: TimeInterval = 0,
        estimatedActiveEnergyKilocalories: Double = 0,
        averageHeartRate: Double? = nil,
        peakHeartRate: Double? = nil
    ) {
        self.activeDuration = activeDuration
        self.estimatedActiveEnergyKilocalories = estimatedActiveEnergyKilocalories
        self.averageHeartRate = averageHeartRate
        self.peakHeartRate = peakHeartRate
    }
}

public struct Match: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var date: Date
    public var format: MatchFormat
    public var opponents: [Opponent]
    public var score: MatchScore
    public var outcome: MatchOutcome
    public var paddleBagItemID: UUID
    public var location: String?
    public var duration: TimeInterval
    public var shotEvents: [ShotEvent]
    public var workoutHealthSummary: WorkoutHealthSummary?
    public var duprEligible: Bool

    public init(
        id: UUID = UUID(),
        date: Date = .now,
        format: MatchFormat,
        opponents: [Opponent],
        score: MatchScore,
        outcome: MatchOutcome,
        paddleBagItemID: UUID,
        location: String? = nil,
        duration: TimeInterval = 0,
        shotEvents: [ShotEvent] = [],
        workoutHealthSummary: WorkoutHealthSummary? = nil,
        duprEligible: Bool = false
    ) {
        self.id = id
        self.date = date
        self.format = format
        self.opponents = opponents
        self.score = score
        self.outcome = outcome
        self.paddleBagItemID = paddleBagItemID
        self.location = location
        self.duration = duration
        self.shotEvents = shotEvents
        self.workoutHealthSummary = workoutHealthSummary
        self.duprEligible = duprEligible
    }
}
