import Foundation
import FirebaseAuth
import FirebaseCore
import FirebaseFunctions
import PickledShared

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

    private let functions: Functions

    init(functions: Functions = Functions.functions()) {
        self.functions = functions
    }

    init(baseURL _: URL, functions: Functions = Functions.functions()) {
        self.functions = functions
    }

    func push(match: Match, userID _: UUID) async throws {
        guard FirebaseApp.app() != nil else {
            print("FirebaseSyncClient: skipped match sync because Firebase is not configured.")
            throw SyncError.unconfigured
        }

        guard Auth.auth().currentUser != nil else {
            print("FirebaseSyncClient: skipped match sync because no Firebase Auth user is signed in.")
            throw SyncError.unauthenticated
        }

        let data = try JSONEncoder.pickled.encode(match)
        guard let matchPayload = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw SyncError.invalidPayload
        }

        _ = try await functions.httpsCallable("upsertMatch").call(["match": matchPayload])
    }
}
