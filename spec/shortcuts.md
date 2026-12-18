# Keyboard shortcuts

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

These rules define how an SDK writes, reads, compares and shows keyboard shortcuts, so a shortcut written once means the same keys on every platform and every SDK. The shortcuts an app offers by default, and how they are presented, are in the guidelines ([Accessibility](../docs/en/accessibility.md)).

## Keys and chords

A **chord** is one key pressed with modifiers. It has a `key` and five booleans: `primary`, `control`, `shift`, `alt` and `meta`. A **shortcut** is a non-empty sequence of chords pressed one after the other, such as `G` then `H`.

- `primary` stands for the platform's main shortcut modifier: Command on `macos` and `ios`, Control on every other operating system (the `os` values of [Platform flags](platform.md#platform-flags)). A shortcut written with it, such as `Mod+K`, reads naturally everywhere.
- `control` is Control, `shift` is Shift, `alt` is Alt (Option on Apple keyboards) and `meta` is Meta (Command on Apple keyboards, Super elsewhere).

Keys are read by the character or function they produce (the logical key), not by their position on the keyboard, so `Mod+Z` is the key labelled Z on every layout. Key names in the vectors:

| Key | Name |
|---|---|
| Letters | The upper-case letter, `A` to `Z` |
| Digits | `0` to `9` |
| Function keys | `F1` to `F12` |
| Named keys | `Enter`, `Esc`, `Space`, `Tab`, `Backspace`, `Delete`, `Up`, `Down`, `Left`, `Right`, `Home`, `End`, `PageUp`, `PageDown`, `NumpadEnter` |
| Other characters | The character itself, such as `/`, `,` or `?` |

## Shortcut syntax

A shortcut is written as text: chords separated by spaces, and the parts of a chord separated by `+`, the key last, such as `Mod+K`, `Ctrl+Shift+P`, `Alt+Enter` or the sequence `G H`. SDKs and apps use this syntax to declare shortcuts and to store the ones a user changed.

Vectors: [conformance/shortcuts/parse.json](../conformance/shortcuts/parse.json)

**Input**

- `text`: the shortcut as text.

**Output**

- `expected`: the list of chords, each an object with `key` (a key name from [Keys and chords](#keys-and-chords)) and the booleans `primary`, `control`, `shift`, `alt` and `meta`; or, for text that is not a valid shortcut, an object with `error` (`unknownKey` or `unknownModifier`) and `name` (the unknown name).

**Rules**

1. The text MUST be trimmed of surrounding white space and split into chords at each run of white space.
2. A chord MUST be split at each `+`; the last part is the key and the parts before it are modifiers.
3. Modifier names, compared without regard to case: `Mod` and `Primary` set `primary`; `Ctrl` and `Control` set `control`; `Shift` sets `shift`; `Alt` and `Option` set `alt`; `Meta`, `Cmd`, `Command` and `Super` set `meta`. A modifier written twice sets its boolean once. `Mod` and `Ctrl` MAY be combined; they stay distinct booleans.
4. Key names, compared without regard to case: a single letter or digit; `F1` to `F12`; `Enter` or `Return`; `Esc` or `Escape`; `Space`, `Tab`, `Backspace`, `Delete`, `Up`, `Down`, `Left`, `Right`, `Home`, `End`, `PageUp`, `PageDown`; and the characters `,` `.` `/` `;` `-` `=` `[` `]`.
5. Chords MUST be read in order, and the first chord with an error decides the result. In a chord, an unknown key name MUST give the error `unknownKey`, with the key part as written; an empty key part (empty text, or a chord ending in `+`) is an unknown key with the name `""`. Otherwise, the chord's first unknown modifier MUST give `unknownModifier`, with its name in lower case.
6. A character typed with Shift, such as `?`, is not a key name: write the key and Shift, such as `Shift+/`.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/shortcuts/shortcut.dart`, `Oito2Shortcut.parse`

## Shortcut matching

A shortcut triggers when the keys pressed match it on the current operating system: `Mod+K` and `Ctrl+K` are the same shortcut on Linux and different ones on macOS.

Vectors: [conformance/shortcuts/match.json](../conformance/shortcuts/match.json)

**Input**

- `shortcut` and `other`: two shortcuts, in the [shortcut syntax](#shortcut-syntax).
- `os`: the operating system, as in [Platform flags](platform.md#platform-flags).

**Output**

- `expected`: an object with `matches` (the two shortcuts are the same on `os`) and `startsWith` (`shortcut` begins with every chord of `other`, in order, on `os`).

**Rules**

1. To resolve a chord on an operating system, `primary` MUST be cleared and turned into `meta` on `macos` and `ios`, and into `control` on every other operating system. A chord that already had that modifier keeps it once.
2. Two chords match on an operating system when their resolved forms have the same key and the same five booleans.
3. `startsWith` MUST be true exactly when `other` has no more chords than `shortcut` and each chord of `other` matches the chord of `shortcut` at the same position.
4. `matches` MUST be true exactly when both shortcuts have the same number of chords and `startsWith` is true.
5. When the chords pressed so far, with the new one, match a declared shortcut, its command MUST run at once, even when a longer shortcut begins with the same chords. Otherwise, when they are the beginning of a declared shortcut, the SDK MUST wait for the next chord, and SHOULD drop the pending chords after one second without one.
6. While a text field has focus, only shortcuts whose first chord has `primary`, `control`, `alt` or `meta`, or whose key is a function key, MUST be considered, so typing never triggers a single-key shortcut such as `G H` or `?`.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/shortcuts/shortcut.dart`, `Oito2Shortcut.matches` and `Oito2Shortcut.startsWith`; `packages/oito2_ui/lib/src/shortcuts/commands.dart`, `Oito2Commands`

## Shortcut labels

Menus, tooltips, the command palette and the shortcuts help show a shortcut the way the platform writes it: `Ctrl+Shift+K` on Linux and Windows, `⇧⌘K` on Apple platforms.

Vectors: [conformance/shortcuts/label.json](../conformance/shortcuts/label.json)

**Input**

- `shortcut`: a shortcut, in the [shortcut syntax](#shortcut-syntax).
- `os`: the operating system.

**Output**

- `expected`: the label, a string.

**Rules**

1. Each chord MUST be resolved for `os`, as in [Shortcut matching](#shortcut-matching), before it is shown.
2. The parts of a chord MUST come in this order: Control, Alt, Shift, Meta, then the key. On `macos` and `ios` they are the symbols `⌃`, `⌥`, `⇧` and `⌘`, written without a separator; on every other operating system they are `Ctrl`, `Alt`, `Shift` and `Super`, joined with `+`.
3. Keys are shown by these names, the Apple symbol on `macos` and `ios` after the slash: `Enter` / `↩`, `Esc` / `⎋`, `Backspace` / `⌫`, `Delete` / `⌦`, `Tab` / `⇥`, `Space` / `Space`, `↑`, `↓`, `←` and `→` on every system, `PgUp` / `⇞`, `PgDn` / `⇟`, `Home` / `↖`, `End` / `↘`. A function key is `F1` to `F12`; any other key is its character, in upper case for a letter.
4. The chords of a sequence MUST be joined with one space.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/shortcuts/shortcut.dart`, `Oito2KeyChord.label` and `Oito2Shortcut.label`

## Keys from key events

When a key is pressed, the SDK builds a chord from the key event: the key it produced and the modifiers held. Two corrections make the same shortcut work on every platform and on the common layouts.

Vectors: [conformance/shortcuts/event-key.json](../conformance/shortcuts/event-key.json)

**Input**

- `key`: the key the event produced, as a key name.
- `code`: the physical key, as a [UI Events `code`](https://www.w3.org/TR/uievents-code/) value such as `Slash` or `KeyK`.
- `shift`: whether Shift is held.

**Output**

- `expected`: the key name of the chord.

**Rules**

1. `NumpadEnter` MUST be read as `Enter`.
2. With Shift held, a character that Shift types on a punctuation key MUST be read as that key when the physical key is the one in this table; otherwise the character is kept. Windows and macOS report the key, Linux reports the character: this rule makes them agree, so `Shift+/` matches on every platform with the US English and the Brazilian ABNT2 layouts, but not where `?` sits on another key.

   | Character | Read as | Physical keys |
   |---|---|---|
   | `?` | `/` | `Slash`, `IntlRo` |
   | `<` | `,` | `Comma` |
   | `>` | `.` | `Period` |
   | `:` | `;` | `Semicolon` |
   | `_` | `-` | `Minus` |
   | `+` | `=` | `Equal` |
   | `{` | `[` | `BracketLeft` |
   | `}` | `]` | `BracketRight` |

3. Every other key MUST be kept as produced, whatever the physical key: on a German layout, the key labelled Z gives `Z`.
4. The chord's `control`, `shift`, `alt` and `meta` are the modifiers held, and its `primary` is never set; [matching](#shortcut-matching) resolves `primary` on the declared side. A key event of a modifier key alone, Caps Lock or Fn builds no chord.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/shortcuts/shortcut.dart`, `Oito2KeyChord.fromEvent`
