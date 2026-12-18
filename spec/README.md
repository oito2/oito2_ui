# OITO2 UI behavior specification

This folder defines how an OITO2 UI SDK behaves: the rules every implementation follows, whatever its technology. Each rule comes with conformance vectors in [`conformance/`](../conformance/): inputs and the outputs an implementation must produce for them. An SDK conforms to a rule when it reproduces every case of its suite.

The key words MUST, MUST NOT, SHOULD and MAY in these documents are to be interpreted as described in RFC 2119.

The visual values (colors, sizes, typography, motion) are not defined here: they are the design tokens in [`tokens/`](../tokens/).

## Versions

The specification has its own version, written in [`conformance/index.json`](../conformance/index.json) (`spec`). Until 1.0.0, an SDK whose minor version is 0.4 implements spec 0.4. Adding a suite or a case is a minor change; changing an expected value is a minor change before 1.0.0 and a major one after it.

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
- Non-finite numbers, where an input needs them, are the strings `NaN`, `Infinity` and `-Infinity`.
- Locale `xx` stands for a locale no SDK supports, to test the fallback.

`oito2-ui-gen --check` validates every suite: the members above, a non-empty case list, no two cases with the same input, and a `spec` link to an existing heading.

### Using the vectors in an SDK

Copy `conformance/` from a tagged commit of this repository, record the tag next to the copy, and run each suite through a small test runner: call the implementation with each `input` and compare the result with `expected`, using the suite's `tolerance` for numbers.

## Rules

| Document | Suites |
|---|---|
| [Color and contrast](color.md) | `color/contrast-ratio`, `color/foreground-for`, `color/contrast-ensure` |
| [Color schemes](schemes.md) | `schemes/base`, `schemes/presets` |
| [Platform and system settings](platform.md) | `platform/desktop-environment`, `platform/platform-flags`, `platform/system-settings-fallback` |
| [Window](window.md) | `window/button-layout-gnome`, `window/button-layout-kde`, `window/button-layout-xfwm`, `window/button-layout-default`, `window/control-style` |
| [Formatting](format.md) | `format/bytes`, `format/compact-number`, `format/relative-time` |
| [Password strength](password.md) | `password/strength` |
| [QR codes](qr.md) | `qr/encode` |
| [Files](files.md) | `files/mime-icon`, `files/gitignore-trim`, `files/gitignore-match` |
| [Syntax highlighting](syntax.md) | `syntax/scope-roles` |
| [Texts](l10n.md) | `l10n/messages`, `l10n/locale-fallback` |
| [Layout](layout.md) | `layout/tap-target`, `layout/navigation-style`, `layout/master-detail`, `layout/pane-size` |
| [Keyboard shortcuts](shortcuts.md) | `shortcuts/parse`, `shortcuts/match`, `shortcuts/label`, `shortcuts/event-key` |
| [Widget rules](widgets.md) | `widgets/info-severity`, `widgets/alert-stack`, `widgets/sort-cycle`, `widgets/usage-bar`, `widgets/column-widths`, `widgets/breadcrumb`, `widgets/week-schedule-index`, `widgets/week-schedule-day-order`, `widgets/sparkline` |

## Differences from the reference implementation

The Flutter SDK 0.3.1, from which the vectors were exported, differs from this specification in three points, to be fixed in its next release:

- Password strength: candidates of equal length are not kept in a stable order, so `aaaaaaaaaaaaaaaa` scores level 2 instead of 0.
- Password strength: user inputs are not accent-folded, so the name `José` does not match `jose` in a password.
- System settings on COSMIC: changes to the `v1` corner radii files are not watched.
