import SwiftUI

struct RootView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if store.state.hasOnboarded {
                MainTabView()
                    .transition(.opacity)
            } else {
                OnboardingView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut, value: store.state.hasOnboarded)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.refreshDailyIfNeeded() }
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Bugün", systemImage: "sun.max.fill") }
            SeasonsView()
                .tabItem { Label("Maceralar", systemImage: "flag.checkered") }
            CharacterView()
                .tabItem { Label("Karakter", systemImage: "person.crop.circle.fill") }
            JourneyMapView()
                .tabItem { Label("Harita", systemImage: "map.fill") }
        }
    }
}

#Preview {
    RootView()
        .environment(GameStore(inMemory: true))
        .environment(LocationManager())
}
