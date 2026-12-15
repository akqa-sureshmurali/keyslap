import SwiftUI

struct Setting<Content: View>: View {
    var title: String
    var content: Content
    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    var body: some View {
        HStack(spacing: 16) {
            Text(title).font(.system(size: 13, weight: .medium))
                .frame(width: 150, alignment: .trailing)
            content.frame(width: 270, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 24)
    }
}

struct Selection<Value: CaseIterable & RawRepresentable & Hashable>: View where Value.RawValue == String {
    @Binding var value: Value
    var name: String
    var small = false
    @Environment(\.colorScheme) var scheme
    @State private var highlighted = false

    func label(_ item: Value) -> String {
        if let position = item as? Position { return position.arrow + " " + position.rawValue }
        return item.rawValue
    }
    var body: some View {
        Menu {
            ForEach(Array(Value.allCases), id: \.self) { item in
                if (item as? Finish) != .transparent || name == "Border Color" {
                    Button {
                        value = item
                    } label: {
                        if item == value {
                            Label(label(item), systemImage: "checkmark")
                        } else {
                            Text(label(item))
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 3) {
                Text(label(value)).lineLimit(1).minimumScaleFactor(0.75)
                Spacer(minLength: 0)
                Image(systemName: value is Finish ? "chevron.down" : "chevron.up.chevron.down")
                    .font(.system(size: small ? 9 : 11, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: small ? 20 : 24, height: small ? 20 : 24)
                    .background(
                        Color.keyMint.opacity(highlighted ? 0.75 : 1), in: RoundedRectangle(cornerRadius: 5)
                    )
                    .shadow(color: .black.opacity(0.09), radius: 1, y: 1)
            }
            .font(.system(size: small ? 12 : 13))
            .padding(.leading, 8).padding(.trailing, 2)
            .frame(height: small ? 24 : 28)
            .background(scheme == .dark ? Color(rgb: 0x5b5b5b) : .white, in: RoundedRectangle(cornerRadius: 6))
            .overlay { RoundedRectangle(cornerRadius: 6).strokeBorder(.black.opacity(0.09)) }
            .shadow(color: .black.opacity(0.07), radius: 1, y: 1)
            .contentShape(Rectangle())
        }
        .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden)
        .onHover { highlighted = $0 }
        .accessibilityLabel(name)
        .accessibilityValue(label(value))
    }
}

struct Meter: View {
    let label: String
    @Binding var value: Double
    let bounds: ClosedRange<Double>
    let step: Double
    var display: String
    @Environment(\.colorScheme) var scheme

    func adjust(_ n: Double) {
        let newValue = (n / step).rounded() * step
        value = min(bounds.upperBound, max(bounds.lowerBound, newValue))
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width - 44
            let fraction = (value - bounds.lowerBound) / (bounds.upperBound - bounds.lowerBound)
            ZStack(alignment: .leading) {
                Capsule().fill(.primary.opacity(0.08)).frame(height: 7)
                Text(display).monospacedDigit().font(.system(size: 12, weight: .medium))
                    .frame(width: 44, height: 26)
                    .background(
                        scheme == .dark ? Color(rgb: 0x888888) : .white, in: RoundedRectangle(cornerRadius: 6)
                    )
                    .shadow(color: .black.opacity(0.16), radius: 1.5, y: 1)
                    .offset(x: fraction * width)
            }
            .frame(height: 28)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local).onChanged {
                    adjust(
                        bounds.lowerBound + ($0.location.x - 22) / width * (bounds.upperBound - bounds.lowerBound))
                })
        }
        .frame(height: 28).focusable(interactions: .activate)
        .onKeyPress(.leftArrow) {
            adjust(value - step)
            return .handled
        }
        .onKeyPress(.rightArrow) {
            adjust(value + step)
            return .handled
        }
        .accessibilityElement().accessibilityLabel(label).accessibilityValue(display)
        .accessibilityAdjustableAction { adjust(value + ($0 == .increment ? step : -step)) }
    }
}

struct Swatch: View {
    let finish: Finish
    let symbol: String
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(finish.gradient)
            .overlay {
                if symbol == "border" {
                    RoundedRectangle(cornerRadius: 5).strokeBorder(finish.ink.opacity(0.6), lineWidth: 1).padding(
                        4)
                } else {
                    Text(symbol).font(.system(size: 14, weight: .semibold)).foregroundStyle(finish.ink)
                }
            }
            .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(.primary.opacity(0.13)) }
            .frame(width: 24, height: 24)
            .shadow(color: .black.opacity(0.15), radius: 1, y: 1)
    }
}

struct AppearanceView: View {
    @ObservedObject var app: Visualizer
    @Binding var p: Preferences

    func color(_ name: String, _ value: Binding<Finish>, _ symbol: String) -> some View {
        Setting(name) {
            HStack(spacing: 10) {
                Swatch(finish: value.wrappedValue, symbol: symbol)
                Selection(value: value, name: name)
            }
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Key styles").font(.system(size: 15, weight: .bold))
                Spacer()
            }
            .padding(.horizontal, 18)
            HStack(spacing: 8) {
                ForEach(KeyPack.allCases, id: \.self) { pack in
                    packButton(pack)
                }
            }
            .padding(.horizontal, 18)
            Divider().padding(.horizontal, 18).padding(.vertical, 5)
            if p.selectedPack == .classic {
                Setting("Key Shape") { Selection(value: $p.style, name: "Key Shape") }
            }
            Setting("Size") { Selection(value: $p.size, name: "Size") }
            Setting("Transition") { Selection(value: $p.transition, name: "Transition") }
            Setting("Display Duration") {
                HStack(spacing: 8) {
                    Image(systemName: "tortoise.fill").frame(width: 26)
                    Meter(
                        label: "Display Duration", value: $p.duration, bounds: 0.2...4, step: 0.1,
                        display: String(format: "%.1fs", p.duration))
                    Image(systemName: "hare.fill").frame(width: 26)
                }
            }
            if p.selectedPack == .classic {
                Divider().padding(.horizontal, 18).padding(.vertical, 5)
                color("Key Color", $p.key, "A")
                color("Modifier Color", $p.modifier, "⌘")
                color("Escape Color", $p.escape, "⎋")
                color("Border Color", $p.border, "border")
            }
            Setting("Opacity") {
                HStack(spacing: 10) {
                    Image(systemName: "circle.lefthalf.filled").font(.system(size: 19)).frame(width: 24)
                    Meter(
                        label: "Opacity", value: $p.opacity, bounds: 0.1...1, step: 0.05,
                        display: "\(Int((p.opacity*100).rounded()))%")
                }
            }
        }
        .padding(.vertical, 17)
        .onChange(of: p.transition) { app.pulse += 1 }
        .onChange(of: p.escape) {
            app.sample = [.escape, .command, .character("A")]
            app.pulse += 1
        }
    }

    private func packButton(_ pack: KeyPack) -> some View {
        let selected = pack == p.selectedPack
        let frame = RoundedRectangle(cornerRadius: 12)
        return Button {
            p.selectedPack = pack
            app.pulse += 1
        } label: {
            VStack(spacing: 3) {
                if let image = Artwork.key("letter-k", in: pack) {
                    Image(nsImage: image).resizable().scaledToFit()
                        .frame(width: pack.isSticker ? 60 : 40, height: pack.isSticker ? 58 : 38)
                        .rotationEffect(.degrees(pack.isSticker ? -8 : 0))
                        .shadow(color: .black.opacity(0.22), radius: 1, y: 2)
                        .frame(height: 49)
                        .accessibilityHidden(true)
                }
                Text(pack.rawValue).font(.system(size: 12, weight: selected ? .bold : .medium))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 79)
            .background {
                frame.fill(.primary.opacity(selected ? 0.09 : 0.035))
            }
            .overlay(alignment: .topTrailing) {
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13, weight: .medium))
                        .padding(7)
                        .accessibilityHidden(true)
                }
            }
            .overlay { frame.strokeBorder(.primary.opacity(selected ? 0.78 : 0.14), lineWidth: selected ? 1.5 : 1) }
            .contentShape(frame)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
