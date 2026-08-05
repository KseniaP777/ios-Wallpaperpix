import Foundation

/// The deterministic catalog: every chakra rendered in each of the six
/// meditative styles. No network, no bundled images.
@Observable
final class WallpaperCatalog {
    private(set) var wallpapers: [Wallpaper] = []

    init() { build() }

    /// Quiet, breath-like names, one per style slot.
    private static let names: [Chakra: [String]] = [
        .root:        ["Red Wash", "Grounding Ring", "Clay Sands", "Rose Petals", "Ember Lake", "Deep Dawn"],
        .sacral:      ["Amber Wash", "Warm Ring", "Desert Sands", "Marigold Petals", "Honey Lake", "Soft Dawn"],
        .solarPlexus: ["Golden Wash", "Sun Ring", "Harvest Sands", "Buttercup Petals", "Gold Lake", "First Dawn"],
        .heart:       ["Green Wash", "One Breath", "Moss Sands", "Leaf Petals", "Quiet Lake", "Meadow Dawn"],
        .throat:      ["Blue Wash", "Still Ring", "Tide Sands", "Rain Petals", "Mirror Lake", "Sea Dawn"],
        .thirdEye:    ["Indigo Wash", "Focus Ring", "Dusk Sands", "Iris Petals", "Night Lake", "Violet Dawn"],
        .crown:       ["Lilac Wash", "Halo Ring", "Moon Sands", "Lotus Petals", "Silver Lake", "Gentle Dawn"],
    ]

    /// The first `freeStylesPerChakra` styles are free; the rest are Premium.
    private static let styleCycle: [WallpaperStyle] =
        [.wash, .ring, .sands, .petals, .lake, .dawn]

    static let freeStylesPerChakra = 3

    private func build() {
        var result: [Wallpaper] = []
        for chakra in Chakra.allCases {
            let names = Self.names[chakra] ?? []
            for (i, style) in Self.styleCycle.enumerated() {
                let seed = UInt64(chakra.number) &* 4_000_037 &+ UInt64(i) &* 211 &+ 53
                let name = i < names.count ? names[i] : "\(chakra.name) \(i + 1)"
                result.append(
                    Wallpaper(id: "\(chakra.rawValue)-\(style.rawValue)-\(i)",
                              chakra: chakra, style: style, seed: seed, name: name,
                              isPremium: i >= Self.freeStylesPerChakra)
                )
            }
        }
        wallpapers = result
    }

    // MARK: - Derived collections

    func wallpapers(for chakra: Chakra) -> [Wallpaper] {
        wallpapers.filter { $0.chakra == chakra }
    }

    func wallpaper(id: String) -> Wallpaper? {
        wallpapers.first { $0.id == id }
    }

    var freeWallpapers: [Wallpaper] { wallpapers.filter { !$0.isPremium } }
    var premiumWallpapers: [Wallpaper] { wallpapers.filter { $0.isPremium } }
}
