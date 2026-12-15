import SwiftUI

extension Color {
    static let keyMint = Color(rgb: 0x67ddbf)
    init(rgb: Int) {
        self.init(
            red: Double((rgb >> 16) & 255) / 255,
            green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
    }
}

extension Finish {
    var colors: [Color] {
        let pair: (Int, Int)
        switch self {
        case .aluminium: pair = (0xffffff, 0xbdbdbf)
        case .space: pair = (0x292929, 0x171717)
        case .agate: pair = (0x696969, 0x494949)
        case .accent: pair = (0x74e4c6, 0x32ba99)
        case .white: pair = (0xffffff, 0xffffff)
        case .black: pair = (0, 0)
        case .blue: pair = (0x617bff, 0x324bd6)
        case .violet: pair = (0x9675ff, 0x6048df)
        case .pink: pair = (0xff7ad4, 0xd12994)
        case .red: pair = (0xff685f, 0xd22d25)
        case .orange: pair = (0xffae62, 0xf16a1b)
        case .gold: pair = (0xffdf6f, 0xf6ad25)
        case .lime: pair = (0xc2e769, 0x79b720)
        case .transparent: return [.clear, .clear]
        }
        return [Color(rgb: pair.0), Color(rgb: pair.1)]
    }

    var ink: Color {
        switch self {
        case .white, .aluminium, .lime, .gold, .accent, .orange: Color(rgb: 0x212121)
        default: .white
        }
    }
    var gradient: LinearGradient { LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom) }
}

extension Key {
    func width(_ p: Preferences) -> CGFloat {
        if p.style == .round || title(p.caption) == nil { return 70 }
        if self == .caps { return 156 }
        if case .special(_, "space") = self { return 186 }
        return 112
    }
}

struct Cap: View {
    let key: Key
    let p: Preferences
    private var finish: Finish { key.finish(p) }
    private var raised: Bool { p.style == .sculpted }
    private var height: CGFloat { p.style == .slim ? 48 : 70 }
    private var depth: CGFloat { raised ? 7 : 0 }
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: p.style == .round ? 35 : 5, style: .continuous)
    }

    var body: some View {
        ZStack(alignment: .top) {
            if raised {
                shape.fill(finish.colors[1])
                    .overlay(
                        shape.fill(
                            LinearGradient(
                                colors: [
                                    .black.opacity(0.26), .black.opacity(0.05),
                                    .black.opacity(0.05), .black.opacity(0.26),
                                ], startPoint: .leading, endPoint: .trailing))
                    )
                    .offset(y: 2)
            }
            shape.fill(finish.gradient)
                .overlay {
                    if p.style == .outline {
                        shape.fill(Color.black.opacity(0.72))
                        shape.strokeBorder(finish.colors[0], lineWidth: 2)
                    } else if raised {
                        shape.strokeBorder(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.21), .white.opacity(0.02),
                                    .black.opacity(0.15),
                                ], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                    }
                }
                .overlay { legend }
                .frame(height: height - depth)
                .compositingGroup()
        }
        .frame(width: key.width(p), height: height, alignment: .top)
        .shadow(color: .black.opacity(raised ? 0.28 : 0.1), radius: raised ? 2 : 1, y: raised ? 2 : 1)
    }

    private var legend: some View {
        ZStack {
            if let title = key.title(p.caption), p.style != .round {
                VStack(alignment: .trailing, spacing: 0) {
                    Text(key.symbol).font(.system(size: p.style == .slim ? 16 : 20, weight: .medium))
                    Spacer(minLength: 0)
                    Text(title).font(.system(size: 16, weight: .medium)).lineLimit(1).minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 8).padding(.vertical, p.style == .slim ? 4 : 6)
            } else {
                Text(verbatim: key.symbol).font(.system(size: p.style == .slim ? 24 : 30, weight: .medium))
                    .lineLimit(1).minimumScaleFactor(0.45).padding(.horizontal, 4)
            }
            if key == .caps {
                Circle().fill(Color.keyMint).frame(width: 9, height: 9)
                    .shadow(color: .keyMint, radius: 5)
                    .padding(p.style == .round ? 12 : 8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .foregroundStyle(p.style == .outline ? .white : finish.ink)
    }
}

struct KeyStrip: View {
    var keys: [Key]
    var p: Preferences
    var pulse: Int = 0
    var limit = CGSize(width: CGFloat.infinity, height: CGFloat.infinity)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    private var sticker: Bool { p.selectedPack.isSticker }
    private var spacing: CGFloat { sticker ? 2 : 10 }
    private var faces: [KeyFace] {
        let angles: [Double] = [-8, 5, 10, -5, 4, 0]
        return keys.enumerated().map { index, key in
            KeyFace(key: key, preferences: p, angle: angles[index % angles.count])
        }
    }

    var natural: CGSize {
        CGSize(
            width: 2 * (sticker ? 19 : 10) + faces.reduce(CGFloat.zero) { $0 + $1.width }
                + CGFloat(max(0, keys.count - 1)) * spacing,
            height: sticker ? 126 : (p.selectedPack == .classic && p.style == .slim ? 68 : 100))
    }
    var scale: CGFloat { min(p.size.scale, limit.width / natural.width, limit.height / natural.height) }
    var size: CGSize { CGSize(width: natural.width * scale, height: natural.height * scale) }

    var body: some View {
        let faces = self.faces
        HStack(spacing: spacing) {
            ForEach(faces.indices, id: \.self) { i in
                faces[i]
                    .phaseAnimator([false, true], trigger: pulse) { content, down in
                        content
                            .scaleEffect(down && motion == .boop ? 1.11 : (down && motion == .tick ? 0.96 : 1))
                            .offset(y: down && motion == .tick ? 4 : (down && motion == .slide ? -9 : 0))
                            .opacity(down && motion == .fade ? 0.35 : 1)
                    } animation: { down in
                        motion == .none
                            ? nil : (down ? .easeOut(duration: 0.065) : .spring(duration: 0.24, bounce: 0.24))
                    }
            }
        }
        .frame(width: natural.width, height: natural.height)
        .background {
            if p.selectedPack == .classic && p.border != .transparent {
                let plate = RoundedRectangle(cornerRadius: p.style == .round ? 46 : 15, style: .continuous)
                plate.fill(p.border.colors[1].opacity(0.96))
                    .overlay(plate.strokeBorder(.white.opacity(0.06), lineWidth: 1))
            }
        }
        .compositingGroup()
        .opacity(p.opacity)
        .opacity(!appeared && motion == .fade ? 0 : 1)
        .scaleEffect(!appeared && motion == .boop ? 0.72 : 1)
        .offset(y: !appeared && motion == .slide ? 26 : (!appeared && motion == .tick ? -5 : 0))
        .onAppear {
            withAnimation(motion == .none ? nil : .spring(duration: 0.21, bounce: motion == .boop ? 0.36 : 0)) {
                appeared = true
            }
        }
        .scaleEffect(scale)
        .frame(width: size.width, height: size.height)
    }

    private var motion: Motion { reduceMotion ? .none : p.transition }
}

struct Backdrop: View {
    let pack: KeyPack

    private var colors: [Color] {
        switch pack {
        case .popChat: [Color(rgb: 0xa5d7ff), Color(rgb: 0x81baff)]
        case .backAlley: [Color(rgb: 0x373642), Color(rgb: 0x25242c)]
        case .pocketPress: [Color(rgb: 0xffdfc4), Color(rgb: 0xffb088)]
        case .classic: [Color(rgb: 0x42444d), Color(rgb: 0x272930)]
        }
    }

    var body: some View {
        RadialGradient(
            colors: colors, center: .center, startRadius: 24, endRadius: 340
        )
        .overlay {
            Canvas { context, size in
                var grid = Path()
                for x in stride(from: 0.5, to: size.width, by: 22) {
                    grid.move(to: CGPoint(x: x, y: 0))
                    grid.addLine(to: CGPoint(x: x, y: size.height))
                }
                for y in stride(from: 0.5, to: size.height, by: 22) {
                    grid.move(to: CGPoint(x: 0, y: y))
                    grid.addLine(to: CGPoint(x: size.width, y: y))
                }
                context.stroke(grid, with: .color(.white.opacity(0.19)), lineWidth: 0.8)
            }
        }
    }
}
