import SwiftUI
import PickledShared

struct DashboardView: View {
    @EnvironmentObject private var appModel: AppViewModel

    var body: some View {
        NavigationStack {
            List {
                Section {
                    BestPaddlePanel(bestPaddle: appModel.bestPaddle)
                }

                Section("Paddle Comparison") {
                    ForEach(appModel.paddlePerformance) { performance in
                        let name = appModel.bag.first { $0.id == performance.paddleBagItemID }?.displayName ?? "Unknown Paddle"
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(name).font(.headline)
                                Spacer()
                                Text(performance.winRate, format: .percent.precision(.fractionLength(0)))
                                    .font(.title3.weight(.semibold))
                            }
                            ProgressView(value: performance.compositeScore)
                            Text("\(performance.wins)-\(performance.losses) record · \(performance.shotSummary.totalShots) tracked shots")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("PaddleIQ")
        }
    }
}

private struct BestPaddlePanel: View {
    let bestPaddle: PaddleBagItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Best Paddle", systemImage: "sparkles")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(bestPaddle?.displayName ?? "Play a few matches to unlock")
                .font(.title2.weight(.bold))
            Text("Based on win rate, shot mix, and motion consistency.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }
}
