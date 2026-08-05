import SwiftUI
import StoreKit

/// Serene Moment Premium paywall — mist-styled, with the App Store-required
/// disclosures (price/period, restore, Terms & Privacy).
struct PremiumView: View {
    @Environment(PremiumStore.self) private var premium
    @Environment(\.dismiss) private var dismiss

    @State private var selectedID = PremiumStore.ProductID.yearly

    private let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    private let privacyURL = URL(string: "https://wallpapercat.com/p-terms")!

    private let perks: [(String, String, String)] = [
        ("square.grid.2x2.fill", "The full collection", "Unlock every Premium scene across all seven chakras."),
        ("sparkles", "New packs regularly", "Fresh calming scenes added over time — yours as they land."),
        ("square.and.arrow.down.fill", "Save & share it all", "Set any wallpaper to your Lock Screen or share it."),
        ("heart.fill", "Support Serene Moment", "Keep the app calm, offline and completely ad-free.")
    ]

    var body: some View {
        ZStack {
            Theme.mist()
            ScrollView {
                VStack(spacing: 24) {
                    closeRow
                    LogoMark(size: 78)
                    titleBlock
                    perkList
                    if premium.isPremium {
                        activeBadge
                    } else {
                        plans
                        subscribeButton
                        legal
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var closeRow: some View {
        HStack {
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 36, height: 36)
                    .background(Theme.veil, in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 1))
            }
        }
        .padding(.top, 12)
    }

    private var titleBlock: some View {
        VStack(spacing: 6) {
            Text("Serene Moment Premium")
                .font(.system(size: 26, weight: .light))
                .foregroundStyle(Theme.ink)
            Text("Everything unlocked. Cancel anytime.")
                .font(.system(size: 14.5, weight: .regular))
                .foregroundStyle(Theme.inkSoft)
        }
    }

    private var perkList: some View {
        VStack(spacing: 14) {
            ForEach(perks, id: \.0) { icon, title, subtitle in
                HStack(spacing: 14) {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.mistBlue)
                        .frame(width: 34, height: 34)
                        .background(Theme.mistBlue.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.system(size: 15.5, weight: .semibold)).foregroundStyle(Theme.ink)
                        Text(subtitle).font(.system(size: 12.5, weight: .regular)).foregroundStyle(Theme.inkSoft)
                    }
                    Spacer()
                }
            }
        }
        .padding(18)
        .veilCard(cornerRadius: 24)
    }

    // MARK: - Plans

    @ViewBuilder private var plans: some View {
        if premium.products.isEmpty {
            ProgressView()
                .tint(Theme.ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
        } else {
            VStack(spacing: 12) {
                ForEach(premium.products, id: \.id) { product in
                    planCard(product)
                }
            }
        }
    }

    private func planCard(_ product: Product) -> some View {
        let isSelected = product.id == selectedID
        let isYearly = product.id == PremiumStore.ProductID.yearly
        return Button {
            withAnimation(.spring(response: 0.3)) { selectedID = product.id }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle().strokeBorder(isSelected ? Theme.mistBlue : Theme.ink.opacity(0.25), lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if isSelected { Circle().fill(Theme.mistBlue).frame(width: 12, height: 12) }
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(product.displayName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                        if isYearly {
                            Text("BEST VALUE")
                                .font(.system(size: 9, weight: .heavy))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Theme.mistBlue, in: Capsule())
                        }
                    }
                    if let trial = premium.trialLabel(for: product) {
                        Text("\(trial), then \(premium.priceLabel(for: product))")
                            .font(.system(size: 12.5, weight: .regular))
                            .foregroundStyle(Theme.inkSoft)
                    } else {
                        Text(premium.priceLabel(for: product))
                            .font(.system(size: 12.5, weight: .regular))
                            .foregroundStyle(Theme.inkSoft)
                    }
                }
                Spacer()
                Text(product.displayPrice)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.ink)
            }
            .padding(16)
            .veilCard(cornerRadius: 20)
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(isSelected ? Theme.mistBlue : .clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
    }

    private var subscribeButton: some View {
        let selected = premium.product(id: selectedID)
        let hasTrial = selected.flatMap { premium.trialLabel(for: $0) } != nil
        return VStack(spacing: 10) {
            Button {
                guard let selected else { return }
                Task { await premium.purchase(selected) }
            } label: {
                Group {
                    if premium.purchaseInFlight {
                        ProgressView().tint(.white)
                    } else {
                        Text(hasTrial ? "Start free trial" : "Subscribe")
                            .font(.system(size: 17, weight: .semibold))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Theme.ink, in: Capsule())
            }
            .disabled(selected == nil || premium.purchaseInFlight)

            if let selected {
                Text(autoRenewNote(for: selected))
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func autoRenewNote(for product: Product) -> String {
        let price = premium.priceLabel(for: product)
        if premium.trialLabel(for: product) != nil {
            return "Free for 7 days, then \(price). Auto-renews until cancelled."
        }
        return "\(price). Auto-renews until cancelled."
    }

    private var legal: some View {
        VStack(spacing: 10) {
            Button("Restore Purchases") { Task { await premium.restore() } }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.mistBlue)
            HStack(spacing: 6) {
                Link("Terms of Use", destination: termsURL)
                Text("·").foregroundStyle(Theme.inkSoft)
                Link("Privacy Policy", destination: privacyURL)
            }
            .font(.system(size: 12, weight: .regular))
            .foregroundStyle(Theme.inkSoft)
        }
        .padding(.top, 2)
    }

    private var activeBadge: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                Text("Premium active — thank you!")
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(Theme.ink, in: Capsule())

            Text("Manage or cancel anytime in Settings › Apple ID › Subscriptions.")
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Xcode Canvas preview
#Preview("Premium") {
    PremiumView()
        .environment(PremiumStore())
}
