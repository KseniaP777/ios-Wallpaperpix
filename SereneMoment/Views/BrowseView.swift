import SwiftUI

/// The direct route: browse all wallpapers, filtered by chakra.
struct BrowseView: View {
    @Environment(WallpaperCatalog.self) private var catalog
    @State private var filter: Chakra?
    @State private var selection: Wallpaper?

    private let columns = [GridItem(.flexible(), spacing: 16),
                           GridItem(.flexible(), spacing: 16)]

    private var items: [Wallpaper] {
        guard let filter else { return catalog.wallpapers }
        return catalog.wallpapers(for: filter)
    }

    var body: some View {
        ZStack {
            Theme.mist(tint: filter?.pastel)
            ScrollView {
                VStack(spacing: 18) {
                    header
                    filterRow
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
        .fullScreenCover(item: $selection) { WallpaperDetailView(wallpaper: $0) }
    }

    private var header: some View {
        HStack {
            Text("Browse")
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

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                chip(nil, label: "All")
                ForEach(Chakra.allCases) { chakra in
                    chip(chakra, label: chakra.name)
                }
            }
            .padding(.horizontal, 22)
        }
    }

    private func chip(_ chakra: Chakra?, label: String) -> some View {
        let selected = filter == chakra
        return Button {
            withAnimation(.easeInOut(duration: 0.3)) { filter = chakra }
        } label: {
            HStack(spacing: 7) {
                if let chakra {
                    Circle().fill(chakra.pastel).frame(width: 11, height: 11)
                }
                Text(label)
                    .font(.system(size: 13.5, weight: selected ? .semibold : .medium))
                    .foregroundStyle(selected ? .white : Theme.ink)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(selected ? AnyShapeStyle(Theme.ink) : AnyShapeStyle(Theme.veil), in: Capsule())
            .overlay(Capsule().stroke(.white.opacity(selected ? 0 : 0.9), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

/// A minimal, airy wallpaper tile: the scene with its name resting below it.
struct WallpaperCard: View {
    let wallpaper: Wallpaper
    @Environment(FavoritesStore.self) private var favorites
    @Environment(PremiumStore.self) private var premium

    var body: some View {
        VStack(spacing: 8) {
            WallpaperCanvas(wallpaper: wallpaper)
                .aspectRatio(9.0 / 17.5, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.white.opacity(0.85), lineWidth: 1.5))
                .overlay(alignment: .topTrailing) { badge }
                .shadow(color: Theme.ink.opacity(0.10), radius: 12, y: 7)
            VStack(spacing: 1) {
                Text(wallpaper.name)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(wallpaper.chakra.name)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(Theme.inkSoft)
            }
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder private var badge: some View {
        if wallpaper.isPremium && !premium.isPremium {
            Image(systemName: "lock.fill")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Theme.ink.opacity(0.7))
                .padding(6)
                .background(.white.opacity(0.85), in: Circle())
                .padding(7)
        } else if favorites.isFavorite(wallpaper.id) {
            Image(systemName: "heart.fill")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white)
                .padding(6)
                .background(Theme.mistBlue, in: Circle())
                .padding(7)
        }
    }
}

// MARK: - Xcode Canvas preview
#Preview("Browse") {
    BrowseView()
        .environment(WallpaperCatalog())
        .environment(FavoritesStore())
        .environment(PremiumStore())
}
