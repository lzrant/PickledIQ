import Foundation

public enum SessionSyncMessage: Codable, Hashable, Sendable {
    case matchStarted(Match)
    case scoreUpdated(matchID: UUID, score: MatchScore)
    case shotDetected(ShotEvent)
    case matchEnded(Match)

    public var envelope: Data? {
        try? JSONEncoder.pickled.encode(self)
    }
}

public extension JSONEncoder {
    static var pickled: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
}

public extension JSONDecoder {
    static var pickled: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
