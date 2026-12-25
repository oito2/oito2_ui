# OITO2 UI behavior specification

This folder defines how an OITO2 UI SDK behaves: the rules every implementation follows, whatever its technology. Each rule comes with conformance vectors in [`conformance/`](../conformance/): inputs and the outputs an implementation must produce for them. An SDK conforms to a rule when it reproduces every case of its suite.

The key words MUST, MUST NOT, SHOULD and MAY in these documents are to be interpreted as described in RFC 2119.

The visual values (colors, sizes, typography, motion) are not defined here: they are the design tokens in [`tokens/`](../tokens/).

## Versions

The specification has its own version, written in [`conformance/index.json`](../conformance/index.json) (`spec`). Until 1.0.0, an SDK whose minor version is 0.8 implements spec 0.8. Adding a rule, a suite or a case is a minor change, before and after 1.0.0, except that before 1.0.0 a patch MAY add a rule or cases that fix a defect of the current minor when no existing expected value changes; changing an expected value is a minor change before 1.0.0 and a major one after it.

`index.json` also records where the vectors came from (`source`): they were first exported from the Flutter SDK, the validated reference implementation, with the versions of the libraries it used then.

## Conformance vectors

`conformance/index.json` lists every suite. A suite is one JSON file, `conformance/<area>/<rule>.json`:

```json
{
  "suite": "color/contrast-ratio",
  "spec": "spec/color.md#contrast-ratio",
  "description": "WCAG 2 contrast ratio between two opaque colors.",
  "tolerance": 1e-9,
  "cases": [
    { "input": { "a": "#008CFF", "b": "#12C6EE" }, "expected": 1.6686961838912855 }
  ]
}
```

| Member | Meaning |
|---|---|
| `suite` | The suite id: the file path under `conformance/` without `.json` |
| `spec` | The section of this specification that defines the rule |
| `description` | One sentence on what the suite checks |
| `tolerance` | Optional. Absolute tolerance for comparing floating-point numbers in `expected`; without it, values compare exactly |
| `constants` | Optional. Values the rule uses for every case (measures, lists, source palettes) |
| `cases` | The cases, each with an `input` object, the `expected` value and an optional `name` |

Conventions in the vectors:

- Colors are `#RRGGBB` strings in upper case; a color that is not fully opaque is `#RRGGBBAA`, alpha last (such as `#00000000`, transparent).
- Enumerated values are written by name, such as `warning` or `descending`; indexes count from 0.
- Non-finite numbers, where an input needs them, are the strings `NaN`, `Infinity` and `-Infinity`; negative zero is the number `-0.0`.
- Locale `xx` stands for a locale no SDK supports, to test the fallback.

`oito2-ui-gen --check` validates every suite: the members above, a non-empty case list, no two cases with the same input, a `spec` link to an existing heading, and exactly one `Vectors:` line for the suite, in the spec file its link points to. It also checks that `l10n/messages` has a case for every text in every locale.

### Using the vectors in an SDK

Copy `conformance/` from a tagged commit of this repository, record the tag next to the copy, and run each suite through a small test runner: call the implementation with each `input` and compare the result with `expected`, using the suite's `tolerance` for numbers.

## Conventions

These conventions hold in every rule unless the rule says otherwise:

- **Numbers** are IEEE 754 binary64 values. **Rounding** is to the nearest, half away from zero (2.5 becomes 3, -2.5 becomes -3), computed on the binary64 value. **log2** and the other elementary functions MAY differ in the last bit between languages; a rule whose result could change with that bit says how much it tolerates.
- **Integers** in inputs fit in a signed 64-bit integer; an SDK MUST read the ones above 2^53 exactly.
- **White space** is the characters with the Unicode `White_Space` property and U+FEFF; trimming removes it from both ends.
- **Lower case** is the simple Unicode lowercase mapping (`UnicodeData.txt`) applied to each character, always one code point: `İ` becomes `i` and `Σ` becomes `σ` wherever it is. **Without regard to case** means comparing the lower case of both sides. Upper case, where a rule uses it, applies only to ASCII letters.
- The Unicode data (properties, categories, case mappings) is that of Unicode 15.0 or a later version.

## Rules

| Document | Suites |
|---|---|
| [Color and contrast](color.md) | `color/contrast-ratio`, `color/foreground-for`, `color/contrast-ensure` |
| [Color schemes](schemes.md) | `schemes/base`, `schemes/presets`, `schemes/selection` |
| [Platform and system settings](platform.md) | `platform/desktop-environment`, `platform/platform-flags`, `platform/system-settings-fallback` |
| [Window](window.md) | `window/button-layout-gnome`, `window/button-layout-kde`, `window/button-layout-xfwm`, `window/button-layout-default`, `window/control-style` |
| [Formatting](format.md) | `format/bytes`, `format/compact-number`, `format/relative-time` |
| [Password strength](password.md) | `password/strength` |
| [QR codes](qr.md) | `qr/encode` |
| [Files](files.md) | `files/mime-icon`, `files/gitignore-trim`, `files/gitignore-match` |
| [Syntax highlighting](syntax.md) | `syntax/scope-roles` |
| [Texts](l10n.md) | `l10n/messages`, `l10n/locale-fallback` |
| [Focus](focus.md) | None: input handling, checked by each SDK's widget tests |
| [Layout](layout.md) | `layout/tap-target`, `layout/navigation-style`, `layout/master-detail`, `layout/pane-size` |
| [Keyboard shortcuts](shortcuts.md) | `shortcuts/parse`, `shortcuts/match`, `shortcuts/dispatch`, `shortcuts/label`, `shortcuts/event-key` |
| [Widget rules](widgets.md) | `widgets/info-severity`, `widgets/alert-stack`, `widgets/sort-cycle`, `widgets/usage-bar`, `widgets/column-widths`, `widgets/breadcrumb`, `widgets/week-schedule-index`, `widgets/week-schedule-day-order`, `widgets/sparkline` |

## Sources of the vectors

- The suites of spec 0.4.0 were exported from the Flutter SDK at the commit in `source` of `conformance/index.json`, with the dependency versions listed there; the color schemes depend on `material_color_utilities` 0.13.0.
- `layout/*`, `shortcuts/parse`, `shortcuts/match`, `shortcuts/label` and `shortcuts/event-key` (spec 0.5.0) were exported from the Flutter SDK `main` branch of December 2026.
- Written from this specification with the independent reimplementation that reproduces every expected value of `schemes/base` and `schemes/presets`, to be confirmed by the Flutter SDK 0.8.0: `schemes/selection` (spec 0.8.0).
- Written from this specification and checked with an independent reimplementation that reproduces every earlier expected value, to be confirmed by the Flutter SDK 0.7.0: the `chrome.selection`, `chrome.onSelection` and `chrome.islandOutline` members of `schemes/base` and `schemes/presets`, and the base syntax colors of `schemes/base` (spec 0.7.0).
- Written from this specification and checked with independent reimplementations, to be confirmed by the Flutter SDK 0.6.0: `shortcuts/dispatch` (spec 0.6.0); the `password/strength` cases for passwords longer than 128 characters, for totals that reach a limit and for `Σ` and `İ`; the `shortcuts/event-key` cases for digit keys; the `shortcuts/label` cases for `windows`; and the `shortcuts/parse` cases for non-ASCII letters.

## Differences from the reference implementation

The Flutter SDK 0.3.1 differs from this specification in the points below. Its `main` branch already follows the specification in the first three; the others are new in spec 0.6.0 and come with the Flutter SDK 0.6.0.

- Password strength: candidates of equal length are not kept in a stable order, so `aaaaaaaaaaaaaaaa` scores level 2 instead of 0.
- Password strength: user inputs are not accent-folded, so the name `José` does not match `jose` in a password.
- System settings on COSMIC: changes to the `v1` corner radii files are not watched.
- Password strength: every character is estimated, not only the first 128; user inputs are lowercased as a whole string.
- Formatting: a formatter created for `pt-BR` uses the English words unless the Portuguese ones are passed; a negative byte count of -2^63 overflows; NaN and infinities throw in compact numbers; negative zero, and a negative number that rounds to zero, keep the sign (`-0`).
- Week schedule: a locale without week data, such as `xx`, is refused instead of taking Monday.
- `.gitignore` matching: `ignoreCase` compares with the case rules of regular expressions instead of ASCII case only.
- Keyboard shortcuts: chords with Alt or Control and Alt are considered in text fields; Shift with a digit key is read as the character Linux reports; Meta is labelled `Super` on Windows.

New in spec 0.7.0, coming with the Flutter SDK 0.7.0:

- Color schemes: the selected sidebar item measures its text against the 4.5 target even in high contrast, and the navigation bar and rail tint their selection from `primary` instead of `primaryText`; there is no `chrome.selection`, `chrome.onSelection` or `chrome.islandOutline`, and islands have no border in high contrast.
- Color schemes: the base syntax colors are the GNOME palette of spec 0.6.

New in spec 0.8.0, coming with the Flutter SDK 0.8.0:

- Focus: on desktop platforms the mouse counts as the keyboard, so a click or a hover leaves the focus ring on menu items, list, tree and table rows and toggle group segments; collection items draw the ring at the normal contrast level.
- Selection: lists, trees and tables select with `secondaryContainer` and a focus ring instead of the `schemes/selection` colors; the focus layer is not composed over the selection.

## License

The specification (`spec/`) and the text catalog (`l10n/`) are licensed under CC BY-SA 4.0 ([`docs/LICENSE`](../docs/LICENSE)); the conformance vectors (`conformance/`), the word lists (`data/`) and the token files (`tokens/`), under GPL-3.0-or-later ([`LICENSE`](../LICENSE)).
