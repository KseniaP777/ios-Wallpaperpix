import SwiftUI

/// Full-screen wallpaper view with save / share / favourite. The artwork is
/// full-bleed; a tap toggles the affirmation overlay.
struct WallpaperDetailView: View {
    let wallpaper: Wallpaper

    @Environment(\.dismiss) private var dismiss
    @Environment(FavoritesStore.self) private var favorites
    @Environment(PremiumStore.self) private var premium

    @State private var saveState: SaveState = .idle
    @State private var showAffirmation = true
    @State private var shareImage: ShareImage?
    @State private var showPaywall = false

    enum SaveState { case idle, saving, done, failed }

    private var locked: Bool { wallpaper.isPremium && !premium.isPremium }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            WallpaperCanvas(wallpaper: wallpaper)
                .ignoresSafeArea()

            LinearGradient(colors: [.black.opacity(0.4), .clear, .clear, .black.opacity(0.7)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack {
                topRow
                Spacer()
                if showAffirmation { affirmationBlock }
                Spacer()
                bottomPanel
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 30)
        }
        .statusBarHidden(true)
        .onTapGesture {
            withAnimation(.easeInOut) { showAffirmation.toggle() }
        }
        .sheet(item: $shareImage) { ShareSheet(items: [$0.image]) }
        .sheet(isPresented: $showPaywall) { PremiumView() }
    }

    private var topRow: some View {
        HStack {
            circleButton("xmark") { dismiss() }
            Spacer()
            circleButton(favorites.isFavorite(wallpaper.id) ? "heart.fill" : "heart") {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    favorites.toggle(wallpaper.id)
                }
            }
        }
    }

    private var affirmationBlock: some View {
        VStack(spacing: 10) {
            Image(systemName: wallpaper.chakra.symbol)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
            Text("\u{201C}\(wallpaper.affirmation)\u{201D}")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .shadow(color: .black.opacity(0.4), radius: 8)
        }
        .padding(.horizontal, 20)
        .transition(.opacity)
    }

    private var bottomPanel: some View {
        VStack(spacing: 16) {
            VStack(spacing: 4) {
                Text(wallpaper.name)
                    .font(.system(size: 24, weight: .semibold, design: .serif))
                    .foregroundStyle(.white)
                Text(wallpaper.subtitle)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
            }

            HStack(spacing: 12) {
                Button(action: save) {
                    HStack(spacing: 8) {
                        Group {
                            if locked {
                                Image(systemName: "lock.fill")
                            } else {
                                switch saveState {
                                case .idle:   Image(systemName: "square.and.arrow.down.fill")
                                case .saving: ProgressView().tint(.black)
                                case .done:   Image(systemName: "checkmark")
                                case .failed: Image(systemName: "exclamationmark.triangle.fill")
                                }
                            }
                        }
                        Text(saveLabel)
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(.white, in: Capsule())
                    .shadow(color: .black.opacity(0.25), radius: 12, y: 4)
                }
                .disabled(saveState == .saving)

                Button(action: share) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 54, height: 54)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().stroke(.white.opacity(0.15), lineWidth: 1))
                }
            }

            if locked {
                Button { showPaywall = true } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                        Text("Part of the Premium collection")
                    }
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                }
            }
        }
    }

    private var saveLabel: String {
        if locked { return "Unlock with Premium" }
        switch saveState {
        case .idle:   return "Save to Photos"
        case .saving: return "Saving…"
        case .done:   return "Saved!"
        case .failed: return "Try again"
        }
    }

    private func circleButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().stroke(.white.opacity(0.15), lineWidth: 1))
        }
    }

    private func save() {
        if locked { showPaywall = true; return }
        saveState = .saving
        Task {
            do {
                try await WallpaperRenderer.save(wallpaper)
                saveState = .done
            } catch {
                saveState = .failed
            }
            try? await Task.sleep(for: .seconds(2))
            if saveState != .saving { saveState = .idle }
        }
    }

    private func share() {
        if locked { showPaywall = true; return }
        guard let image = WallpaperRenderer.image(for: wallpaper, size: CGSize(width: 900, height: 1950)) else { return }
        shareImage = ShareImage(image: image)
    }
}

/// Wrapper so a rendered image can drive an `.sheet(item:)`.
struct ShareImage: Identifiable {
    let id = UUID()
    let image: UIImage
}

/// UIKit share sheet bridge.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

// MARK: - Xcode Canvas preview
#Preview("Detail") {
    WallpaperDetailView(wallpaper: WallpaperCatalog().wallpapers[1])
        .environment(FavoritesStore())
        .environment(PremiumStore())
}
