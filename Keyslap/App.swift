import AppIntents
import Carbon
import Combine
import SwiftUI

@main
struct KeyslapApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let model = Visualizer.shared
    private var item: NSStatusItem?
    private var window: NSWindow!
    private var subscriptions = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ note: Notification) {
        let menu = NSMenu()
        let root = menu.addItem(withTitle: "Keyslap", action: nil, keyEquivalent: "")
        root.submenu = controls()
        NSApp.mainMenu = menu

        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 552, height: model.windowHeight),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered, defer: false)
        window.title = "Keyslap Settings"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.titlebarSeparatorStyle = .none
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.delegate = self
        model.window = window
        let host = NSHostingView(rootView: SettingsView(app: model))
        host.sizingOptions = []
        window.contentView = host
        window.center()

        model.statusChanged = { [weak self] in self?.updateStatus() }
        model.showSettings = { [weak self] in self?.openSettings() }
        model.$pane.combineLatest(model.$screens).receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.resize() }.store(in: &subscriptions)
        model.start()
        updateStatus()
        let launch = NSAppleEventManager.shared().currentAppleEvent?
            .paramDescriptor(forKeyword: AEKeyword(keyAELaunchedAsLogInItem))
        if launch == nil && !ProcessInfo.processInfo.arguments.contains("-background") {
            openSettings()
        }
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) { model.displaysChanged() }
    func applicationDidBecomeActive(_ notification: Notification) { model.refresh() }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openSettings()
        return true
    }
    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? { controls() }
    func windowDidResignKey(_ notification: Notification) {
        model.recording = false
        model.resetSample()
    }
    func windowDidChangeScreen(_ notification: Notification) { resize() }

    private func resize() {
        guard let window else { return }
        var frame = window.frame
        guard frame.height != model.windowHeight else { return }
        frame.origin.y = frame.maxY - model.windowHeight
        frame.size.height = model.windowHeight
        if let area = window.screen?.visibleFrame { frame.origin.y = max(area.minY, frame.origin.y) }
        window.setFrame(frame, display: true)
    }

    private func updateStatus() {
        let policy: NSApplication.ActivationPolicy = model.settings.location == .menu ? .accessory : .regular
        if NSApp.activationPolicy() != policy { NSApp.setActivationPolicy(policy) }
        if model.settings.location == .dock {
            if let item { NSStatusBar.system.removeStatusItem(item) }
            item = nil
        } else {
            if item == nil {
                item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
                item?.button?.target = self
                item?.button?.action = #selector(statusClick)
                item?.button?.sendAction(on: [.leftMouseDown, .rightMouseDown])
            }
            let image = NSImage(
                systemSymbolName: model.settings.enabled ? "k.square.fill" : "k.square",
                accessibilityDescription: "Keyslap")
            image?.isTemplate = true
            item?.button?.image = image
            item?.button?.toolTip = "Keyslap • \(model.settings.enabled ? "On" : "Off") • Option-click to toggle"
        }
        NSApp.mainMenu?.items.first?.submenu = controls()
    }

    private func controls() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(
            withTitle: model.settings.enabled ? "Pause Keyslap" : "Enable Keyslap",
            action: #selector(toggle), keyEquivalent: "")
        menu.addItem(withTitle: "Preview Keyslap", action: #selector(preview), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Keyslap Settings…", action: #selector(openSettings), keyEquivalent: ",")
        menu.addItem(withTitle: "About Keyslap", action: #selector(about), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Keyslap", action: #selector(quit), keyEquivalent: "q")
        for entry in menu.items where !entry.isSeparatorItem { entry.target = self }
        return menu
    }

    @objc private func statusClick() {
        if NSEvent.modifierFlags.contains(.option) {
            model.toggle()
            return
        }
        guard let item else { return }
        item.menu = controls()
        item.button?.performClick(nil)
        item.menu = nil
    }

    @objc private func toggle() { model.toggle() }
    @objc private func preview() { model.preview() }
    @objc private func quit() { NSApp.terminate(nil) }
    @objc private func about() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(nil)
    }
    @objc private func openSettings() {
        model.refresh()
        NSApp.activate(ignoringOtherApps: true)
        window.deminiaturize(nil)
        window.makeKeyAndOrderFront(nil)
    }
}

struct ToggleKeypress: AppIntent {
    static var title: LocalizedStringResource = "Toggle Keyslap"
    @MainActor func perform() async throws -> some IntentResult {
        Visualizer.shared.toggle()
        return .result()
    }
}

struct SetKeypress: AppIntent {
    static var title: LocalizedStringResource = "Set Keyslap"
    @Parameter(title: "Show Keystrokes") var enabled: Bool
    @MainActor func perform() async throws -> some IntentResult {
        Visualizer.shared.setEnabled(enabled)
        return .result()
    }
}
