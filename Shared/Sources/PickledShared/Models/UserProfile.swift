import Foundation

public enum ProfileVisibility: String, Codable, CaseIterable, Identifiable, Sendable {
    case `private`
    case friendsOnly
    case `public`

    public var id: String { rawValue }
}

public struct DUPRRating: Codable, Hashable, Sendable {
    public var singles: Double?
    public var doubles: Double?
    public var lastSyncedAt: Date?
    public var source: String

    public init(singles: Double? = nil, doubles: Double? = nil, lastSyncedAt: Date? = nil, source: String = "manual") {
        self.singles = singles
        self.doubles = doubles
        self.lastSyncedAt = lastSyncedAt
        self.source = source
    }
}

public struct UserProfile: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var username: String
    public var displayName: String
    public var avatarURL: URL?
    public var visibility: ProfileVisibility
    public var favoritePaddleBagItemID: UUID?
    public var bestPaddleBagItemID: UUID?
    public var duprRating: DUPRRating

    public init(
        id: UUID = UUID(),
        username: String,
        displayName: String,
        avatarURL: URL? = nil,
        visibility: ProfileVisibility = .friendsOnly,
        favoritePaddleBagItemID: UUID? = nil,
        bestPaddleBagItemID: UUID? = nil,
        duprRating: DUPRRating = DUPRRating()
    ) {
        self.id = id
        self.username = username
        self.displayName = displayName
        self.avatarURL = avatarURL
        self.visibility = visibility
        self.favoritePaddleBagItemID = favoritePaddleBagItemID
        self.bestPaddleBagItemID = bestPaddleBagItemID
        self.duprRating = duprRating
    }
}

public struct FeedItem: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var author: UserProfile
    public var match: Match
    public var reactions: [String: Int]
    public var commentCount: Int

    public init(id: UUID = UUID(), author: UserProfile, match: Match, reactions: [String: Int] = [:], commentCount: Int = 0) {
        self.id = id
        self.author = author
        self.match = match
        self.reactions = reactions
        self.commentCount = commentCount
    }
}

public struct LeaderboardEntry: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID { user.id }
    public var user: UserProfile
    public var wins: Int
    public var losses: Int
    public var matchesPlayed: Int
    public var totalShots: Int
    public var currentStreak: Int

    public init(user: UserProfile, wins: Int, losses: Int, matchesPlayed: Int, totalShots: Int, currentStreak: Int) {
        self.user = user
        self.wins = wins
        self.losses = losses
        self.matchesPlayed = matchesPlayed
        self.totalShots = totalShots
        self.currentStreak = currentStreak
    }

    public var winPercentage: Double {
        let decided = wins + losses
        guard decided > 0 else { return 0 }
        return Double(wins) / Double(decided)
    }
}
