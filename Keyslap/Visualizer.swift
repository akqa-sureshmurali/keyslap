import Carbon
import IOKit.hidsystem
import ServiceManagement
import SwiftUI

enum Pane: String, CaseIterable {
    case general = "General"
    case appearance = "Appearance"
    case displays = "Displays"
    var icon: String {
        switch self {
        case .general: "gearshape"
        case .appearance: "keyboard"
        case .displays: "display.2"
        }
    }
}

final class Visualizer: ObservableObject {
    static let shared = Visualizer()
    @Published var settings: Preferences {
        didSet {
            if let data = try? JSONEncoder().encode(settings) {
                UserDefaults.standard.set(data, forKey: "preferences")
            }
            if settings.location != oldValue.location || settings.enabled != oldValue.enabled {
                statusChanged?()
            }
        }
    }
    @Published var pane = Pane.appearance
    @Published var sample: [Key] = Key.example
    @Published var pulse = 0
    @Published var granted = CGPreflightListenEventAccess()
    @Published var recording = false {
        didSet {
            if !recording {
                shortcutError =
                    hotKey.register(settings.shortcut) ? "" : "Shortcut unavailable. Click to change it."
            }
        }
    }
    @Published var message = ""
    @Published var shortcutError = ""
    @Published var login = SMAppService.mainApp.status == .enabled
    @Published var screens = NSScreen.screens
    var statusChanged: (() -> Void)?
    var showSettings: (() -> Void)?
    weak var window: NSWindow?
    private let listener = InputListener()
    private let hotKey = ToggleShortcut()
    private let overlay = Overlay()
    private var local: Any?
    private var sampleReset: DispatchWorkItem?
    private var lastFlags = NSEvent.ModifierFlags()
    private var permissionTimer: Timer?

    init() {
        settings =
            UserDefaults.standard.data(forKey: "preferences")
            .flatMap { try? JSONDecoder().decode(Preferences.self, from: $0) } ?? Preferences()
    }

    func start() {
        listener.onKey = { [weak self] event in
            self?.handle(event, global: true)
        }
        hotKey.action = { [weak self] in
            guard let self else { return }
            if self.recording {
                self.recording = false
                return
            }
            self.toggle()
        }
        if !hotKey.register(settings.shortcut) { shortcutError = "Shortcut unavailable. Click to change it." }
        local = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged, .systemDefined]) { [weak self] event in
            guard let self, self.window?.isKeyWindow == true else { return event }
            if self.recording {
                if event.type == .keyDown { self.record(event) }
                return nil
            }
            if !self.listener.running { self.handle(event, global: false) }
            return event
        }
        if settings.enabled { setEnabled(true, reveal: false) }
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, self.settings.enabled || self.window?.isVisible == true else { return }
            self.refresh()
        }
    }

    func refresh() {
        let allowed = CGPreflightListenEventAccess()
        if granted != allowed {
            granted = allowed
            message = ""
            if !allowed { setEnabled(false) }
        }
        if window?.isVisible == true && pane == .general {
            let auto = SMAppService.mainApp.status == .enabled
            if login != auto { login = auto }
        }
    }

    func toggle() { setEnabled(!settings.enabled) }

    func setEnabled(_ enable: Bool, reveal: Bool = true) {
        message = ""
        lastFlags = []
        granted = CGPreflightListenEventAccess()
        if enable && granted && listener.start() {
            settings.enabled = true
        } else {
            listener.stop()
            overlay.clear()
            resetSample()
            settings.enabled = false
            if enable {
                if granted { message = "Quit and reopen Keyslap to apply the permission." }
                if reveal {
                    pane = .general
                    showSettings?()
                }
            }
        }
        if settings.sounds { NSSound(named: settings.enabled ? "Pop" : "Tink")?.play() }
    }

    func requestAccess() {
        if !CGPreflightListenEventAccess() { _ = CGRequestListenEventAccess() }
        refresh()
        if !granted,
            let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")
        {
            NSWorkspace.shared.open(url)
        }
    }

    func setLogin(_ enable: Bool) {
        do {
            if enable { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            if SMAppService.mainApp.status == .requiresApproval {
                SMAppService.openSystemSettingsLoginItems()
            }
            refresh()
        } catch {
            let alert = NSAlert(error: error)
            alert.informativeText = "Check Login Items in System Settings. \(error.localizedDescription)"
            alert.runModal()
        }
    }

    func displaysChanged() {
        overlay.reset()
        screens = NSScreen.screens
    }

    func preview() {
        pulse += 1
        overlay.show(sample, preferences: settings)
    }

    private func record(_ event: NSEvent) {
        if event.keyCode == 53 {
            recording = false
            return
        }
        let flags = event.modifierFlags.intersection([.command, .control, .option, .shift])
        guard !flags.intersection([.command, .control, .option]).isEmpty,
            let key = Key.mainKey(code: event.keyCode, characters: event.characters(byApplyingModifiers: []))
        else {
            shortcutError = "Include ⌘, ⌥ or ⌃ with your key."
            return
        }
        let shortcut = Shortcut(code: event.keyCode, modifiers: flags.rawValue, label: key.symbol)
        guard hotKey.register(shortcut) else {
            shortcutError = "Already in use. Try another shortcut."
            return
        }
        settings.shortcut = shortcut
        shortcutError = ""
        recording = false
    }

    private func handle(_ event: NSEvent, global: Bool) {
        guard !recording, !IsSecureEventInputEnabled() else { return }
        let flags = event.modifierFlags
        var main: Key?
        switch event.type {
        case .flagsChanged:
            let sides = UInt(
                NX_DEVICELCMDKEYMASK | NX_DEVICERCMDKEYMASK | NX_DEVICELSHIFTKEYMASK | NX_DEVICERSHIFTKEYMASK
                    | NX_DEVICELALTKEYMASK | NX_DEVICERALTKEYMASK | NX_DEVICELCTLKEYMASK | NX_DEVICERCTLKEYMASK)
            let current = flags.intersection([.command, .option, .shift, .control, .capsLock, .function,
                                              NSEvent.ModifierFlags(rawValue: sides)])
            let added = current.subtracting(lastFlags)
            lastFlags = current
            guard !added.isEmpty else { return }
        case .systemDefined:
            guard let key = Key.mediaKey(event) else { return }
            main = key
        case .keyDown:
            let shortcut = !flags.intersection([.command, .control]).isEmpty
            let characters = shortcut ? event.characters(byApplyingModifiers: []) : event.characters
            let keyboardType = event.cgEvent?.getIntegerValueField(.keyboardEventKeyboardType)
            let layout = keyboardType.map { Int(KBGetLayoutType(Int16(truncatingIfNeeded: $0))) }
            guard !settings.shortcut.matches(event),
                let key = Key.displayKey(code: event.keyCode, characters: characters, keyboardLayout: layout)
            else { return }
            main = key
        default:
            return
        }
        let keys = Key.chord(flags: flags, main: main, mode: settings.mode, distinguishSides: true)
        guard !keys.isEmpty else { return }
        if window?.isKeyWindow == true {
            sampleReset?.cancel()
            sample = keys
            pulse += 1
            let reset = DispatchWorkItem { [weak self] in self?.resetSample() }
            sampleReset = reset
            DispatchQueue.main.asyncAfter(deadline: .now() + settings.duration, execute: reset)
        }
        if global && settings.enabled { overlay.show(keys, preferences: settings) }
    }

    func resetSample() {
        sampleReset?.cancel()
        sample = pane == .general ? [.caps, .command, .character("A")] : Key.example
    }
}
