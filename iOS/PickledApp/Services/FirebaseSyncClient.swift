import Foundation
import PickledShared

struct FirebaseSyncClient {
    var baseURL: URL

    func push(match: Match, userID: UUID) async throws {
        var request = URLRequest(url: baseURL.appending(path: "users/\(userID.uuidString)/matches/\(match.id.uuidString)"))
        request.httpMethod = "PUT"
        request.httpBody = try JSONEncoder.pickled.encode(match)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        _ = try await URLSession.shared.data(for: request)
    }
}
