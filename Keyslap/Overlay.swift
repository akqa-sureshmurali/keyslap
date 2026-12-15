import SwiftUI

extension NSScreen {
    var stableID: String {
        guard let number = deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber,
            let uuid = CGDisplayCreateUUIDFromDisplayID(number.uint32Value)?.takeRetainedValue()
        else { return localizedName }
        return CFUUIDCreateString(nil, uuid) as String
    }
}

private struct OverlayContent: View {
    var strip: KeyStrip?
    var body: some View {
        if let strip { strip }
    }
}

private final class KeyPanel: NSPanel {
    let host = NSHostingView(rootView: OverlayContent())
    init() {
        super.init(
            contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false)
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        hidesOnDeactivate = false
        ignoresMouseEvents = true
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .stationary]
        host.sizingOptions = []
        contentView = host
    }
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class Overlay {
    private var panels: [String: KeyPanel] = [:]
    private var pulse = 0
    private var hideTask: DispatchWorkItem?

    func show(_ keys: [Key], preferences p: Preferences) {
        hideTask?.cancel()
        pulse += 1
        for screen in NSScreen.screens {
            let id = screen.stableID
            let placement = p.displays[id] ?? Placement()
            guard placement.enabled else {
                panels[id]?.orderOut(nil)
                continue
            }
            let panel = panels[id] ?? KeyPanel()
            panels[id] = panel
            let padding = placement.spacing.points
            let area = screen.visibleFrame
            let strip = KeyStrip(
                keys: keys, p: p, pulse: pulse,
                limit: area.insetBy(dx: padding, dy: padding).size)
            let frame = placement.position.frame(size: strip.size, in: area, padding: padding)
            panel.host.rootView = OverlayContent(strip: strip)
            panel.setFrame(frame, display: true)
            panel.alphaValue = 1
            panel.orderFrontRegardless()
        }
        let token = pulse
        let task = DispatchWorkItem { [weak self] in
            guard let self, self.pulse == token else { return }
            NSAnimationContext.runAnimationGroup { context in
                context.duration =
                    (p.transition == .none || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion) ? 0 : 0.15
                for panel in self.panels.values { panel.animator().alphaValue = 0 }
            } completionHandler: { [weak self] in
                guard let self, self.pulse == token else { return }
                self.clear()
            }
        }
        hideTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + p.duration, execute: task)
    }

    func clear() {
        hideTask?.cancel()
        pulse += 1
        for panel in panels.values {
            panel.orderOut(nil)
            panel.host.rootView = OverlayContent()
        }
    }
    func reset() {
        clear()
        panels.removeAll()
    }
}
