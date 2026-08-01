import SwiftUI

struct ContentView: View {
    @ObservedObject private var store = AppDataStore.shared

    var body: some View {
        Group {
            if store.hasSeenOnboarding {
                MainTabView(store: store)
            } else {
                OnboardingView(store: store)
            }
        }
        .preferredColorScheme(store.appearanceMode.colorScheme)
        .tint(store.accentStyle.primary)
        .id(store.accentStyle)
    }
}
