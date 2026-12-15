# Keyslap for Mac · design review

Open [the library](http://127.0.0.1:8765/) on this Mac. If the server has stopped, double-click Start.command or run `python3 serve.py` from this directory. You can also open index.html directly for an offline review. Keep the site, assets and fonts folders together.

## Review

- Browse **Pop Chat**, **Back Alley**, **Pocket Press** and **Classic**. Classic is the existing Mac app's sculpted key style, redrawn in vector format. Shuffle the sample shortcut with the button in the banner.
- Press / to search by name, symbol or key ID. Use **Compare** to line up all four versions of each result. Choose a background to check the silhouette.
- Open a key and click the artwork to enlarge it. Use the left and right arrows to step through the filtered list outside the note field. Press Escape to close.
- Type an edit request to flag just that key and style. Switching styles keeps each note separate. Unflagging a key keeps its draft excluded from export.
- **Export review** downloads Keyslap-review.md with all flagged designs, comments and relative filenames, including flags outside the current filter. Send that file back with your edits. Flags and notes live in this browser on this address only. Switching browsers, using a file URL or clearing site data may give you a different or empty review. Export before moving between them.

## Scope

Each pack includes 178 Mac keys and legend variants. This includes 26 letters, 10 digits, 11 modifiers, 15 navigation and editing keys, 32 symbols, F1–F20, 19 keypad entries, 23 system controls and 22 international variants. This is a combined catalog across layouts and keyboard generations. Some Mac functions share physical keys. Left and right modifiers have independent files even when their marks match. The international set includes ISO and Japanese JIS variants.

## Editing the files

Each design has a VectorCraft document and an SVG with the same base filename under assets. Legends are editable outlines. Preview tilt and display shadows are applied by the library. The expanded inspector shows the unrotated file.

Open a .vectorcraft file in VectorCraft, save your changes, and export an SVG beside it under the matching name. Reload the review to see the change. For instance, run this from the review folder after editing the Pop Chat K.

```sh
vectorcraft-cli --safe-mode convert assets/pop-chat/letter-k.vectorcraft assets/pop-chat/letter-k.svg
```

Use the files in assets when editing in place. The buttons in the inspector download separate copies. Rebuild Keyslap from the parent folder to bundle the updated SVGs.
