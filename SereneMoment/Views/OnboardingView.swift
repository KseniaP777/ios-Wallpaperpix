import SwiftUI

/// First-launch welcome — three quiet pages on the mist.
struct OnboardingView: View {
    var onFinish: () -> Void
    @State private var page = 0

    private struct Page {
        let title: String
        let subtitle: String
        let chakra: Chakra
    }

    private let pages: [Page] = [
        Page(title: "Welcome to\nSerene Moment",
             subtitle: "Calming wallpapers, chosen through a short, quiet check-in.",
             chakra: .crown),
        Page(title: "Pause before\nyou pick",
             subtitle: "Tell it how your mind feels, breathe three slow breaths, and receive your colours.",
             chakra: .heart),
        Page(title: "Keep what\ncalms you",
             subtitle: "Save any scene to your Lock Screen — every one is drawn just for you.",
             chakra: .throat),
    ]

    var body: some View {
        ZStack {
            Theme.mist(tint: pages[page].chakra.pastel)
                .animation(.easeInOut(duration: 0.6), value: page)

            VStack(spacing: 0) {
                Spacer()
                PulsingRing(color: pages[page].chakra.accent.opacity(0.8))
                    .frame(width: 160, height: 160)
                    .padding(.bottom, 44)

                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { i in
                        pageView(pages[i]).tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 220)

                dots
                Spacer()
                button
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 40)
        }
    }

    private func pageView(_ p: Page) -> some View {
        VStack(spacing: 14) {
            Text(p.title)
                .font(.system(size: 30, weight: .light))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(p.subtitle)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
    }

    private var dots: some View {
        HStack(spacing: 8) {
            ForEach(pages.indices, id: \.self) { i in
                Capsule()
                    .fill(i == page ? Theme.ink : Theme.ink.opacity(0.2))
                    .frame(width: i == page ? 22 : 8, height: 8)
                    .animation(.spring(response: 0.3), value: page)
            }
        }
    }

    private var button: some View {
        Button {
            if page < pages.count - 1 {
                withAnimation { page += 1 }
            } else {
                onFinish()
            }
        } label: {
            Text(page < pages.count - 1 ? "Continue" : "Begin")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(Theme.ink, in: Capsule())
        }
    }
}

// MARK: - Xcode Canvas preview
#Preview("Onboarding") {
    OnboardingView(onFinish: {})
        .environment(PremiumStore())
}
