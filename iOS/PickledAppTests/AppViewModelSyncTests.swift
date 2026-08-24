import XCTest
import PickledShared
@testable import PickledApp

@MainActor
final class AppViewModelSyncTests: XCTestCase {
    func testManualMatchTriggersSync() async throws {
        let syncClient = SpyMatchSyncClient()
        let viewModel = AppViewModel(libraryProvider: EmptyPaddleLibraryProvider(), syncClient: syncClient)
        let paddleID = try XCTUnwrap(viewModel.bag.first?.id)

        viewModel.recordManualMatch(paddleID: paddleID, outcome: .win, ourScore: 11, theirScore: 5)

        let pushes = await syncClient.waitForPushes(count: 1)
        XCTAssertEqual(pushes.map(\.match.id), [viewModel.matches[0].id])
        XCTAssertEqual(pushes.first?.match.paddleBagItemID, paddleID)
    }

    func testCompletedWatchMatchTriggersSync() async throws {
        let syncClient = SpyMatchSyncClient()
        let viewModel = AppViewModel(libraryProvider: EmptyPaddleLibraryProvider(), syncClient: syncClient)
        let paddleID = try XCTUnwrap(viewModel.bag.first?.id)
        let match = Match(
            format: .doubles,
            opponents: [Opponent(name: "Watch opponent")],
            score: MatchScore(ourPoints: 11, theirPoints: 8),
            outcome: .win,
            paddleBagItemID: paddleID,
            duration: 42 * 60
        )

        viewModel.apply(.matchEnded(match))

        let pushes = await syncClient.waitForPushes(count: 1)
        XCTAssertEqual(pushes.map(\.match.id), [match.id])
        XCTAssertEqual(viewModel.matches.first?.id, match.id)
    }

    func testInProgressWatchUpdatesStayLocal() async throws {
        let syncClient = SpyMatchSyncClient()
        let viewModel = AppViewModel(libraryProvider: EmptyPaddleLibraryProvider(), syncClient: syncClient)
        let paddleID = try XCTUnwrap(viewModel.bag.first?.id)
        let match = Match(
            format: .doubles,
            opponents: [Opponent(name: "Watch opponent")],
            score: MatchScore(ourPoints: 1, theirPoints: 0),
            outcome: .incomplete,
            paddleBagItemID: paddleID
        )

        viewModel.apply(.matchStarted(match))
        viewModel.apply(.scoreUpdated(matchID: match.id, score: MatchScore(ourPoints: 2, theirPoints: 0)))

        try await Task.sleep(nanoseconds: 50_000_000)
        let pushes = await syncClient.pushes
        XCTAssertTrue(pushes.isEmpty)
        XCTAssertEqual(viewModel.matches.first(where: { $0.id == match.id })?.score.ourPoints, 2)
    }
}

private struct EmptyPaddleLibraryProvider: PaddleLibraryProviding {
    func loadPaddles() async throws -> [PaddleModel] {
        []
    }
}

private actor SpyMatchSyncClient: MatchSyncing {
    struct Push: Sendable {
        let match: Match
        let userID: UUID
    }

    private(set) var pushes: [Push] = []

    func push(match: Match, userID: UUID) async throws {
        pushes.append(Push(match: match, userID: userID))
    }

    func waitForPushes(count: Int) async -> [Push] {
        for _ in 0..<20 {
            if pushes.count >= count {
                return pushes
            }

            try? await Task.sleep(nanoseconds: 25_000_000)
        }

        return pushes
    }
}
