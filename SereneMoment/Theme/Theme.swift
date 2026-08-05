import SwiftUI

/// Serene Moment's visual language: **morning mist**. A very pale, cool
/// lavender-blue wash, generous whitespace, feather-light type, and barely-there
/// cards. Everything is slow and quiet — the design itself is the exhale.
enum Theme {
    // Canvas
    static let mist0 = Color(red: 0.930, green: 0.938, blue: 0.965)  // pale sky
    static let mist1 = Color(red: 0.895, green: 0.882, blue: 0.940)  // pale lavender
    static let veil  = Color.white.opacity(0.72)                     // card fill

    // Type — cool slate ink
    static let ink     = Color(red: 0.20, green: 0.23, blue: 0.30)
    static let inkSoft = ink.opacity(0.55)

    // Accent — dusty mist blue
    static let mistBlue = Color(red: 0.624, green: 0.690, blue: 0.847)

    static let hairline = ink.opacity(0.07)

    /// Full-screen mist background, optionally tinted by a chakra's pastel.
    @ViewBuilder
    static func mist(tint: Color? = nil) -> some View {
        ZStack {
            LinearGradient(colors: [mist0, mist1], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            if let tint {
                RadialGradient(colors: [tint.opacity(0.55), .clear],
                               center: .init(x: 0.5, y: 0.3), startRadius: 0, endRadius: 480)
                    .ignoresSafeArea()
            }
            RadialGradient(colors: [.white.opacity(0.8), .clear],
                           center: .init(x: 0.5, y: 0.05), startRadius: 0, endRadius: 420)
                .ignoresSafeArea()
        }
    }
}

extension View {
    /// The barely-there "veil" card used across Serene Moment.
    func veilCard(cornerRadius: CGFloat = 26) -> some View {
        background(Theme.veil, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(.white.opacity(0.9), lineWidth: 1))
            .shadow(color: Theme.ink.opacity(0.05), radius: 16, y: 8)
    }
}
