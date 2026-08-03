import SwiftUI
import PickledShared

struct ProfileView: View {
    @EnvironmentObject private var appModel: AppViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    TextField("Display name", text: $appModel.profile.displayName)
                    TextField("Username", text: $appModel.profile.username)
                    Picker("Visibility", selection: $appModel.profile.visibility) {
                        ForEach(ProfileVisibility.allCases) { visibility in
                            Text(visibility.rawValue.capitalized).tag(visibility)
                        }
                    }
                }

                Section("DUPR") {
                    TextField(
                        "Singles rating",
                        value: $appModel.profile.duprRating.singles,
                        format: .number.precision(.fractionLength(3))
                    )
                    TextField(
                        "Doubles rating",
                        value: $appModel.profile.duprRating.doubles,
                        format: .number.precision(.fractionLength(3))
                    )
                    Link("Open DUPR", destination: URL(string: "https://www.dupr.com")!)
                }
            }
            .navigationTitle("Profile")
        }
    }
}
