import AppKit

var count = 0
func check(_ value: Bool, _ message: String) {
    precondition(value, message)
    count += 1
}

check(Key.mainKey(code: 0, characters: "a") == .character("A"), "Letter key")
check(Key.mainKey(code: 0, characters: "ä") == .character("Ä"), "Layout-aware label")
check(Key.mainKey(code: 0, characters: "abc") == .character("A"), "One key at a time")
check(Key.mainKey(code: 53, characters: nil) == .escape, "Escape")
check(Key.mainKey(code: 36, characters: "\r") == .special("↩", "return"), "Return")
check(Key.mainKey(code: 123, characters: nil) == .character("←"), "Left arrow")
check(Key.mainKey(code: 0, characters: nil) == nil, "Unknown key")
check(Key.mainKey(code: 0, characters: "\u{1}") == nil, "Control character")
check(Key.displayKey(code: 87, characters: "5")?.artworkID == "pad-5", "Numeric keypad artwork")
check(Key.displayKey(code: 18, characters: "!")?.artworkID == "exclamation", "Shifted symbol artwork")
check(Key.displayKey(code: 104, characters: nil)?.artworkID == "kana", "JIS Kana artwork")
check(Key.displayKey(code: 0, characters: "ä")?.artworkID == nil, "Unlisted legends use the native renderer")
let rightShift = NSEvent.ModifierFlags(rawValue: NSEvent.ModifierFlags.shift.rawValue | 0x04)
check(Key.modifiers(rightShift, distinguishSides: true).first?.artworkID == "shift-right", "Right modifier artwork")
for (index, code) in Key.functionKeys.enumerated() {
    check(Key.mainKey(code: code, characters: nil) == .character("F\(index + 1)"), "Function key")
}
let letter = Key.character("K")
check(Key.chord(flags: [.shift, .command], main: letter, mode: .all) == [.shift, .command, letter], "Order")
check(Key.chord(flags: [.control, .option], main: letter, mode: .modifiers) == [.control, .option], "No letter")
check(Key.chord(flags: [.capsLock], main: letter, mode: .shortcuts).isEmpty, "Caps Lock is not a shortcut")
check(Key.chord(flags: [.shift], main: letter, mode: .shortcuts).isEmpty, "Shifted typing")
check(Key.chord(flags: [.command], main: nil, mode: .shortcuts).isEmpty, "Wait for key")
check(Key.chord(flags: [.command], main: letter, mode: .shortcuts) == [.command, letter], "Shortcut")
check(Key.chord(flags: [.function], main: .character("F1"), mode: .all) == [.character("F1")], "No extra fn")
check(Key.chord(flags: [.function], main: nil, mode: .all) == [.fn], "Standalone fn")
check(Key.command.title(.symbols) == nil, "Symbol-only captions")
check(Key.shift.title(.short) == "shift", "Short caption")
check(Shortcut().display == "⌃⌥⌘M", "Default shortcut")
for screen in [
    CGRect(x: -1920, y: 0, width: 1920, height: 1080), CGRect(x: 0, y: -1100, width: 1728, height: 1072),
] {
    for position in Position.allCases {
        for spacing in Spacing.allCases {
            let frame = position.frame(size: CGSize(width: 334, height: 92), in: screen, padding: spacing.points)
            check(screen.insetBy(dx: spacing.points, dy: spacing.points).contains(frame), "Bounds and margin")
            let wide = position.frame(size: CGSize(width: 2700, height: 92), in: screen, padding: spacing.points)
            check(screen.contains(wide), "Fit extra wide keyboard shortcuts")
        }
    }
    let bottom = Position.bottom.frame(size: CGSize(width: 334, height: 92), in: screen, padding: 32)
    check(bottom.midX == screen.midX && bottom.minY == screen.minY + 32, "Bottom center")
    let top = Position.topRight.frame(size: CGSize(width: 334, height: 92), in: screen, padding: 64)
    check(top.maxX == screen.maxX - 64 && top.maxY == screen.maxY - 64, "Top right")
}
var p = Preferences()
check(!p.enabled, "Start paused")
check(p.selectedPack == .popChat, "Pop Chat for new users")
p.displays["screen"] = Placement(enabled: false, position: .right, spacing: .large)
p.key = .violet
p.opacity = 0.75
let saved = try JSONEncoder().encode(p)
let restored = try JSONDecoder().decode(Preferences.self, from: saved)
check(restored == p, "Round trip persisted preferences")
var legacy = try JSONSerialization.jsonObject(with: saved) as! [String: Any]
legacy.removeValue(forKey: "pack")
let migrated = try JSONDecoder().decode(Preferences.self, from: JSONSerialization.data(withJSONObject: legacy))
check(migrated.selectedPack == .classic, "Existing preferences use Classic")
check(migrated.displays == p.displays && migrated.key == p.key, "Existing customization is preserved")
print("\(count) checks passed")
