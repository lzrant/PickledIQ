import SwiftUI
import PickledShared

struct MatchHistoryView: View {
    @EnvironmentObject private var appModel: AppViewModel
    @State private var selectedPaddleID: UUID?
    @State private var ourScore = 11
    @State private var theirScore = 7

    var body: some View {
        NavigationStack {
            List {
                Section("Manual Entry") {
                    Picker("Paddle", selection: $selectedPaddleID) {
                        ForEach(appModel.bag) { paddle in
                            Text(paddle.displayName).tag(Optional(paddle.id))
                        }
                    }
                    Stepper("Our score: \(ourScore)", value: $ourScore, in: 0...30)
                    Stepper("Their score: \(theirScore)", value: $theirScore, in: 0...30)
                    Button {
                        let paddleID = selectedPaddleID ?? appModel.bag.first?.id
                        guard let paddleID else { return }
                        appModel.recordManualMatch(
                            paddleID: paddleID,
                            outcome: ourScore >= theirScore ? .win : .loss,
                            ourScore: ourScore,
                            theirScore: theirScore
                        )
                    } label: {
                        Label("Save Match", systemImage: "checkmark.circle")
                    }
                }

                Section("History") {
                    ForEach(appModel.matches) { match in
                        let paddleName = appModel.bag.first { $0.id == match.paddleBagItemID }?.displayName ?? "Unknown Paddle"
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(match.outcome.rawValue.capitalized)
                                    .font(.headline)
                                Spacer()
                                Text("\(match.score.ourPoints)-\(match.score.theirPoints)")
                                    .monospacedDigit()
                            }
                            Text(paddleName)
                                .font(.subheadline)
                            Text(match.date, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Matches")
            .onAppear {
                selectedPaddleID = selectedPaddleID ?? appModel.bag.first?.id
            }
        }
    }
}
