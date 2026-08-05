import SwiftUI

/// Root tab bar — Moment · Browse · Breathe · Saved · Settings.
struct RootView: View {
    @AppStorage("serenemoment.onboarded.v1") private var onboarded = false
    @State private var selection = 0

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        TabView(selection: $selection) {
            MomentView()
                .tabItem { Label("Moment", systemImage: "circle.circle") }
                .tag(0)

            BrowseView()
                .tabItem { Label("Browse", systemImage: "square.grid.2x2") }
                .tag(1)

            BreatheView()
                .tabItem { Label("Breathe", systemImage: "wind") }
                .tag(2)

            FavoritesView()
                .tabItem { Label("Saved", systemImage: "heart") }
                .tag(3)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
                .tag(4)
        }
        .tint(Theme.ink)
        .overlay {
            if !onboarded {
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.4)) { onboarded = true }
                }
                .transition(.opacity)
            }
        }
    }
}

// MARK: - Xcode Canvas preview
#Preview("Root") {
    RootView()
        .environment(WallpaperCatalog())
        .environment(FavoritesStore())
        .environment(PremiumStore())
}
