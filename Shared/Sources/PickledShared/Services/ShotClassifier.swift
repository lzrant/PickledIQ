import Foundation

public struct MotionSample: Codable, Hashable, Sendable {
    public var timestamp: Date
    public var accelerationX: Double
    public var accelerationY: Double
    public var accelerationZ: Double
    public var rotationX: Double
    public var rotationY: Double
    public var rotationZ: Double

    public init(
        timestamp: Date = .now,
        accelerationX: Double,
        accelerationY: Double,
        accelerationZ: Double,
        rotationX: Double,
        rotationY: Double,
        rotationZ: Double
    ) {
        self.timestamp = timestamp
        self.accelerationX = accelerationX
        self.accelerationY = accelerationY
        self.accelerationZ = accelerationZ
        self.rotationX = rotationX
        self.rotationY = rotationY
        self.rotationZ = rotationZ
    }
}

public struct ShotClassification: Codable, Hashable, Sendable {
    public var type: ShotType
    public var confidence: Double
    public var powerScore: Double
    public var controlScore: Double
    public var consistencyScore: Double

    public init(type: ShotType, confidence: Double, powerScore: Double, controlScore: Double, consistencyScore: Double) {
        self.type = type
        self.confidence = confidence
        self.powerScore = powerScore
        self.controlScore = controlScore
        self.consistencyScore = consistencyScore
    }
}

public protocol ShotClassifying: Sendable {
    func classify(window: [MotionSample]) async -> ShotClassification?
}

public struct PlaceholderShotClassifier: ShotClassifying {
    public init() {}

    public func classify(window: [MotionSample]) async -> ShotClassification? {
        guard window.count >= 12 else { return nil }

        let peakAcceleration = window
            .map { sqrt(pow($0.accelerationX, 2) + pow($0.accelerationY, 2) + pow($0.accelerationZ, 2)) }
            .max() ?? 0
        let peakRotation = window
            .map { sqrt(pow($0.rotationX, 2) + pow($0.rotationY, 2) + pow($0.rotationZ, 2)) }
            .max() ?? 0

        guard peakAcceleration > 1.6 || peakRotation > 4.0 else { return nil }

        let inferredType: ShotType
        if peakAcceleration > 5.2 {
            inferredType = .slam
        } else if peakRotation > 6.5 {
            inferredType = .serve
        } else if peakAcceleration < 2.2 {
            inferredType = .dink
        } else if (window.last?.rotationY ?? 0) >= 0 {
            inferredType = .forehand
        } else {
            inferredType = .backhand
        }

        return ShotClassification(
            type: inferredType,
            confidence: min(max((peakAcceleration + peakRotation) / 12.0, 0.45), 0.92),
            powerScore: min(peakAcceleration / 6.0, 1.0),
            controlScore: inferredType == .dink ? 0.82 : 0.62,
            consistencyScore: max(0.25, 1.0 - standardDeviation(window.map(\.accelerationX)))
        )
    }

    private func standardDeviation(_ values: [Double]) -> Double {
        guard values.count > 1 else { return 0 }
        let mean = values.reduce(0, +) / Double(values.count)
        let variance = values.map { pow($0 - mean, 2) }.reduce(0, +) / Double(values.count - 1)
        return sqrt(variance)
    }
}
