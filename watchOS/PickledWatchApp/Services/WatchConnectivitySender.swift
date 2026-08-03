import Foundation
import PickledShared

#if canImport(WatchConnectivity)
import WatchConnectivity

final class WatchConnectivitySender: NSObject, WCSessionDelegate {
    override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func send(_ message: SessionSyncMessage) {
        guard let data = message.envelope else { return }

        if WCSession.default.isReachable {
            WCSession.default.sendMessageData(data, replyHandler: nil)
        } else {
            try? WCSession.default.updateApplicationContext(["lastMessage": data])
        }
    }

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
}
#else
final class WatchConnectivitySender {
    func send(_ message: SessionSyncMessage) {}
}
#endif
