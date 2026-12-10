import SwiftUI

@main
struct RealQuestApp: App {
    @State private var store = GameStore()
    @State private var location = LocationManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(location)
                .tint(Theme.teal)
        }
    }
}
