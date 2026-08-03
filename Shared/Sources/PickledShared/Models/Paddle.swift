import Foundation

public enum PaddleShape: String, Codable, CaseIterable, Identifiable, Sendable {
    case standard
    case elongated
    case wideBody
    case hybrid

    public var id: String { rawValue }
}

public enum PriceTier: String, Codable, CaseIterable, Identifiable, Sendable {
    case budget
    case midrange
    case premium
    case pro

    public var id: String { rawValue }
}

public struct PaddleModel: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public var brand: String
    public var model: String
    public var averageWeightOunces: Double
    public var coreMaterial: String
    public var surfaceMaterial: String
    public var shape: PaddleShape
    public var priceTier: PriceTier
    public var isCustomTemplate: Bool

    public init(
        id: String,
        brand: String,
        model: String,
        averageWeightOunces: Double,
        coreMaterial: String,
        surfaceMaterial: String,
        shape: PaddleShape,
        priceTier: PriceTier,
        isCustomTemplate: Bool = false
    ) {
        self.id = id
        self.brand = brand
        self.model = model
        self.averageWeightOunces = averageWeightOunces
        self.coreMaterial = coreMaterial
        self.surfaceMaterial = surfaceMaterial
        self.shape = shape
        self.priceTier = priceTier
        self.isCustomTemplate = isCustomTemplate
    }
}

public struct PaddleBagItem: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var paddleModelID: String
    public var displayName: String
    public var photoURL: URL?
    public var purchaseDate: Date?
    public var notes: String
    public var isArchived: Bool

    public init(
        id: UUID = UUID(),
        paddleModelID: String,
        displayName: String,
        photoURL: URL? = nil,
        purchaseDate: Date? = nil,
        notes: String = "",
        isArchived: Bool = false
    ) {
        self.id = id
        self.paddleModelID = paddleModelID
        self.displayName = displayName
        self.photoURL = photoURL
        self.purchaseDate = purchaseDate
        self.notes = notes
        self.isArchived = isArchived
    }
}
