import Foundation

/// Which set of chakra colours the app draws with. Persisted so it applies
/// everywhere — grid thumbnails, wallpapers, and the images saved to Photos.
enum PaletteMode: String, CaseIterable, Identifiable {
    case trueColors   // classic bright spectrum (default)
    case calm         // softened, restful tones

    var id: String { rawValue }

    static let storageKey = "serenemoment.paletteMode"

    /// The user's current choice, read straight from `UserDefaults`.
    static var current: PaletteMode {
        UserDefaults.standard.string(forKey: storageKey)
            .flatMap(PaletteMode.init(rawValue:)) ?? .trueColors
    }
}
