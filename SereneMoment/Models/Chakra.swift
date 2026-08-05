import SwiftUI

/// The seven chakras — the app's spine. Each carries its traditional colour
/// plus the calming framing Serene Air is built around: what it soothes, an
/// affirmation, and the palettes used to render every wallpaper.
enum Chakra: String, CaseIterable, Identifiable, Hashable {
    case root, sacral, solarPlexus, heart, throat, thirdEye, crown

    var id: String { rawValue }

    /// 1 (Root) … 7 (Crown).
    var number: Int { (Chakra.allCases.firstIndex(of: self) ?? 0) + 1 }

    var name: String {
        switch self {
        case .root:        return "Root"
        case .sacral:      return "Sacral"
        case .solarPlexus: return "Solar Plexus"
        case .heart:       return "Heart"
        case .throat:      return "Throat"
        case .thirdEye:    return "Third Eye"
        case .crown:       return "Crown"
        }
    }

    var sanskrit: String {
        switch self {
        case .root:        return "Muladhara"
        case .sacral:      return "Svadhisthana"
        case .solarPlexus: return "Manipura"
        case .heart:       return "Anahata"
        case .throat:      return "Vishuddha"
        case .thirdEye:    return "Ajna"
        case .crown:       return "Sahasrara"
        }
    }

    var element: String {
        switch self {
        case .root:        return "Earth"
        case .sacral:      return "Water"
        case .solarPlexus: return "Fire"
        case .heart:       return "Air"
        case .throat:      return "Ether"
        case .thirdEye:    return "Light"
        case .crown:       return "Thought"
        }
    }

    /// Seed (bija) mantra — a syllable to breathe with.
    var mantra: String {
        switch self {
        case .root:        return "LAM"
        case .sacral:      return "VAM"
        case .solarPlexus: return "RAM"
        case .heart:       return "YAM"
        case .throat:      return "HAM"
        case .thirdEye:    return "OM"
        case .crown:       return "AH"
        }
    }

    /// Solfeggio frequency often paired with the chakra (Hz).
    var frequency: Int {
        switch self {
        case .root:        return 396
        case .sacral:      return 417
        case .solarPlexus: return 528
        case .heart:       return 639
        case .throat:      return 741
        case .thirdEye:    return 852
        case .crown:       return 963
        }
    }

    /// One-line focus shown on cards.
    var focus: String {
        switch self {
        case .root:        return "Grounding & safety"
        case .sacral:      return "Ease & creativity"
        case .solarPlexus: return "Confidence & calm power"
        case .heart:       return "Compassion & healing"
        case .throat:      return "Clear, honest calm"
        case .thirdEye:    return "Clarity & focus"
        case .crown:       return "Peace & stillness"
        }
    }

    /// A short affirmation to rest on.
    var affirmation: String {
        switch self {
        case .root:        return "I am safe. I am here. I am held."
        case .sacral:      return "I let feelings flow through me with ease."
        case .solarPlexus: return "I am calm, capable and enough."
        case .heart:       return "I give and receive love gently."
        case .throat:      return "I speak my truth softly and clearly."
        case .thirdEye:    return "My mind is quiet. My vision is clear."
        case .crown:       return "I am at peace with what is."
        }
    }

    /// Longer, mental-health framing used on the detail screen.
    var soothes: String {
        switch self {
        case .root:
            return "Warm, earthy reds to settle a racing nervous system. Use these when you feel anxious, ungrounded, or unsafe — to remind your body that you are supported."
        case .sacral:
            return "Soft amber and coral to loosen tension and invite gentle movement. For creative blocks, guilt, or emotional numbness."
        case .solarPlexus:
            return "Sunlit golds to steady self-doubt without the jitters. For low confidence, overwhelm, and the pressure to prove yourself."
        case .heart:
            return "Healing greens that open the chest and slow the breath. For grief, loneliness, and being hard on yourself."
        case .throat:
            return "Cool, clear blues to quiet a noisy mind before you speak. For social anxiety and holding words in."
        case .thirdEye:
            return "Deep indigo to focus scattered thoughts and ease rumination. For overthinking and mental fog."
        case .crown:
            return "Weightless violet and white for stillness and letting go. For restlessness, and winding down toward sleep."
        }
    }

    /// SF Symbol used as the chakra's glyph.
    var symbol: String {
        switch self {
        case .root:        return "mountain.2.fill"
        case .sacral:      return "drop.fill"
        case .solarPlexus: return "sun.max.fill"
        case .heart:       return "leaf.fill"
        case .throat:      return "waveform"
        case .thirdEye:    return "eye.fill"
        case .crown:       return "sparkles"
        }
    }

    // MARK: - Colour language

    /// Wallpaper palette `[base, mid, accent, glow]`, chosen by ``PaletteMode``.
    var palette: [Color] {
        PaletteMode.current == .calm ? calmPalette : truePalette
    }

    /// The true seven-colour spectrum — red · orange · yellow · green · blue ·
    /// indigo · violet. The accent (`[2]`) is the exact spectral colour.
    var truePalette: [Color] {
        switch self {
        case .root:        return [c(0x2A0608), c(0x9E1420), c(0xE11D2A), c(0xFF8A93)]
        case .sacral:      return [c(0x2E1600), c(0xB85E00), c(0xF97A00), c(0xFFC07A)]
        case .solarPlexus: return [c(0x2E2800), c(0xC9A200), c(0xFFD200), c(0xFFEF8A)]
        case .heart:       return [c(0x052611), c(0x0F7C33), c(0x1FB24A), c(0x8CEBA6)]
        case .throat:      return [c(0x04182E), c(0x0F5DA8), c(0x1E93E6), c(0x8CC9FF)]
        case .thirdEye:    return [c(0x0E0E2C), c(0x2E2E9A), c(0x4B4BCB), c(0xA6A6F2)]
        case .crown:       return [c(0x1A0733), c(0x5E23A0), c(0x9B30FF), c(0xD8B0FF)]
        }
    }

    /// A softened, desaturated variant — same hues, gentler on the eye.
    var calmPalette: [Color] {
        switch self {
        case .root:        return [c(0x2A0E12), c(0x7A1E2B), c(0xE0556A), c(0xFF8A9A)]
        case .sacral:      return [c(0x2A1408), c(0x9A4A16), c(0xFF8A4A), c(0xFFC48A)]
        case .solarPlexus: return [c(0x2A2408), c(0xB89020), c(0xFFD24A), c(0xFFF0A8)]
        case .heart:       return [c(0x08221A), c(0x137A54), c(0x3FD693), c(0xA8F0CE)]
        case .throat:      return [c(0x081C2A), c(0x1E6FA8), c(0x46B6F0), c(0xA8DEF7)]
        case .thirdEye:    return [c(0x120E2A), c(0x3A3A9A), c(0x6E72E8), c(0xB6B8F5)]
        case .crown:       return [c(0x1A102A), c(0x6A3AA8), c(0xB07AF0), c(0xE6D2FA)]
        }
    }

    /// The single most representative accent colour.
    var accent: Color { palette[2] }

    /// A luminous highlight used for glows.
    var glow: Color { palette[3] }

    /// A light tint of the chakra colour for chrome on the paper background.
    var pastel: Color {
        switch self {
        case .root:        return c(0xF2C9CC)
        case .sacral:      return c(0xF6D8BC)
        case .solarPlexus: return c(0xF4E9B8)
        case .heart:       return c(0xC8E6CE)
        case .throat:      return c(0xC4DDF0)
        case .thirdEye:    return c(0xCFCFEE)
        case .crown:       return c(0xE2CCF4)
        }
    }

    private func c(_ hex: UInt) -> Color {
        Color(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
