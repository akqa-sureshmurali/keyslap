import AppKit
import Carbon
import IOKit.hidsystem

enum KeyPack: String, CaseIterable, Codable {
    case popChat = "Pop Chat"
    case backAlley = "Back Alley"
    case pocketPress = "Pocket Press"
    case classic = "Classic"

    var directory: String { rawValue.lowercased().replacingOccurrences(of: " ", with: "-") }
    var isSticker: Bool { self == .popChat || self == .backAlley }
}

enum KeyStyle: String, CaseIterable, Codable {
    case sculpted = "Skeuomorph"
    case flat = "Flat"
    case slim = "Slim"
    case round = "Round"
    case outline = "Outline"
}

enum KeySize: String, CaseIterable, Codable {
    case tiny = "Tiny"
    case small = "Small"
    case medium = "Medium"
    case large = "Large"
    case huge = "Extra Large"
    var scale: CGFloat {
        switch self {
        case .tiny: 0.48
        case .small: 0.72
        case .medium: 1
        case .large: 1.32
        case .huge: 1.72
        }
    }
}

enum Motion: String, CaseIterable, Codable {
    case tick = "Tick"
    case boop = "Boop"
    case fade = "Fade"
    case slide = "Slide"
    case none = "None"
}

enum Finish: String, CaseIterable, Codable {
    case aluminium = "Aluminium"
    case space = "Space"
    case agate = "Agate Gray"
    case accent = "Accent Color"
    case white = "White"
    case black = "Black"
    case blue = "Azure Blue"
    case violet = "Violet"
    case pink = "Pink"
    case red = "Red"
    case orange = "Orange"
    case gold = "Gold"
    case lime = "Lime"
    case transparent = "Transparent"
}

enum InputMode: String, CaseIterable, Codable {
    case all = "Show all keystrokes"
    case shortcuts = "Show shortcuts only"
    case modifiers = "Show modifiers only"
}

enum Caption: String, CaseIterable, Codable {
    case english = "English"
    case short = "Abbreviated"
    case symbols = "Symbols Only"
    case german = "Deutsch"
    case french = "Français"
    case spanish = "Español"
    case japanese = "日本語"
}

enum Location: String, CaseIterable, Codable {
    case menu = "Status Bar"
    case dock = "Dock"
    case both = "Status Bar and Dock"
}

enum Position: String, CaseIterable, Codable {
    case topLeft = "Top left"
    case top = "Top center"
    case topRight = "Top right"
    case left = "Center left"
    case center = "Center"
    case right = "Center right"
    case bottomLeft = "Bottom left"
    case bottom = "Bottom center"
    case bottomRight = "Bottom right"

    var index: Int { Self.allCases.firstIndex(of: self)! }
    var arrow: String { ["↖", "↑", "↗", "←", "•", "→", "↙", "↓", "↘"][index] }

    // NSScreen coordinates have a bottom-left origin. Also handle displays left of the primary.
    func frame(size: CGSize, in bounds: CGRect, padding: CGFloat) -> CGRect {
        let factor = min(
            1, max(1, bounds.width - padding * 2) / size.width,
            max(1, bounds.height - padding * 2) / size.height)
        let w = (size.width * factor).rounded(.down)
        let h = (size.height * factor).rounded(.down)
        let x = [bounds.minX + padding, bounds.midX - w / 2, bounds.maxX - padding - w][index % 3]
        let y = [bounds.maxY - padding - h, bounds.midY - h / 2, bounds.minY + padding][index / 3]
        return CGRect(x: x.rounded(), y: y.rounded(), width: w, height: h)
    }
}

enum Spacing: String, CaseIterable, Codable {
    case none = "None"
    case small = "Small"
    case medium = "Medium"
    case large = "Large"
    case huge = "Extra Large"
    var points: CGFloat {
        switch self {
        case .none: 0
        case .small: 12
        case .medium: 32
        case .large: 64
        case .huge: 104
        }
    }
}

struct Placement: Codable, Equatable {
    var enabled = true
    var position = Position.bottom
    var spacing = Spacing.medium
}

struct Shortcut: Codable, Equatable {
    var code: UInt16 = 46
    var modifiers: UInt = NSEvent.ModifierFlags([.control, .option, .command]).rawValue
    var label = "M"
    var flags: NSEvent.ModifierFlags { .init(rawValue: modifiers) }
    var display: String { Key.modifiers(flags).map(\.symbol).joined() + label }
    func matches(_ event: NSEvent) -> Bool {
        code == event.keyCode && event.modifierFlags.intersection([.command, .option, .control, .shift]) == flags
    }
}

struct Preferences: Codable, Equatable {
    var pack: KeyPack? = .popChat
    var selectedPack: KeyPack {
        get { pack ?? .classic }
        set { pack = newValue }
    }

    var style = KeyStyle.sculpted
    var size = KeySize.medium
    var transition = Motion.tick
    var duration = 1.0
    var key = Finish.aluminium
    var modifier = Finish.space
    var escape = Finish.accent
    var border = Finish.agate
    var opacity = 1.0
    var mode = InputMode.all
    var caption = Caption.english
    var location = Location.menu
    var shortcut = Shortcut()
    var displays: [String: Placement] = [:]
    var enabled = false
    var sounds = false
}

indirect enum Key: Hashable {
    case command, option, shift, control, caps, fn, escape
    case special(String, String)
    case character(String)
    case variant(String, Key)

    static let example: [Key] = [.shift, .command, .character("K")]
    static func modifiers(_ flags: NSEvent.ModifierFlags, distinguishSides: Bool = false) -> [Key] {
        let ordered: [(NSEvent.ModifierFlags, Key, String, Int32, Int32)] = [
            (.capsLock, .caps, "", 0, 0),
            (.control, .control, "control-right", NX_DEVICELCTLKEYMASK, NX_DEVICERCTLKEYMASK),
            (.option, .option, "option-right", NX_DEVICELALTKEYMASK, NX_DEVICERALTKEYMASK),
            (.shift, .shift, "shift-right", NX_DEVICELSHIFTKEYMASK, NX_DEVICERSHIFTKEYMASK),
            (.command, .command, "command-right", NX_DEVICELCMDKEYMASK, NX_DEVICERCMDKEYMASK),
        ]
        return ordered.flatMap { flag, key, artwork, leftMask, rightMask -> [Key] in
            guard flags.contains(flag) else { return [] }
            guard distinguishSides, flags.rawValue & UInt(rightMask) != 0 else { return [key] }
            let right = Key.variant(artwork, key)
            return flags.rawValue & UInt(leftMask) != 0 ? [key, right] : [right]
        }
    }

    var symbol: String {
        switch self {
        case .command: "⌘"
        case .option: "⌥"
        case .shift: "⇧"
        case .control: "⌃"
        case .caps: "⇪"
        case .fn: "fn"
        case .escape: "⎋"
        case .special(let mark, _), .character(let mark): mark
        case .variant(_, let key): key.symbol
        }
    }

    func title(_ caption: Caption) -> String? {
        if caption == .symbols { return nil }
        let names: [String]
        switch self {
        case .command: names = ["command", "cmd", "Befehl", "commande", "comando", "コマンド"]
        case .option: names = ["option", "opt", "Wahl", "option", "opción", "オプション"]
        case .shift: names = ["shift", "shift", "Umschalt", "majuscule", "mayús", "シフト"]
        case .control: names = ["control", "ctrl", "Steuerung", "contrôle", "control", "コントロール"]
        case .caps: names = ["caps lock", "caps", "Feststell", "verr. maj.", "bloq mayús", "英数"]
        case .escape: names = ["escape", "esc", "Escape", "échap", "escape", "エスケープ"]
        case .fn: return "function"
        case .special(_, let title): return title
        case .character: return nil
        case .variant(_, let key): return key.title(caption)
        }
        switch caption {
        case .english: return names[0]
        case .short: return names[1]
        case .german: return names[2]
        case .french: return names[3]
        case .spanish: return names[4]
        case .japanese: return names[5]
        case .symbols: return nil
        }
    }

    func finish(_ p: Preferences) -> Finish {
        switch self {
        case .character, .special: p.key
        case .escape: p.escape
        case .variant(_, let key): key.finish(p)
        default: p.modifier
        }
    }

    static let specialKeys: [UInt16: Key] = [
        36: .special("↩", "return"), 48: .special("⇥", "tab"), 49: .special("␣", "space"),
        51: .special("⌫", "delete"), 53: .escape, 71: .special("⌧", "clear"), 76: .special("⌤", "enter"),
        114: .special("?", "help"), 115: .special("↖", "home"), 116: .special("⇞", "page up"),
        117: .special("⌦", "delete"), 119: .special("↘", "end"), 121: .special("⇟", "page down"),
        123: .character("←"), 124: .character("→"), 125: .character("↓"), 126: .character("↑"),
        102: .character("英数"), 104: .character("かな"),
    ]
    static let functionKeys: [UInt16] = [
        122, 120, 99, 118, 96, 97, 98, 100, 101, 109, 103, 111, 105, 107, 113, 106, 64, 79, 80, 90,
    ]

    static func mainKey(code: UInt16, characters: String?) -> Key? {
        if let key = specialKeys[code] { return key }
        if let index = functionKeys.firstIndex(of: code) { return .character("F\(index+1)") }
        guard let char = characters?.first, !char.isWhitespace,
            !char.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) })
        else { return nil }
        return .character(String(char).uppercased())
    }

    static func chord(
        flags: NSEvent.ModifierFlags, main: Key?, mode: InputMode, distinguishSides: Bool = false
    ) -> [Key] {
        var keys = modifiers(flags, distinguishSides: distinguishSides)
        if flags.contains(.function), main == nil { keys.insert(.fn, at: 0) }
        switch mode {
        case .shortcuts:
            guard main != nil, !flags.intersection([.command, .control, .option]).isEmpty else { return [] }
        case .modifiers: return keys
        case .all: break
        }
        if let main { keys.append(main) }
        return keys
    }
}

extension Key {
    private static let numberedPad: [UInt16: String] = [
        82: "0", 83: "1", 84: "2", 85: "3", 86: "4", 87: "5", 88: "6", 89: "7", 91: "8", 92: "9",
    ]
    private static let keypadOperators: [UInt16: (id: String, mark: String)] = [
        65: ("pad-decimal", "."), 67: ("pad-multiply", "*"), 69: ("pad-plus", "+"),
        75: ("pad-divide", "/"), 78: ("pad-minus", "−"), 81: ("pad-equals", "="), 95: ("pad-comma", ","),
    ]
    private static let characterArt: [String: String] = [
        "`": "grave", "~": "tilde", "-": "minus", "_": "underscore", "=": "equals", "+": "plus",
        "[": "left-bracket", "{": "left-brace", "]": "right-bracket", "}": "right-brace",
        "\\": "backslash", "|": "pipe", ";": "semicolon", ":": "colon", "'": "apostrophe", "\"": "double-quote",
        ",": "comma", "<": "less-than", ".": "period", ">": "greater-than", "/": "slash", "?": "question-mark",
        "!": "exclamation", "@": "at", "#": "hash", "$": "dollar", "%": "percent", "^": "caret",
        "&": "ampersand", "*": "asterisk", "(": "left-paren", ")": "right-paren",
        "←": "arrow-left", "↑": "arrow-up", "↓": "arrow-down", "→": "arrow-right",
        "§": "iso-section", "±": "iso-plus-minus", "£": "sterling", "€": "euro", "¥": "yen",
        "かな": "kana", "英数": "eisu", "ろ": "jis-ro", "、": "jis-comma", "。": "jis-period",
        "・": "jis-dot", "「": "jis-open", "」": "jis-close", "ー": "jis-long",
        "´": "acute", "¨": "diaeresis", "Μ": "micro", "µ": "micro",
    ]
    private static let specialArt: [String: String] = [
        "↩": "return", "⇥": "tab", "␣": "space", "⌫": "delete", "⌧": "pad-clear",
        "⌤": "pad-enter", "?": "help", "↖": "home", "↘": "end", "⇞": "page-up",
        "⌦": "forward-delete", "⇟": "page-down",
    ]

    var artworkID: String? {
        switch self {
        case .command: return "command-left"
        case .option: return "option-left"
        case .shift: return "shift-left"
        case .control: return "control-left"
        case .caps: return "caps-lock"
        case .fn: return "fn"
        case .escape: return "escape"
        case .variant(let id, _): return id
        case .special(let mark, _): return Self.specialArt[mark]
        case .character(let mark):
            if mark.count == 1, "ABCDEFGHIJKLMNOPQRSTUVWXYZ".contains(mark) { return "letter-" + mark.lowercased() }
            if mark.count == 1, "0123456789".contains(mark) { return "digit-" + mark }
            if mark.first == "F", let n = Int(mark.dropFirst()), (1...20).contains(n) { return "f\(n)" }
            return Self.characterArt[mark]
        }
    }

    static func displayKey(code: UInt16, characters: String?, keyboardLayout: Int? = nil) -> Key? {
        if let digit = numberedPad[code] { return .variant("pad-" + digit, .character(digit)) }
        if let op = keypadOperators[code] {
            return .variant(op.id, .character(characters?.first.map(String.init) ?? op.mark))
        }
        if keyboardLayout == kKeyboardISO {
            if code == kVK_Return { return .variant("iso-return", .special("↵", "return")) }
            if code == kVK_ISO_Section, characters != "§", characters != "±" {
                return .variant("iso-extra", .character(characters ?? "<>"))
            }
        }
        if keyboardLayout == kKeyboardJIS {
            switch (code, characters) {
            case (UInt16(kVK_JIS_Yen), "¥"), (UInt16(kVK_JIS_Yen), nil): return .character("¥")
            case (UInt16(kVK_JIS_Underscore), _): return .variant("jis-ro", .character(characters ?? "ろ"))
            case (_, "^"): return .variant("jis-caret", .character("^"))
            case (_, "@"): return .variant("jis-at", .character("@"))
            case (_, ":"): return .variant("jis-colon", .character(":"))
            default: break
            }
        }
        return mainKey(code: code, characters: characters)
    }

    private static let mediaArt: [Int32: (id: String, mark: String, label: String)] = [
        NX_KEYTYPE_SOUND_UP: ("volume-up", "◖))", "volume up"),
        NX_KEYTYPE_SOUND_DOWN: ("volume-down", "◖)", "volume down"),
        NX_KEYTYPE_MUTE: ("mute", "◖×", "mute"),
        NX_KEYTYPE_BRIGHTNESS_UP: ("brightness-up", "☀", "brightness up"),
        NX_KEYTYPE_BRIGHTNESS_DOWN: ("brightness-down", "☼", "brightness down"),
        NX_KEYTYPE_ILLUMINATION_UP: ("keyboard-up", "☀", "key light up"),
        NX_KEYTYPE_ILLUMINATION_DOWN: ("keyboard-down", "☼", "key light down"),
        NX_KEYTYPE_PLAY: ("play", "▶", "play / pause"),
        NX_KEYTYPE_NEXT: ("next", "⏭", "next track"),
        NX_KEYTYPE_FAST: ("next", "⏭", "next track"),
        NX_KEYTYPE_PREVIOUS: ("previous", "⏮", "previous track"),
        NX_KEYTYPE_REWIND: ("previous", "⏮", "previous track"),
        NX_KEYTYPE_EJECT: ("eject", "⏏", "eject"),
    ]

    static func mediaKey(_ event: NSEvent) -> Key? {
        guard event.type == .systemDefined, event.subtype.rawValue == NX_SUBTYPE_AUX_CONTROL_BUTTONS,
            (event.data1 >> 8) & 0xff == NX_KEYDOWN,
            let media = mediaArt[Int32((event.data1 >> 16) & 0xffff)]
        else { return nil }
        return .variant(media.id, .special(media.mark, media.label))
    }
}
