import Foundation

public struct PaddlePerformance: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID { paddleBagItemID }
    public let paddleBagItemID: UUID
    public var matchesPlayed: Int
    public var wins: Int
    public var losses: Int
    public var shotSummary: ShotSummary
    public var consistencyAverage: Double

    public var winRate: Double {
        let decided = wins + losses
        guard decided > 0 else { return 0 }
        return Double(wins) / Double(decided)
    }

    public var compositeScore: Double {
        let volumeWeight = min(Double(matchesPlayed) / 10.0, 1.0)
        return (winRate * 0.55 + consistencyAverage * 0.30 + shotAccuracyProxy * 0.15) * volumeWeight
    }

    public var shotAccuracyProxy: Double {
        guard shotSummary.totalShots > 0 else { return 0 }
        let decisiveShots = (shotSummary.countsByType[.serve] ?? 0) + (shotSummary.countsByType[.slam] ?? 0)
        return min(Double(decisiveShots) / Double(shotSummary.totalShots), 1.0)
    }
}

public struct PaddleAnalyticsEngine: Sendable {
    public init() {}

    public func performance(matches: [Match]) -> [PaddlePerformance] {
        Dictionary(grouping: matches, by: \.paddleBagItemID)
            .map { paddleID, paddleMatches in
                let shots = paddleMatches.flatMap(\.shotEvents)
                let wins = paddleMatches.filter { $0.outcome == .win }.count
                let losses = paddleMatches.filter { $0.outcome == .loss }.count
                let consistency = shots.isEmpty ? 0 : shots.map(\.consistencyScore).reduce(0, +) / Double(shots.count)

                return PaddlePerformance(
                    paddleBagItemID: paddleID,
                    matchesPlayed: paddleMatches.count,
                    wins: wins,
                    losses: losses,
                    shotSummary: ShotSummary(events: shots),
                    consistencyAverage: consistency
                )
            }
            .sorted { $0.compositeScore > $1.compositeScore }
    }

    public func bestPaddleID(matches: [Match]) -> UUID? {
        performance(matches: matches).first?.paddleBagItemID
    }
}
