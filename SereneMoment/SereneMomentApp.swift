import SwiftUI

@main
struct SereneMomentApp: App {
    @State private var catalog = WallpaperCatalog()
    @State private var favorites = FavoritesStore()
    @State private var premium = PremiumStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(catalog)
                .environment(favorites)
                .environment(premium)
                .preferredColorScheme(.light)
        }
    }
}
