import SwiftUI

struct SettingsView: View {
    @ObservedObject var app: Visualizer
    @Environment(\.colorScheme) var scheme

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 5) {
                Group {
                    if let wordmark = Artwork.wordmark {
                        Image(nsImage: wordmark).resizable().scaledToFit()
                    } else {
                        Text("Keyslap").font(.system(.headline, design: .rounded).weight(.heavy))
                    }
                }
                .frame(height: 35)
                .accessibilityLabel("Keyslap")
                HStack(spacing: 6) {
                    ForEach(Pane.allCases, id: \.self) { tab in
                        let selected = tab == app.pane
                        Button {
                            app.recording = false
                            app.pane = tab
                            app.resetSample()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: tab.icon).font(.system(size: 13))
                                Text(tab.rawValue).font(.system(size: 12, weight: .semibold))
                            }
                            .padding(.horizontal, 14).frame(height: 30)
                            .foregroundStyle(selected ? Color(rgb: 0x19171d) : .primary.opacity(0.78))
                            .background(
                                selected ? Color(rgb: 0xffe64b) : .clear, in: Capsule()
                            )
                            .contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
            .frame(height: 83, alignment: .top)
            .frame(maxWidth: .infinity)
            .background(scheme == .dark ? Color(rgb: 0x333333) : Color(rgb: 0xfafafa))

            ZStack {
                Backdrop(pack: app.pane == .displays ? .classic : app.settings.selectedPack)
                if app.pane == .displays {
                    MonitorMap(app: app)
                } else {
                    Button {
                        app.preview()
                    } label: {
                        KeyStrip(
                            keys: app.sample, p: app.settings, pulse: app.pulse,
                            limit: CGSize(width: 485, height: max(72, app.previewHeight - 38))
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain).help("Click to preview on your displays")
                    .accessibilityLabel("Preview Keyslap on your displays")
                    .overlay(alignment: .bottomLeading) {
                        if app.pane == .appearance {
                            Label("Type to try · Click to preview on your displays", systemImage: "keyboard")
                                .font(.system(size: 10, weight: .semibold))
                                .padding(.horizontal, 9).padding(.vertical, 5)
                                .foregroundStyle(.white)
                                .background(.black.opacity(0.73), in: Capsule())
                                .padding(12)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
            .frame(height: app.previewHeight)
            .overlay(alignment: .bottom) { Divider() }
            if app.pane == .general {
                ScrollView { GeneralView(app: app) }.scrollBounceBehavior(.basedOnSize)
            } else if app.pane == .appearance {
                ScrollView { AppearanceView(app: app, p: $app.settings) }.scrollBounceBehavior(.basedOnSize)
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(app.screens, id: \.stableID) { screen in
                            DisplayRow(app: app, screen: screen)
                        }
                    }.padding(20)
                }.scrollBounceBehavior(.basedOnSize)
            }
            Spacer(minLength: 0)
        }
        .tint(.keyMint)
        .frame(width: 552, height: app.windowHeight, alignment: .top)
        .background(scheme == .dark ? Color(rgb: 0x242424) : Color(rgb: 0xf6f6f6))
        .ignoresSafeArea()
    }
}

extension Visualizer {
    var previewHeight: CGFloat {
        switch pane {
        case .appearance: return min(225, max(136, availableHeight * 0.29))
        case .general: return min(238, max(108, availableHeight - 83 - 420))
        case .displays: return min(310, availableHeight * 0.45)
        }
    }
    var availableHeight: CGFloat {
        min(840, (window?.screen ?? NSScreen.main)?.visibleFrame.height ?? 840)
    }
    var windowHeight: CGFloat {
        let body: CGFloat
        switch pane {
        case .general: body = 434
        case .appearance: body = 370
        case .displays: body = max(260, CGFloat(screens.count) * 88 + 32)
        }
        return min(availableHeight, 83 + previewHeight + body)
    }
}

struct GeneralView: View {
    @ObservedObject var app: Visualizer
    @State private var help = false
    var body: some View {
        VStack(spacing: 8) {
            Setting("Input Monitoring") {
                HStack(spacing: 6) {
                    Image(systemName: app.granted ? "checkmark.seal.fill" : "lock.fill")
                        .foregroundStyle(Color.keyMint).font(.system(size: 17))
                    Text(app.granted ? "Access granted" : "Access required").fontWeight(.medium)
                }
            }
            Setting("") {
                Text(
                    app.message.isEmpty
                        ? "Keyslap needs permission to display keys you press in other apps." : app.message
                )
                .font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Setting("") {
                HStack {
                    if app.granted {
                        Toggle(
                            "Show keystrokes",
                            isOn: Binding(get: { app.settings.enabled }, set: { app.setEnabled($0) })
                        )
                        .toggleStyle(.switch).controlSize(.small)
                    } else {
                        Button("System Settings…") { app.requestAccess() }
                    }
                    Button {
                        help.toggle()
                    } label: {
                        Image(systemName: "questionmark.circle.fill").font(.system(size: 17))
                    }.buttonStyle(.plain).foregroundStyle(.secondary)
                        .accessibilityLabel("About Input Monitoring")
                        .popover(isPresented: $help) {
                            Text(
                                "Enable Keyslap under Privacy & Security → Input Monitoring, then turn on Show keystrokes. Keyslap runs offline and keeps no typing history. Pause it before typing sensitive information, as some fields do not enable macOS Secure Input."
                            )
                            .fixedSize(horizontal: false, vertical: true).frame(width: 260).padding()
                        }
                }.frame(height: 26)
            }
            Divider().padding(.vertical, 7).padding(.horizontal, 16)
            Setting("Display Mode") { Selection(value: $app.settings.mode, name: "Display Mode") }
            if app.settings.selectedPack == .classic {
                Setting("Key Captions") { Selection(value: $app.settings.caption, name: "Key Captions") }
            }
            Divider().padding(.vertical, 7).padding(.horizontal, 16)
            Setting("Show App in") { Selection(value: $app.settings.location, name: "Show App in") }
            Setting("Autostart") {
                Toggle("Launch app on login", isOn: Binding(get: { app.login }, set: app.setLogin))
                    .toggleStyle(.checkbox).font(.system(size: 11))
            }
            Setting("Sound Effects") {
                Toggle("Play a sound when toggling Keyslap", isOn: $app.settings.sounds)
                    .toggleStyle(.checkbox).font(.system(size: 11))
            }
            Divider().padding(.vertical, 7).padding(.horizontal, 16)
            Setting("Hot Key") {
                Button {
                    app.shortcutError = ""
                    app.recording.toggle()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 9).fill(.primary.opacity(0.10))
                        if app.recording {
                            Text("Press shortcut • Esc to cancel").font(.system(size: 12))
                        } else {
                            let shortcut = app.settings.shortcut
                            let keys = Key.modifiers(shortcut.flags) + [Key.character(shortcut.label)]
                            shortcutStrip(keys: keys)
                        }
                    }.frame(width: 270, height: 56)
                }.buttonStyle(.plain).help("Click to record a new shortcut")
                    .accessibilityLabel("Record shortcut, currently \(app.settings.shortcut.display)")
            }
            Setting("") {
                Text(
                    app.shortcutError.isEmpty
                        ? "\(app.settings.shortcut.display) turns Keyslap on or off." : app.shortcutError
                )
                .font(.system(size: 11)).foregroundStyle(.secondary)
            }
        }
        .padding(.top, 21).padding(.bottom, 15)
    }

    private func shortcutStrip(keys: [Key]) -> some View {
        var style = Preferences()
        style.selectedPack = .classic
        style.key = .space
        style.border = .transparent
        style.caption = .short
        style.size = .small
        return KeyStrip(keys: keys, p: style, limit: CGSize(width: 264, height: 56))
    }
}

struct MonitorMap: View {
    @ObservedObject var app: Visualizer

    var body: some View {
        GeometryReader { geo in
            let union = app.screens.reduce(CGRect.null) { $0.union($1.frame) }
            let scale = min(
                (geo.size.width - 50) / max(1, union.width), (geo.size.height - 38) / max(1, union.height))
            ForEach(app.screens, id: \.stableID) { screen in
                let frame = screen.frame
                let config = app.settings.displays[screen.stableID] ?? Placement()
                let w = frame.width * scale - 2
                let h = frame.height * scale - 2
                ZStack {
                    Color.white.opacity(0.18)
                    VStack {
                        Rectangle().fill(.white.opacity(0.16)).frame(height: 9)
                            .overlay {
                                if screen.safeAreaInsets.top > 0 {
                                    RoundedRectangle(cornerRadius: 2).fill(.black.opacity(0.28)).frame(
                                        width: w * 0.12)
                                }
                            }
                        Spacer()
                    }
                    ForEach(Position.allCases, id: \.self) { pos in
                        let selected = config.enabled && pos == config.position
                        Button {
                            app.settings.displays[screen.stableID, default: Placement()].position = pos
                            app.settings.displays[screen.stableID, default: Placement()].enabled = true
                            app.preview()
                        } label: {
                            if pos == .center {
                                VStack(spacing: 2) {
                                    Text(screen.localizedName).lineLimit(1).minimumScaleFactor(0.6)
                                    Text(verbatim: "\(Int(frame.width))×\(Int(frame.height))")
                                }
                                .font(.system(size: max(8, min(11, w / 30)), weight: .semibold))
                                .foregroundStyle(selected ? Color.keyMint : Color.white)
                                .frame(width: w * 0.49)
                            } else {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(selected ? Color.keyMint : .white.opacity(0.32))
                                    .frame(width: w * 0.13, height: h * 0.068)
                                    .shadow(color: selected ? Color.keyMint.opacity(0.5) : .clear, radius: 4)
                                    .frame(width: w * 0.2, height: h * 0.2).contentShape(Rectangle())
                            }
                        }.buttonStyle(.plain)
                            .help("\(screen.localizedName) • \(pos.rawValue)")
                            .accessibilityLabel("\(screen.localizedName) \(pos.rawValue)")
                            .position(
                                x: w * [0.12, 0.5, 0.88][pos.index % 3], y: h * [0.16, 0.52, 0.88][pos.index / 3])
                    }
                }
                .frame(width: w, height: h)
                .background(Color.black.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 3))
                .shadow(color: .black.opacity(0.4), radius: 4, y: 3)
                .position(
                    x: geo.size.width / 2 + (frame.midX - union.midX) * scale,
                    y: geo.size.height / 2 - (frame.midY - union.midY) * scale)
            }
        }
    }
}

struct DisplayRow: View {
    @ObservedObject var app: Visualizer
    var screen: NSScreen
    var body: some View {
        let config = Binding(
            get: { app.settings.displays[screen.stableID] ?? Placement() },
            set: {
                app.settings.displays[screen.stableID] = $0
                app.preview()
            })
        HStack(spacing: 9) {
            Toggle(screen.localizedName, isOn: config.enabled).toggleStyle(.checkbox)
                .font(.system(size: 12, weight: .medium)).lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            VStack(spacing: 4) {
                Selection(value: config.position, name: "Position", small: true)
                Text("Position").font(.system(size: 10)).foregroundStyle(.secondary)
            }.frame(width: 151)
            VStack(spacing: 4) {
                Selection(value: config.spacing, name: "Spacing", small: true)
                Text("Spacing").font(.system(size: 10)).foregroundStyle(.secondary)
            }.frame(width: 136)
        }
        .padding(14)
        .background(.primary.opacity(0.048), in: RoundedRectangle(cornerRadius: 8))
        .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(.primary.opacity(0.08)) }
    }
}
