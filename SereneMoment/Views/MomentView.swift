import SwiftUI

/// Serene Moment's signature screen — not a catalog but a tiny guided ritual:
/// *pause → name the feeling → three slow breaths → receive your wallpapers.*
/// The design goal: the user calms down first, then chooses.
struct MomentView: View {
    @Environment(WallpaperCatalog.self) private var catalog
    @State private var stage: Stage = .welcome
    @State private var chosen: Feeling?
    @State private var selection: Wallpaper?

    enum Stage { case welcome, feeling, breathing, result }

    struct Feeling: Identifiable, Equatable {
        var id: String { title }
        let title: String
        let chakra: Chakra
    }

    private let feelings: [Feeling] = [
        Feeling(title: "Anxious, on edge",          chakra: .root),
        Feeling(title: "Tense, wound up",           chakra: .sacral),
        Feeling(title: "Doubting myself",           chakra: .solarPlexus),
        Feeling(title: "Heavy-hearted",             chakra: .heart),
        Feeling(title: "My mind won't quiet down",  chakra: .throat),
        Feeling(title: "Overthinking everything",   chakra: .thirdEye),
        Feeling(title: "Restless, can't switch off", chakra: .crown),
    ]

    var body: some View {
        ZStack {
            Theme.mist(tint: stage == .result || stage == .breathing
                       ? chosen?.chakra.pastel : nil)
                .animation(.easeInOut(duration: 0.8), value: stage)

            Group {
                switch stage {
                case .welcome:   welcome
                case .feeling:   feelingPicker
                case .breathing: BreathPause(chakra: chosen?.chakra ?? .heart) {
                                     advance(to: .result)
                                 }
                case .result:    result
                }
            }
            .transition(.opacity)
        }
        .fullScreenCover(item: $selection) { WallpaperDetailView(wallpaper: $0) }
    }

    private func advance(to next: Stage) {
        withAnimation(.easeInOut(duration: 0.6)) { stage = next }
    }

    // MARK: - Stage 1 · Welcome

    private var welcome: some View {
        VStack(spacing: 0) {
            Spacer()
            PulsingRing(color: Theme.mistBlue)
                .frame(width: 190, height: 190)
                .padding(.bottom, 44)
            Text("Take a moment")
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(Theme.ink)
            Text("A short pause, then wallpapers\nchosen for how you feel.")
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
            Spacer()
            Button { advance(to: .feeling) } label: {
                Text("Begin")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .background(Theme.ink, in: Capsule())
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 36)
        }
    }

    // MARK: - Stage 2 · Name the feeling

    private var feelingPicker: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("How does your\nmind feel right now?")
                .font(.system(size: 30, weight: .light))
                .foregroundStyle(Theme.ink)
                .padding(.top, 70)
                .padding(.bottom, 26)
            VStack(spacing: 11) {
                ForEach(feelings) { feeling in
                    Button {
                        chosen = feeling
                        advance(to: .breathing)
                    } label: {
                        HStack(spacing: 13) {
                            Circle()
                                .fill(feeling.chakra.pastel)
                                .frame(width: 15, height: 15)
                            Text(feeling.title)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(Theme.ink)
                            Spacer()
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 15)
                        .veilCard(cornerRadius: 20)
                    }
                    .buttonStyle(.plain)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 26)
    }

    // MARK: - Stage 4 · Result

    private var result: some View {
        let chakra = chosen?.chakra ?? .heart
        let items = catalog.wallpapers(for: chakra)
        return ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("Your colour today")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                        .textCase(.uppercase)
                        .tracking(1.4)
                    Text(chakra.name)
                        .font(.system(size: 36, weight: .light))
                        .foregroundStyle(Theme.ink)
                    Text("\u{201C}\(chakra.affirmation)\u{201D}")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Theme.inkSoft)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 76)
                .padding(.horizontal, 30)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(items) { wp in
                            VStack(spacing: 8) {
                                WallpaperCanvas(wallpaper: wp)
                                    .frame(width: 170, height: 330)
                                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                                        .stroke(.white.opacity(0.85), lineWidth: 1.5))
                                    .overlay(alignment: .topTrailing) { LockBadge(wallpaper: wp) }
                                    .shadow(color: Theme.ink.opacity(0.12), radius: 14, y: 8)
                                Text(wp.name)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Theme.ink)
                            }
                            .onTapGesture { selection = wp }
                        }
                    }
                    .padding(.horizontal, 26)
                    .padding(.vertical, 6)
                }

                Text(chakra.soothes)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Theme.inkSoft)
                    .lineSpacing(3)
                    .padding(.horizontal, 30)

                Button {
                    chosen = nil
                    advance(to: .welcome)
                } label: {
                    Text("Start over")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 11)
                        .veilCard(cornerRadius: 20)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 30)
            }
        }
        .scrollIndicators(.hidden)
    }
}

// MARK: - Stage 3 · Three slow breaths

/// A quiet interlude: the ring breathes three times (4s in · 4s out), then
/// hands control back. Skippable.
struct BreathPause: View {
    let chakra: Chakra
    var onDone: () -> Void

    @State private var expanded = false
    @State private var halves = 0    // 6 halves = 3 full breaths

    private let timer = Timer.publish(every: 4.0, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            ZStack {
                Circle()
                    .fill(chakra.pastel.opacity(0.7))
                    .frame(width: 230, height: 230)
                    .scaleEffect(expanded ? 1.0 : 0.55)
                    .blur(radius: 2)
                Circle()
                    .stroke(chakra.accent.opacity(0.8), lineWidth: 2)
                    .frame(width: 230, height: 230)
                    .scaleEffect(expanded ? 1.0 : 0.55)
                Text(expanded ? "Breathe in…" : "…and out")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(Theme.ink)
            }
            .padding(.bottom, 50)
            Text("Three slow breaths")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.inkSoft)
            Spacer()
            Button("Skip") { onDone() }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
                .padding(.bottom, 40)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 4.0)) { expanded = true }
        }
        .onReceive(timer) { _ in
            halves += 1
            if halves >= 6 {
                onDone()
            } else {
                withAnimation(.easeInOut(duration: 4.0)) { expanded.toggle() }
            }
        }
    }
}

/// Small lock badge shown on premium tiles.
struct LockBadge: View {
    let wallpaper: Wallpaper
    @Environment(PremiumStore.self) private var premium

    var body: some View {
        if wallpaper.isPremium && !premium.isPremium {
            Image(systemName: "lock.fill")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Theme.ink.opacity(0.7))
                .padding(6)
                .background(.white.opacity(0.85), in: Circle())
                .padding(8)
        }
    }
}

/// The slowly pulsing welcome ring.
struct PulsingRing: View {
    let color: Color
    @State private var expanded = false

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.18))
                .scaleEffect(expanded ? 1.0 : 0.72)
            Circle()
                .stroke(color.opacity(0.8), lineWidth: 2)
                .scaleEffect(expanded ? 1.0 : 0.72)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
                expanded = true
            }
        }
    }
}

// MARK: - Xcode Canvas preview
#Preview("Moment") {
    MomentView()
        .environment(WallpaperCatalog())
        .environment(FavoritesStore())
        .environment(PremiumStore())
}
