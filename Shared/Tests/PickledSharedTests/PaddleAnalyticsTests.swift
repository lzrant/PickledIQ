import XCTest
@testable import PickledShared

final class PaddleAnalyticsTests: XCTestCase {
    func testBestPaddleUsesCompositePerformance() {
        let strongPaddle = UUID()
        let weakPaddle = UUID()

        let matches = [
            Match(format: .doubles, opponents: [Opponent(name: "A")], score: MatchScore(ourPoints: 11, theirPoints: 5), outcome: .win, paddleBagItemID: strongPaddle, shotEvents: [
                ShotEvent(paddleBagItemID: strongPaddle, type: .serve, confidence: 0.9, consistencyScore: 0.9),
                ShotEvent(paddleBagItemID: strongPaddle, type: .slam, confidence: 0.9, consistencyScore: 0.8)
            ]),
            Match(format: .doubles, opponents: [Opponent(name: "B")], score: MatchScore(ourPoints: 11, theirPoints: 8), outcome: .win, paddleBagItemID: strongPaddle),
            Match(format: .doubles, opponents: [Opponent(name: "C")], score: MatchScore(ourPoints: 6, theirPoints: 11), outcome: .loss, paddleBagItemID: weakPaddle)
        ]

        XCTAssertEqual(PaddleAnalyticsEngine().bestPaddleID(matches: matches), strongPaddle)
    }

    func testBundledPaddleLibraryLoadsCustomFallback() async throws {
        let paddles = try await BundledPaddleLibraryProvider().loadPaddles()
        XCTAssertTrue(paddles.contains(where: \.isCustomTemplate))
    }
}
