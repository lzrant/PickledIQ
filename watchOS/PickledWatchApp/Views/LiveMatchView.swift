import SwiftUI
import PickledShared

struct LiveMatchView: View {
    @EnvironmentObject private var model: LiveMatchViewModel

    var body: some View {
        VStack(spacing: 10) {
            Text(model.paddleName)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            HStack(spacing: 12) {
                ScoreButton(title: "Us", score: model.score.ourPoints) {
                    model.incrementUs()
                }
                ScoreButton(title: "Them", score: model.score.theirPoints) {
                    model.incrementThem()
                }
            }

            HStack {
                Label("\(model.shotCount)", systemImage: "bolt.fill")
                Spacer()
                Text(model.latestShot.displayName)
            }
            .font(.caption)

            Button(model.isRunning ? "End Match" : "Start Match") {
                model.isRunning ? model.endMatch() : model.startMatch()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

private struct ScoreButton: View {
    let title: String
    let score: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack {
                Text(title)
                    .font(.caption2)
                Text("\(score)")
                    .font(.title2.bold())
                    .monospacedDigit()
            }
            .frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.bordered)
    }
}
