import SwiftUI

struct SocialView: View {
    @EnvironmentObject private var appModel: AppViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Leaderboard") {
                    ForEach(appModel.leaderboard) { entry in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(entry.user.displayName).font(.headline)
                                Text("\(entry.matchesPlayed) matches · \(entry.totalShots) shots")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(entry.winPercentage, format: .percent.precision(.fractionLength(0)))
                                .font(.title3.weight(.semibold))
                        }
                    }
                }

                Section("Feed") {
                    ForEach(appModel.feed) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(item.author.displayName)
                                .font(.headline)
                            Text("\(item.match.outcome.rawValue.capitalized) \(item.match.score.ourPoints)-\(item.match.score.theirPoints)")
                            HStack {
                                Label("\(item.reactions.values.reduce(0, +))", systemImage: "hand.thumbsup")
                                Label("\(item.commentCount)", systemImage: "text.bubble")
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Friends")
            .toolbar {
                Button {} label: {
                    Image(systemName: "qrcode.viewfinder")
                }
            }
        }
    }
}
