import Foundation

/// A single Serene Moment wallpaper — generated natively from a chakra
/// palette, a meditative `style`, and a deterministic `seed`.
struct Wallpaper: Identifiable, Hashable {
    let id: String          // e.g. "heart-lake-4"
    let chakra: Chakra
    let style: WallpaperStyle
    let seed: UInt64
    let name: String        // e.g. "Quiet Lake"
    let isPremium: Bool

    var affirmation: String { chakra.affirmation }
    var subtitle: String { "\(chakra.name) · \(chakra.focus)" }
}

/// Serene Moment's scene language — the most minimal of the family:
/// meditative, almost-empty compositions with a single quiet gesture.
enum WallpaperStyle: String, CaseIterable, Hashable {
    case wash    // an ultra-smooth colour wash, nothing else
    case ring    // one thin luminous breath-ring
    case sands   // gentle layered strata, like raked sand
    case petals  // large translucent circles resting on each other
    case lake    // a bright horizon line mirrored in still water
    case dawn    // a soft glow rising from below

    var displayName: String {
        switch self {
        case .wash:   return "Wash"
        case .ring:   return "Ring"
        case .sands:  return "Sands"
        case .petals: return "Petals"
        case .lake:   return "Lake"
        case .dawn:   return "Dawn"
        }
    }
}

/// Deterministic PRNG (SplitMix64) so a seed always renders the same scene.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E3779B97F4A7C15 }

    mutating func next() -> UInt64 {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    mutating func unit() -> Double {
        Double(next() >> 11) * (1.0 / 9007199254740992.0)
    }

    mutating func range(_ lo: Double, _ hi: Double) -> Double {
        lo + unit() * (hi - lo)
    }
}
