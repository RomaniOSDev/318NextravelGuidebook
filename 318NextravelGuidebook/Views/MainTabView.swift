import SwiftUI

struct MainTabView: View {
    @ObservedObject var store: AppDataStore

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch store.selectedTab {
                case .destinations:
                    DestinationsView(store: store)
                case .packGo:
                    PackGoView(store: store)
                case .awards:
                    AwardsView(store: store)
                case .settings:
                    SettingsView(store: store)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            SideRailTabBar(selection: $store.selectedTab)

            if let achievement = store.pendingAchievementBanner {
                AchievementBannerView(achievement: achievement) {
                    store.dismissAchievementBanner()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(10)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .switchToPackGoTab)) { _ in
            store.selectedTab = .packGo
        }
    }
}
