import SwiftUI

/// Renders a `Wallpaper` entirely in SwiftUI. Serene Moment's scenes are the
/// quietest of the family — near-empty, meditative compositions where a single
/// gesture (a ring, a horizon, a glow) rests on a deep colour field.
struct WallpaperCanvas: View {
    let wallpaper: Wallpaper
    @AppStorage(PaletteMode.storageKey) private var paletteRaw = PaletteMode.trueColors.rawValue

    private var palette: [Color] {
        let mode = PaletteMode(rawValue: paletteRaw) ?? .trueColors
        return mode == .calm ? wallpaper.chakra.calmPalette : wallpaper.chakra.truePalette
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                base(size)
                content(size)
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
    }

    private func base(_ size: CGSize) -> some View {
        LinearGradient(colors: [palette[0], palette[1].opacity(0.55), palette[0]],
                       startPoint: .top, endPoint: .bottom)
    }

    @ViewBuilder
    private func content(_ size: CGSize) -> some View {
        switch wallpaper.style {
        case .wash:   washStyle(size)
        case .ring:   ringStyle(size)
        case .sands:  sandsStyle(size)
        case .petals: petalsStyle(size)
        case .lake:   lakeStyle(size)
        case .dawn:   dawnStyle(size)
        }
    }

    // MARK: - Wash — an ultra-smooth colour wash, nothing else.

    private func washStyle(_ size: CGSize) -> some View {
        var gen = SeededGenerator(seed: wallpaper.seed)
        let angle = gen.range(0, 1)
        return ZStack {
            LinearGradient(colors: [palette[1], palette[2], palette[1], palette[0]],
                           startPoint: angle < 0.5 ? .topLeading : .top,
                           endPoint: angle < 0.5 ? .bottomTrailing : .bottom)
            RadialGradient(colors: [palette[3].opacity(0.30), .clear],
                           center: .init(x: gen.range(0.3, 0.7), y: gen.range(0.25, 0.45)),
                           startRadius: 0, endRadius: size.height * 0.55)
        }
    }

    // MARK: - Ring — one thin luminous breath-ring.

    private func ringStyle(_ size: CGSize) -> some View {
        var gen = SeededGenerator(seed: wallpaper.seed)
        let cy = gen.range(0.38, 0.48)
        let r = size.width * gen.range(0.26, 0.34)
        return ZStack {
            RadialGradient(colors: [palette[1].opacity(0.5), .clear],
                           center: .init(x: 0.5, y: cy),
                           startRadius: 0, endRadius: r * 2.4)
            Circle()
                .stroke(palette[3], lineWidth: size.width * 0.012)
                .frame(width: r * 2, height: r * 2)
                .blur(radius: size.width * 0.004)
                .position(x: size.width * 0.5, y: size.height * cy)
            Circle()
                .stroke(palette[3].opacity(0.4), lineWidth: size.width * 0.03)
                .frame(width: r * 2, height: r * 2)
                .blur(radius: size.width * 0.03)
                .position(x: size.width * 0.5, y: size.height * cy)
        }
    }

    // MARK: - Sands — gentle layered strata, like raked sand.

    private func sandsStyle(_ size: CGSize) -> some View {
        var gen = SeededGenerator(seed: wallpaper.seed)
        var layers: [(baseY: Double, amp: Double, phase: Double, color: Color)] = []
        for i in 0..<6 {
            layers.append((baseY: 0.30 + Double(i) * 0.12,
                           amp: gen.range(0.015, 0.045),
                           phase: gen.range(0, 6.28),
                           color: palette[1 + i % 3]))
        }
        return Canvas { ctx, cs in
            for layer in layers {
                var path = Path()
                let steps = 40
                path.move(to: CGPoint(x: 0, y: cs.height))
                for s in 0...steps {
                    let t = Double(s) / Double(steps)
                    let y = (layer.baseY + layer.amp * sin(t * .pi * 1.7 + layer.phase)) * cs.height
                    path.addLine(to: CGPoint(x: t * cs.width, y: y))
                }
                path.addLine(to: CGPoint(x: cs.width, y: cs.height))
                path.closeSubpath()
                ctx.fill(path, with: .color(layer.color.opacity(0.45)))
            }
        }
        .background(base(size))
        .blur(radius: size.width * 0.008)
    }

    // MARK: - Petals — large translucent circles resting on each other.

    private func petalsStyle(_ size: CGSize) -> some View {
        var gen = SeededGenerator(seed: wallpaper.seed)
        let petals = (0..<4).map { i in
            (x: gen.range(0.2, 0.8), y: gen.range(0.25, 0.7),
             r: gen.range(0.30, 0.52), c: palette[1 + i % 3])
        }
        return ZStack {
            ForEach(Array(petals.enumerated()), id: \.offset) { _, p in
                Circle()
                    .fill(p.c.opacity(0.35))
                    .frame(width: size.width * p.r * 2, height: size.width * p.r * 2)
                    .position(x: size.width * p.x, y: size.height * p.y)
                    .blur(radius: size.width * 0.015)
            }
            RadialGradient(colors: [palette[3].opacity(0.25), .clear],
                           center: .init(x: 0.5, y: 0.3),
                           startRadius: 0, endRadius: size.height * 0.5)
        }
    }

    // MARK: - Lake — a bright horizon line mirrored in still water.

    private func lakeStyle(_ size: CGSize) -> some View {
        var gen = SeededGenerator(seed: wallpaper.seed)
        let horizonY = gen.range(0.52, 0.6)
        return ZStack {
            // Sky, brightening toward the waterline
            LinearGradient(colors: [palette[0], palette[1], palette[2].opacity(0.8), palette[3]],
                           startPoint: .top, endPoint: .init(x: 0.5, y: horizonY))
            // The bright horizon line itself
            Rectangle()
                .fill(palette[3])
                .frame(height: size.height * 0.006)
                .blur(radius: size.width * 0.004)
                .position(x: size.width / 2, y: size.height * horizonY)
            // Still water: the sky, mirrored and darkened
            VStack(spacing: 0) {
                Spacer()
                LinearGradient(colors: [palette[3].opacity(0.7), palette[2].opacity(0.5), palette[1].opacity(0.6), palette[0]],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: size.height * (1 - horizonY))
            }
        }
    }

    // MARK: - Dawn — a soft glow rising from below.

    private func dawnStyle(_ size: CGSize) -> some View {
        var gen = SeededGenerator(seed: wallpaper.seed)
        let cx = gen.range(0.4, 0.6)
        return ZStack {
            RadialGradient(colors: [palette[2].opacity(0.8), palette[1].opacity(0.4), .clear],
                           center: .init(x: cx, y: 1.08),
                           startRadius: 0, endRadius: size.height * 0.85)
            RadialGradient(colors: [palette[3].opacity(0.75), .clear],
                           center: .init(x: cx, y: 1.04),
                           startRadius: 0, endRadius: size.height * 0.42)
        }
    }
}

// MARK: - Xcode Canvas preview
#Preview("Meditative scenes") {
    let cat = WallpaperCatalog()
    return ScrollView(.horizontal) {
        HStack(spacing: 10) {
            ForEach(cat.wallpapers.prefix(12)) { wp in
                WallpaperCanvas(wallpaper: wp)
                    .frame(width: 120, height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding()
    }
    .background(Theme.mist0)
}
