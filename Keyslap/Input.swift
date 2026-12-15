import AppKit
import Carbon

// Listen only while the user has enabled the visualizer. Never intercept or post events.
final class InputListener {
    // AppKit translates auxiliary hardware controls from CGEvent's system event type.
    private static let systemDefinedMask: CGEventMask = 1 << 14
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    var onKey: ((NSEvent) -> Void)?
    var running: Bool { tap != nil }

    func start() -> Bool {
        if running { return true }
        let mask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.flagsChanged.rawValue)
            | Self.systemDefinedMask
        guard
            let tap = CGEvent.tapCreate(
                tap: .cgSessionEventTap, place: .tailAppendEventTap,
                options: .listenOnly, eventsOfInterest: CGEventMask(mask),
                callback: { _, kind, event, raw in
                    guard let raw else { return nil }
                    let listener = Unmanaged<InputListener>.fromOpaque(raw).takeUnretainedValue()
                    if kind == .tapDisabledByTimeout, let tap = listener.tap {
                        CGEvent.tapEnable(tap: tap, enable: true)
                    } else if !IsSecureEventInputEnabled(), let key = NSEvent(cgEvent: event) {
                        listener.onKey?(key)
                    }
                    return nil
                }, userInfo: Unmanaged.passUnretained(self).toOpaque())
        else { return false }
        self.tap = tap
        source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        return true
    }

    func stop() {
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let tap { CFMachPortInvalidate(tap) }
        tap = nil
        source = nil
    }
    deinit { stop() }
}

// A registered shortcut can resume the visualizer without listening to other keys.
final class ToggleShortcut {
    var action: (() -> Void)?
    private var handler: EventHandlerRef?
    private var reference: EventHotKeyRef?
    private var current: Shortcut?

    init() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, context in
                guard let context, let event else { return OSStatus(eventNotHandledErr) }
                var id = EventHotKeyID()
                guard
                    GetEventParameter(
                        event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                        nil, MemoryLayout<EventHotKeyID>.size, nil, &id) == noErr,
                    id.signature == 0x4B50_5253
                else { return OSStatus(eventNotHandledErr) }
                Unmanaged<ToggleShortcut>.fromOpaque(context).takeUnretainedValue().action?()
                return noErr
            }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), &handler)
    }

    func register(_ shortcut: Shortcut) -> Bool {
        if current == shortcut { return true }
        var mods = 0
        if shortcut.flags.contains(.command) { mods |= cmdKey }
        if shortcut.flags.contains(.option) { mods |= optionKey }
        if shortcut.flags.contains(.shift) { mods |= shiftKey }
        if shortcut.flags.contains(.control) { mods |= controlKey }
        var next: EventHotKeyRef?
        let result = RegisterEventHotKey(
            UInt32(shortcut.code), UInt32(mods), EventHotKeyID(signature: 0x4B50_5253, id: 1),
            GetApplicationEventTarget(), 0, &next)
        guard result == noErr else { return false }
        if let reference { UnregisterEventHotKey(reference) }
        reference = next
        current = shortcut
        return true
    }

    deinit {
        if let reference { UnregisterEventHotKey(reference) }
        if let handler { RemoveEventHandler(handler) }
    }
}
