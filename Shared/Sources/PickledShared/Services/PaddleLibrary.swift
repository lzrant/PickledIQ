import Foundation

public protocol PaddleLibraryProviding: Sendable {
    func loadPaddles() async throws -> [PaddleModel]
}

public struct BundledPaddleLibraryProvider: PaddleLibraryProviding {
    public init() {}

    public func loadPaddles() async throws -> [PaddleModel] {
        guard let url = Bundle.module.url(forResource: "paddles", withExtension: "json") else {
            return [PaddleModel.customTemplate]
        }

        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        let paddles = try decoder.decode([PaddleModel].self, from: data)
        return paddles.contains(where: \.isCustomTemplate) ? paddles : paddles + [.customTemplate]
    }
}

public extension PaddleModel {
    static let customTemplate = PaddleModel(
        id: "custom-paddle",
        brand: "Custom",
        model: "Custom Paddle",
        averageWeightOunces: 8.0,
        coreMaterial: "User specified",
        surfaceMaterial: "User specified",
        shape: .hybrid,
        priceTier: .midrange,
        isCustomTemplate: true
    )
}
