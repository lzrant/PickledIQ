import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Stats", systemImage: "chart.line.uptrend.xyaxis") }

            PaddleBagView()
                .tabItem { Label("Paddles", systemImage: "tennis.racket") }

            MatchHistoryView()
                .tabItem { Label("Matches", systemImage: "list.bullet.rectangle") }

            SocialView()
                .tabItem { Label("Friends", systemImage: "person.2") }

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
    }
}
