import Foundation
import PickledShared

#if canImport(CoreMotion)
import CoreMotion
#endif

final class MotionCapturePipeline {
    private let classifier: ShotClassifying
    private var samples: [MotionSample] = []
    private var lastShotAt = Date.distantPast

    #if canImport(CoreMotion)
    private let motionManager = CMMotionManager()
    #endif

    init(classifier: ShotClassifying) {
        self.classifier = classifier
    }

    func start(paddleID: UUID, onShot: @escaping @Sendable (ShotEvent) -> Void) {
        #if canImport(CoreMotion)
        guard motionManager.isDeviceMotionAvailable else { return }
        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            let sample = MotionSample(
                accelerationX: motion.userAcceleration.x,
                accelerationY: motion.userAcceleration.y,
                accelerationZ: motion.userAcceleration.z,
                rotationX: motion.rotationRate.x,
                rotationY: motion.rotationRate.y,
                rotationZ: motion.rotationRate.z
            )
            self.append(sample: sample, paddleID: paddleID, onShot: onShot)
        }
        #endif
    }

    func stop() {
        #if canImport(CoreMotion)
        motionManager.stopDeviceMotionUpdates()
        #endif
        samples.removeAll()
    }

    private func append(sample: MotionSample, paddleID: UUID, onShot: @escaping @Sendable (ShotEvent) -> Void) {
        samples.append(sample)
        if samples.count > 60 {
            samples.removeFirst(samples.count - 60)
        }

        guard Date().timeIntervalSince(lastShotAt) > 0.7 else { return }

        Task {
            guard let result = await classifier.classify(window: samples) else { return }
            lastShotAt = .now
            onShot(ShotEvent(
                paddleBagItemID: paddleID,
                type: result.type,
                confidence: result.confidence,
                powerScore: result.powerScore,
                controlScore: result.controlScore,
                consistencyScore: result.consistencyScore
            ))
        }
    }
}
