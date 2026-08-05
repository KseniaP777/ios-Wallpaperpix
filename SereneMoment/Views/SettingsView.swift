import SwiftUI

/// Settings on the mist canvas — Premium, palette, about.
struct SettingsView: View {
    @Environment(PremiumStore.self) private var premium
    @AppStorage(PaletteMode.storageKey) private var paletteRaw = PaletteMode.trueColors.rawValue
    @State private var showPaywall = false

    private var isCalm: Binding<Bool> {
        Binding(
            get: { paletteRaw == PaletteMode.calm.rawValue },
            set: { paletteRaw = ($0 ? PaletteMode.calm : PaletteMode.trueColors).rawValue }
        )
    }

    var body: some View {
        ZStack {
            Theme.mist()
            ScrollView {
                VStack(spacing: 18) {
                    header
                    premiumCard
                    paletteCard
                    section("About") {
                        row("info.circle", "Version", trailing: "1.0")
                        row("paintpalette", "Wallpapers", trailing: "42 · 7 chakras")
                        row("hand.raised", "Made offline — your data stays on device")
                    }
                    Text("Breathe. You are exactly where you need to be.")
                        .font(.system(size: 12.5, weight: .regular))
                        .foregroundStyle(Theme.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .sheet(isPresented: $showPaywall) { PremiumView() }
    }

    private var header: some View {
        HStack {
            Text("Settings")
                .font(.system(size: 31, weight: .light))
                .foregroundStyle(Theme.ink)
            Spacer()
        }
        .padding(.top, 6)
    }

    private var premiumCard: some View {
        Button { showPaywall = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 3) {
                    Text(premium.isPremium ? "Serene Moment Premium" : "Go Premium")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(premium.isPremium
                         ? "Active — thank you for your support!"
                         : "The full collection & new packs")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer()
                Image(systemName: premium.isPremium ? "checkmark.seal.fill" : "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(18)
            .background(
                LinearGradient(colors: [Theme.mistBlue, Color(red: 0.71, green: 0.62, blue: 0.86)],
                               startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
            .shadow(color: Theme.mistBlue.opacity(0.4), radius: 14, y: 7)
        }
        .buttonStyle(.plain)
    }

    private var paletteCard: some View {
        Toggle(isOn: isCalm.animation(.easeInOut(duration: 0.25))) {
            HStack(spacing: 12) {
                Image(systemName: isCalm.wrappedValue ? "moon.stars.fill" : "sun.max.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.mistBlue)
                    .frame(width: 24)
                Text(isCalm.wrappedValue ? "Calm, soft palette" : "Bright, true colours")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Theme.ink)
            }
        }
        .tint(Theme.mistBlue)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .veilCard(cornerRadius: 20)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.4)
                .foregroundStyle(Theme.inkSoft)
                .padding(.leading, 4)
            VStack(spacing: 0) { content() }
                .veilCard(cornerRadius: 20)
        }
    }

    private func row(_ icon: String, _ title: String, trailing: String? = nil) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(Theme.mistBlue).frame(width: 24)
            Text(title).font(.system(size: 15, weight: .medium)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            if let trailing {
                Text(trailing).font(.system(size: 14, weight: .regular)).foregroundStyle(Theme.inkSoft)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
    }
}

// MARK: - Xcode Canvas preview
#Preview("Settings") {
    SettingsView()
        .environment(PremiumStore())
}
