# OITO2 UI behavior specification

This folder defines how an OITO2 UI SDK behaves: the rules every implementation follows, whatever its technology. Each rule comes with conformance vectors in [`conformance/`](../conformance/): inputs and the outputs an implementation must produce for them. An SDK conforms to a rule when it reproduces every case of its suite.

The key words MUST, MUST NOT, SHOULD and MAY in these documents are to be interpreted as described in RFC 2119.

The visual values (colors, sizes, typography, motion) are not defined here: they are the design tokens in [`tokens/`](../tokens/).

## Versions

The specification has its own version, written in [`conformance/index.json`](../conformance/index.json) (`spec`). Until 1.0.0, an SDK whose minor version is 0.10 implements spec 0.10. Adding a rule, a suite or a case is a minor change, before and after 1.0.0, except that before 1.0.0 a patch MAY add a rule or cases that fix a defect of the current minor when no existing expected value changes; changing an expected value is a minor change before 1.0.0 and a major one after it.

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
| [Color and contrast](color.md) | `color/contrast-ratio`, `color/foreground-for`, `color/contrast-ensure`, `color/format-hex`, `color/parse-hex` |
| [Color schemes](schemes.md) | `schemes/base`, `schemes/presets`, `schemes/selection` |
| [Platform and system settings](platform.md) | `platform/desktop-environment`, `platform/platform-flags`, `platform/system-settings-fallback`, `platform/system-settings` |
| [Window](window.md) | `window/button-layout-gnome`, `window/button-layout-kde`, `window/button-layout-xfwm`, `window/button-layout-default`, `window/control-style` |
| [Formatting](format.md) | `format/bytes`, `format/compact-number`, `format/relative-time`, `format/duration`, `format/number`, `format/parse-number` |
| [Dates and times](dates.md) | `dates/format-date`, `dates/parse-date`, `dates/format-time`, `dates/parse-time`, `dates/week-number` |
| [Password strength](password.md) | `password/strength` |
| [QR codes](qr.md) | `qr/encode` |
| [Files](files.md) | `files/mime-icon`, `files/gitignore-trim`, `files/gitignore-match`, `files/accept` |
| [Syntax highlighting](syntax.md) | `syntax/scope-roles` |
| [Texts](l10n.md) | `l10n/messages`, `l10n/locale-fallback` |
| [Focus](focus.md) | None: input handling, checked by each SDK's widget tests |
| [Layout](layout.md) | `layout/tap-target`, `layout/navigation-style`, `layout/master-detail`, `layout/pane-size`, `layout/divider-drag` |
| [Adaptive components](adaptation.md) | `adaptation/component-form`, `adaptation/sheet-size` |
| [Keyboard shortcuts](shortcuts.md) | `shortcuts/parse`, `shortcuts/match`, `shortcuts/dispatch`, `shortcuts/label`, `shortcuts/event-key` |
| [Widget rules](widgets.md) | `widgets/info-severity`, `widgets/alert-stack`, `widgets/sort-cycle`, `widgets/usage-bar`, `widgets/column-widths`, `widgets/breadcrumb`, `widgets/week-schedule-index`, `widgets/week-schedule-day-order`, `widgets/sparkline`, `widgets/pagination`, `widgets/avatar`, `widgets/tour-placement`, `widgets/visible-columns`, `widgets/column-move` |
| [Lists and collections](collections.md) | `collections/group-order`, `collections/page-move`, `collections/reorder` |
| [Forms](forms.md) | None: input handling, checked by each SDK's widget tests |
| [Search](search.md) | `search/fold`, `search/highlight`, `search/rank-commands` |

## Sources of the vectors

- The suites of spec 0.4.0 were exported from the Flutter SDK at the commit in `source` of `conformance/index.json`, with the dependency versions listed there; the color schemes depend on `material_color_utilities` 0.13.0.
- `layout/tap-target`, `layout/navigation-style`, `layout/master-detail`, `layout/pane-size`, `shortcuts/parse`, `shortcuts/match`, `shortcuts/label` and `shortcuts/event-key` (spec 0.5.0) were exported from the Flutter SDK `main` branch of December 2026.
- Written from this specification, for the Flutter SDK 0.10.0 to confirm: `adaptation/*`, `collections/*`, `layout/divider-drag`, `widgets/tour-placement`, `widgets/visible-columns` and `widgets/column-move` (spec 0.10.0).
- Written from this specification and checked with an independent reimplementation, and confirmed by the Flutter SDK 0.9.0: the other `dates/*` suites, the `shortcuts/dispatch` cases for repeated ids and disabled commands, and the `format/bytes` cases for 1150 and 1045 bytes (spec 0.9.0).
- Written from this specification with an independent implementation, for behavior the Flutter SDK already had, and confirmed by the Flutter SDK 0.9.0: `platform/system-settings`, `search/*`, `widgets/pagination`, `widgets/avatar`, `format/duration`, `format/number`, `format/parse-number`, `color/format-hex`, `color/parse-hex`, `files/accept` and `dates/week-number` (spec 0.9.0).
- Written from this specification with the independent reimplementation that reproduces every expected value of `schemes/base` and `schemes/presets`, and confirmed by the Flutter SDK 0.8.1: `schemes/selection` (spec 0.8.0).
- Written from this specification and checked with an independent reimplementation that reproduces every earlier expected value, and confirmed by the Flutter SDK 0.8.1: the `chrome.selection`, `chrome.onSelection` and `chrome.islandOutline` members of `schemes/base` and `schemes/presets`, and the base syntax colors of `schemes/base` (spec 0.7.0).
- Written from this specification and checked with independent reimplementations, and confirmed by the Flutter SDK 0.8.1: `shortcuts/dispatch` (spec 0.6.0); the `password/strength` cases for passwords longer than 128 characters, for totals that reach a limit and for `Σ` and `İ`; the `shortcuts/event-key` cases for digit keys; the `shortcuts/label` cases for `windows`; and the `shortcuts/parse` cases for non-ASCII letters.

## Differences from the reference implementation

The Flutter SDK 0.9.0 implements spec 0.9. It differs from this specification in the points below, new in spec 0.10.0, which come with the Flutter SDK 0.10.0:

- Tour: the card tries only the side the step asks for and the opposite one, and shrinks when it fits on neither.
- Pagination: after a page is activated, the focus stays on the position of the button, which may then show another page.
- Double click: the second click also toggles the selection, in a list with a single selection and with a modifier key in one with a multiple selection.
- Sideways scrolling: a strip takes the vertical wheel also when it has reached its end.
- Dividers: in a splitter and at the edge of a table column, the divider moves away from the pointer after it reaches a limit. The paned view already follows the rule.
- Pagination: from 420 pixels up, the page buttons overflow when they do not fit, as with touch input at 420 pixels.
- Command palette: in a narrow window it keeps the wide margins of a dialog.
- Sidebar: the SDK leaves the drawer, its breakpoint and its width to the app.
- Texts: the label of the paste command comes from the framework instead of the catalog.

## License

The specification (`spec/`) and the text catalog (`l10n/`) are licensed under CC BY-SA 4.0 ([`docs/LICENSE`](../docs/LICENSE)); the conformance vectors (`conformance/`), the word lists (`data/`) and the token files (`tokens/`), under GPL-3.0-or-later ([`LICENSE`](../LICENSE)).
