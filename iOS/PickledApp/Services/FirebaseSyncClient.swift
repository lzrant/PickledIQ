import Foundation
import FirebaseAuth
import FirebaseCore
import FirebaseFunctions
import PickledShared

protocol MatchSyncing {
    func push(match: Match, userID: UUID) async throws
}

struct FirebaseSyncClient {
    enum SyncError: LocalizedError {
        case unconfigured
        case unauthenticated
        case invalidPayload

        var errorDescription: String? {
            switch self {
            case .unconfigured:
                "Configure Firebase before saving matches."
            case .unauthenticated:
                "Sign in before saving matches."
            case .invalidPayload:
                "Match payload could not be converted for Firebase Functions."
            }
        }
    }

    private let functionsProvider: () -> Functions
    private let authProvider: () -> Auth

    init(
        functionsProvider: @escaping () -> Functions = { Functions.functions() },
        authProvider: @escaping () -> Auth = { Auth.auth() }
    ) {
        self.functionsProvider = functionsProvider
        self.authProvider = authProvider
    }

    init(baseURL _: URL, functionsProvider: @escaping () -> Functions = { Functions.functions() }) {
        self.functionsProvider = functionsProvider
        self.authProvider = { Auth.auth() }
    }
}

extension FirebaseSyncClient: MatchSyncing {
    func push(match: Match, userID _: UUID) async throws {
        guard FirebaseApp.app() != nil else {
            print("FirebaseSyncClient: skipped match sync because Firebase is not configured.")
            throw SyncError.unconfigured
        }

        try await ensureDevelopmentAuth()

        let data = try JSONEncoder.pickled.encode(match)
        guard let matchPayload = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw SyncError.invalidPayload
        }

        _ = try await functionsProvider().httpsCallable("upsertMatch").call(["match": matchPayload])
    }

    private func ensureDevelopmentAuth() async throws {
        let auth = authProvider()
        guard auth.currentUser == nil else { return }

        do {
            _ = try await auth.signInAnonymously()
        } catch {
            print("FirebaseSyncClient: anonymous Firebase Auth sign-in failed; match will remain local. \(error.localizedDescription)")
            throw SyncError.unauthenticated
        }
    }
}
