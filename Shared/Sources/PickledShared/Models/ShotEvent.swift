import Foundation

public enum ShotType: String, Codable, CaseIterable, Identifiable, Sendable {
    case forehand
    case backhand
    case slam
    case dink
    case serve
    case unknown

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .forehand: "Forehand"
        case .backhand: "Backhand"
        case .slam: "Slam"
        case .dink: "Dink"
        case .serve: "Serve"
        case .unknown: "Unknown"
        }
    }
}

public struct ShotEvent: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var matchID: UUID?
    public var paddleBagItemID: UUID
    public var timestamp: Date
    public var type: ShotType
    public var confidence: Double
    public var powerScore: Double
    public var controlScore: Double
    public var consistencyScore: Double

    public init(
        id: UUID = UUID(),
        matchID: UUID? = nil,
        paddleBagItemID: UUID,
        timestamp: Date = .now,
        type: ShotType,
        confidence: Double,
        powerScore: Double = 0,
        controlScore: Double = 0,
        consistencyScore: Double = 0
    ) {
        self.id = id
        self.matchID = matchID
        self.paddleBagItemID = paddleBagItemID
        self.timestamp = timestamp
        self.type = type
        self.confidence = confidence
        self.powerScore = powerScore
        self.controlScore = controlScore
        self.consistencyScore = consistencyScore
    }
}

public struct ShotSummary: Codable, Hashable, Sendable {
    public var countsByType: [ShotType: Int]
    public var totalShots: Int

    public init(events: [ShotEvent]) {
        self.countsByType = Dictionary(grouping: events, by: \.type).mapValues(\.count)
        self.totalShots = events.count
    }
}
