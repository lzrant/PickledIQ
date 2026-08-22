import FirebaseCore
import SwiftUI
import PickledShared

@main
struct PickledApp: App {
    @StateObject private var appModel = AppViewModel()

    init() {
        if
            FirebaseApp.app() == nil,
            let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
            let options = FirebaseOptions(contentsOfFile: path)
        {
            FirebaseApp.configure(options: options)
        } else if FirebaseApp.app() == nil {
            print("PickledApp: add GoogleService-Info.plist to enable Firebase sync.")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(appModel)
        }
    }
}
