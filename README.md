# Keyslap

A native macOS 14+ menu bar app that shows your keys and shortcuts during demos, tutorials, and screen recordings.

## Try it

1. Open **Keyslap.app** and choose **Pop Chat**, **Back Alley**, **Pocket Press**, or **Classic** in **Appearance**. Type in the preview or click it to see the overlay on your enabled displays.
2. To visualize keys outside Keyslap, choose **General → System Settings…**. Under **Privacy & Security → Input Monitoring**, allow Keyslap. Quit and reopen it if macOS requests a restart.
3. Turn on **Show keystrokes** in General. To pause or resume, press **Control–Option–Command–M**, Option-click the menu bar icon, or use the app menu. Click **Hot Key** in General to change the shortcut. Escape cancels recording.
4. In **Displays**, click a position on a monitor or use its menus to adjust position and edge spacing. Disable any screen that should stay clear. When presenting, share the full display so that the floating panel appears in the recording.

**Show shortcuts only** requires Command, Control or Option and another key. **Show modifiers only** shows modifier keys without the letter. The **Toggle Keyslap** and **Set Keyslap** actions are included for Apple Shortcuts.

Pop Chat is the default for new installs. Settings from the earlier Keypress build open in Classic, with the saved shapes, captions, and colors. All four packs share size, motion, duration, and opacity controls.

## Privacy

The visualizer starts paused on first launch and remembers your settings. It uses a listen-only event tap while enabled, ignores input while macOS Secure Input is active, and keeps no keystroke history. Keyslap stores the chosen hot key, appearance and other preferences locally. It has no network client or analytics.

Pause before typing sensitive information. A field can hide its characters without enabling Secure Input. While paused, typing in the focused settings window still tests the local preview.

## Build

Use Xcode 16 or later with the macOS SDK. Open `Keyslap.xcodeproj` or run `make build` to build, copy and verify the locally signed app in this directory. Run `make test` for model checks. Run `make icon` to regenerate the included icon from `Scripts/Icon.swift`.

The local build uses ad hoc signing. Rebuilding or moving the app can require granting Input Monitoring again. For a distributed release, use a stable Developer ID signature and notarize the app.

## Artwork

The four packs include 178 Mac keys and legend variants each. Open `KeyReview/index.html` to compare them or browse the [editable VectorCraft files and corresponding SVGs](KeyReview/assets). The app reads the SVGs from the bundle. Export a revised SVG in place and rebuild to preview changes in the app.
