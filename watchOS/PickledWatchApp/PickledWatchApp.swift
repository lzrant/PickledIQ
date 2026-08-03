import SwiftUI

@main
struct PickledWatchApp: App {
    @StateObject private var session = LiveMatchViewModel()

    var body: some Scene {
        WindowGroup {
            LiveMatchView()
                .environmentObject(session)
        }
    }
}
