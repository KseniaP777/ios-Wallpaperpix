import SwiftUI

struct FavoritesView: View {
    @Environment(WallpaperCatalog.self) private var catalog
    @Environment(FavoritesStore.self) private var favorites
    @State private var selection: Wallpaper?

    private var items: [Wallpaper] {
        catalog.wallpapers.filter { favorites.isFavorite($0.id) }
    }

    private let columns = [GridItem(.flexible(), spacing: 16),
                           GridItem(.flexible(), spacing: 16)]

    var body: some View {
        ZStack {
            Theme.mist()
            if items.isEmpty {
                empty
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        title
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(items) { wp in
                                WallpaperCard(wallpaper: wp)
                                    .onTapGesture { selection = wp }
                            }
                        }
                        .padding(.horizontal, 22)
                    }
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
            }
        }
        .fullScreenCover(item: $selection) { WallpaperDetailView(wallpaper: $0) }
    }

    private var title: some View {
        HStack {
            Text("Saved")
                .font(.system(size: 31, weight: .light))
                .foregroundStyle(Theme.ink)
            Spacer()
            Text("\(items.count)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
    }

    private var empty: some View {
        VStack(spacing: 14) {
            Image(systemName: "heart")
                .font(.system(size: 42, weight: .ultraLight))
                .foregroundStyle(Theme.mistBlue)
            Text("No favourites yet")
                .font(.system(size: 21, weight: .light))
                .foregroundStyle(Theme.ink)
            Text("Tap the heart on any wallpaper\nto keep it here.")
                .multilineTextAlignment(.center)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(Theme.inkSoft)
        }
    }
}

// MARK: - Xcode Canvas preview
#Preview("Saved") {
    let cat = WallpaperCatalog()
    let favs = FavoritesStore()
    cat.wallpapers.prefix(4).forEach { favs.toggle($0.id) }
    return FavoritesView()
        .environment(cat)
        .environment(favs)
        .environment(PremiumStore())
}
