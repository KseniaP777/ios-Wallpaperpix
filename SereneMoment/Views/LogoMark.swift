import SwiftUI

/// Serene Moment's mark — a single thin breath-ring, echoing the app icon.
struct LogoMark: View {
    var size: CGFloat = 26

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [.white.opacity(0.9), Theme.mistBlue.opacity(0.15)],
                                     center: .center, startRadius: 0, endRadius: size * 0.5))
            Circle()
                .stroke(Theme.mistBlue, lineWidth: max(1.5, size * 0.05))
                .padding(size * 0.16)
        }
        .frame(width: size, height: size)
        .shadow(color: Theme.mistBlue.opacity(0.35), radius: size * 0.15, y: size * 0.05)
    }
}

/// The mark next to the wordmark.
struct LogoLockup: View {
    var size: CGFloat = 26

    var body: some View {
        HStack(spacing: 8) {
            LogoMark(size: size)
            Text("Serene Moment")
                .font(.system(size: size * 0.62, weight: .medium))
                .tracking(0.4)
                .foregroundStyle(Theme.ink)
        }
    }
}

// MARK: - Xcode Canvas preview
#Preview("Logo") {
    ZStack {
        Theme.mist()
        VStack(spacing: 26) {
            LogoMark(size: 90)
            LogoLockup(size: 30)
        }
    }
}
