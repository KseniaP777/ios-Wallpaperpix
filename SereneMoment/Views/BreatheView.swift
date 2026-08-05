import SwiftUI

/// Box breathing (4·4·4·4) on the mist canvas — a fuller session than the
/// three-breath pause in Moment.
struct BreatheView: View {
    @AppStorage(PaletteMode.storageKey) private var paletteRaw = PaletteMode.trueColors.rawValue
    @State private var chakra: Chakra = .heart
    @State private var isRunning = false
    @State private var phaseIndex = 0

    private enum Phase: CaseIterable {
        case inhale, holdIn, exhale, holdOut
        var label: String {
            switch self {
            case .inhale:  return "Breathe in"
            case .holdIn:  return "Hold"
            case .exhale:  return "Breathe out"
            case .holdOut: return "Hold"
            }
        }
        var scale: CGFloat {
            switch self {
            case .inhale, .holdIn: return 1.0
            case .exhale, .holdOut: return 0.55
            }
        }
    }

    private let seconds = 4.0
    private var phase: Phase { Phase.allCases[phaseIndex % 4] }
    private let timer = Timer.publish(every: 4.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Theme.mist(tint: chakra.pastel)
                .animation(.easeInOut(duration: 0.5), value: chakra)

            VStack(spacing: 0) {
                header
                Spacer()
                orb
                Spacer()
                chakraPicker
                startButton
            }
            .padding(.horizontal, 26)
            .padding(.bottom, 26)
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }
            withAnimation(.easeInOut(duration: seconds)) { phaseIndex += 1 }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("Breathe")
                .font(.system(size: 30, weight: .light))
                .foregroundStyle(Theme.ink)
            Text("In for 4 · hold 4 · out for 4 · hold 4")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.inkSoft)
        }
        .padding(.top, 20)
    }

    private var orb: some View {
        ZStack {
            Circle()
                .fill(chakra.pastel.opacity(0.7))
                .frame(width: 300, height: 300)
                .scaleEffect(isRunning ? phase.scale : 0.78)
                .blur(radius: 3)
            Circle()
                .stroke(chakra.accent.opacity(0.8), lineWidth: 2)
                .frame(width: 300, height: 300)
                .scaleEffect(isRunning ? phase.scale : 0.78)
            Text(isRunning ? phase.label : "Tap start")
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(Theme.ink)
        }
        .animation(.easeInOut(duration: seconds), value: phaseIndex)
        .animation(.easeInOut(duration: 0.6), value: isRunning)
    }

    private var chakraPicker: some View {
        HStack(spacing: 13) {
            ForEach(Chakra.allCases) { c in
                Circle()
                    .fill(c.pastel)
                    .frame(width: c == chakra ? 27 : 19, height: c == chakra ? 27 : 19)
                    .overlay(Circle().stroke(c.accent.opacity(c == chakra ? 0.9 : 0.25), lineWidth: 2))
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3)) { chakra = c }
                    }
            }
        }
        .padding(.bottom, 18)
    }

    private var startButton: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                isRunning.toggle()
                if isRunning { phaseIndex = 0 }
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                Text(isRunning ? "Pause" : "Start")
            }
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.ink, in: Capsule())
        }
    }
}

// MARK: - Xcode Canvas preview
#Preview("Breathe") {
    BreatheView()
}
