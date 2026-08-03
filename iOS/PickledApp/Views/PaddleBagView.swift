import SwiftUI
import PickledShared

struct PaddleBagView: View {
    @EnvironmentObject private var appModel: AppViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Your Bag") {
                    ForEach(appModel.bag) { paddle in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(paddle.displayName)
                                .font(.headline)
                            Text(paddle.notes.isEmpty ? "No notes yet" : paddle.notes)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Library") {
                    ForEach(appModel.paddleLibrary) { paddle in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(paddle.brand) \(paddle.model)")
                                    .font(.headline)
                                Text("\(paddle.surfaceMaterial) · \(paddle.averageWeightOunces, specifier: "%.1f") oz")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                appModel.addToBag(paddle)
                            } label: {
                                Image(systemName: "plus.circle.fill")
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }
            }
            .navigationTitle("Paddle Bag")
        }
    }
}
