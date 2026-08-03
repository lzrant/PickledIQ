import Foundation

public protocol DUPRSyncing: Sendable {
    func currentRating(forExternalUserID externalUserID: String) async throws -> DUPRRating
    func submit(match: Match, externalUserID: String) async throws
}

public enum DUPRSyncError: Error, Sendable {
    case partnerAccessNotConfigured
}

public struct ManualDUPRService: DUPRSyncing {
    public init() {}

    public func currentRating(forExternalUserID externalUserID: String) async throws -> DUPRRating {
        throw DUPRSyncError.partnerAccessNotConfigured
    }

    public func submit(match: Match, externalUserID: String) async throws {
        throw DUPRSyncError.partnerAccessNotConfigured
    }
}
