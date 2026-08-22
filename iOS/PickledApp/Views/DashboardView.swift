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

                Section("Workout Health") {
                    WorkoutHealthPanel(
                        duration: appModel.totalWorkoutDuration,
                        activeEnergy: appModel.totalEstimatedActiveEnergy,
                        shotCount: appModel.totalTrackedShots,
                        averagePower: appModel.averageSwingPower,
                        averageConsistency: appModel.averageSwingConsistency
                    )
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
            .scrollIndicators(.visible)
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

private struct WorkoutHealthPanel: View {
    let duration: TimeInterval
    let activeEnergy: Double
    let shotCount: Int
    let averagePower: Double
    let averageConsistency: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                MetricTile(title: "Active", value: formattedDuration, systemImage: "timer")
                MetricTile(title: "Energy", value: "\(Int(activeEnergy.rounded())) kcal", systemImage: "flame")
            }

            HStack(spacing: 12) {
                MetricTile(title: "Swings", value: "\(shotCount)", systemImage: "figure.pickleball")
                MetricTile(title: "Power", value: averagePower.formatted(.percent.precision(.fractionLength(0))), systemImage: "bolt.fill")
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label("Motion Consistency", systemImage: "waveform.path.ecg")
                    Spacer()
                    Text(averageConsistency, format: .percent.precision(.fractionLength(0)))
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                ProgressView(value: averageConsistency)
            }
        }
        .padding(.vertical, 6)
    }

    private var formattedDuration: String {
        let minutes = Int(duration.rounded() / 60)
        guard minutes >= 60 else { return "\(minutes)m" }
        return "\(minutes / 60)h \(minutes % 60)m"
    }
}

private struct MetricTile: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
