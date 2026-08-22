import Foundation
import PickledShared

#if canImport(WatchConnectivity)
import WatchConnectivity

final class PhoneConnectivityController: NSObject, ObservableObject, WCSessionDelegate {
    @Published private(set) var latestMessage: SessionSyncMessage?

    override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    func session(_ session: WCSession, didReceiveMessageData messageData: Data) {
        receive(messageData)
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        guard let messageData = applicationContext["lastMessage"] as? Data else { return }
        receive(messageData)
    }

    private func receive(_ messageData: Data) {
        guard let message = try? JSONDecoder.pickled.decode(SessionSyncMessage.self, from: messageData) else { return }
        DispatchQueue.main.async {
            self.latestMessage = message
        }
    }
}
#endif
