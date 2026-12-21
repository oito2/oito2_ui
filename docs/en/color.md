# Color

🌐 **Language:** English · [Português](../pt-br/color.md)

Color in OITO2 UI is cool and quiet: slate-tinted neutrals carry the interface, one accent marks what can be done, and status colors report state. Every text color is measured against the surfaces it sits on.

Values: [`color` tokens](tokens.md#color). Rules for building a full scheme: [Color schemes](../../spec/schemes.md) and [Color and contrast](../../spec/color.md).

## Accents

The accent is the only interaction color: the primary button, the selection, the focus ring, links and active states.

| Accent | Token | Use |
|---|---|---|
| Blue | `color.accent.blue` | The brand action color and the **default** accent |
| Cyan | `color.accent.cyan` | The brand's secondary blue |
| Green, orange, purple, pink | `color.accent.green`, `.orange`, `.purple`, `.pink` | The colors of the brand areas, offered as accents |

- The user MAY pick any of the six accents; an app SHOULD offer them in its appearance settings.
- An app MAY follow the system accent color (portal, KDE, GNOME, Windows, macOS, Android). It is off by default: the brand blue is the default.
- An accent never reports state: a green accent does not mean success.

The raw accent is not used as is. Filled with white text, the brand blue `#008CFF` gives only 3.39:1, so the fill (`primary`) is darkened until white text reaches the text target, and text in the accent color (`primaryText`) is adjusted against every surface. Both adjustments only move the lightness and keep the hue, so the accent stays recognizable.

## Neutrals

Neutral surfaces are tinted with slate, never pure gray. Each style has its own set, from `surface` to `surfaceContainerHighest`, plus the title bar, text (`onSurface`, `onSurfaceVariant`) and outlines (`outline`, `outlineVariant`).

| Style | Base | Text |
|---|---|---|
| Light | White surfaces, containers getting slightly darker with emphasis | Night blue `onSurface`, slate `onSurfaceVariant` |
| Dark | Graphite surfaces, containers getting lighter with emphasis | Off-white `onSurface`, light slate `onSurfaceVariant` |

Use the container steps for layering: a container one step higher sits visually above the one below it. Use `outlineVariant` for thin dividers and `outline` for borders that must be seen, such as a field border.

## Window surfaces

Besides the neutral steps, a scheme has the surfaces of the window, the `chrome` colors: `background`, `sidebar`, `mainbar`, `titleBar`, `dialog`, and the two colors of the [frame and islands layout](layout.md#frame-and-islands), `frame` and `island`. The frame is always the darker of the two in a dark scheme and the grayer one in a light scheme, so islands stand out in both.

## States and opacity

Controls show their state with a layer of their content color over their background, and fade when disabled. Values: [`opacity` tokens](tokens.md#opacity).

| State | Token | Value |
|---|---|---|
| Under the pointer | `opacity.hover` | 0.08 |
| Keyboard focus | `opacity.focus` | 0.12, plus the focus ring |
| Pressed | `opacity.pressed` | 0.12 |
| Selected | `opacity.selected` | 0.12 |
| Disabled text and icons | `opacity.disabledContent` | 0.38 of the content color |
| Disabled widget, faded as one piece | `opacity.disabled` | 0.5 |
| Content behind a modal, a tour step or outside a crop area | `opacity.scrim` | 0.5 of black |
| Title bar of a window that is not focused | `opacity.inactiveWindow` | 0.7 |

- A control fades its text and icons with `opacity.disabledContent`; a composite widget (a button group, a segment group, a drop area) fades as one piece with `opacity.disabled`.

## Status colors

| Status | Token (light / dark) | Use |
|---|---|---|
| Success | `color.status.<style>.success` | A task finished well, a valid value |
| Warning | `color.status.<style>.warning` | Something needs attention but nothing failed |
| Error | `color.status.<style>.error` | Something failed or a value is invalid |
| Info | `color.status.<style>.info` | Neutral information |
| Link | `color.status.<style>.link` | Links; the same color as info |

- Status colors are text-safe on the surfaces of their style. Use them for text and icons, and as a soft tint behind an inline message (alert, info box, status pill).
- Never use a status color only for decoration, and never rely on color alone: pair it with an icon or a word (see [Accessibility](accessibility.md)).

## Light, dark and high contrast

Every scheme exists in four variants: light and dark, each at the normal and the high-contrast level.

| Target | Normal | High contrast |
|---|---|---|
| Text on any surface | 4.5:1 (WCAG AA) | 7:1 (WCAG AAA) |
| Non-text (outlines, icons that carry meaning) | 3:1 | 4.5:1 |

- The style (light, dark or system) and the contrast level SHOULD follow the system unless the user picks otherwise.
- Colors are adjusted, not replaced: when a color misses its target, its lightness moves until it reaches it, darker first.

## Syntax colors

Code is highlighted with eleven roles (`foreground`, `comment`, `keyword`, `string`, `number`, `function`, `type`, `tag`, `attribute`, `constant`, `invalid`), from the `color.syntax.<style>.*` tokens and checked for contrast like text. See [Syntax highlighting](../../spec/syntax.md).

## Theme presets

An app MAY offer theme presets: color schemes built from published theme families (Everforest, Rosé Pine, Nord, Dracula and Catppuccin). They are derived with the same rules as the base scheme, so they keep the same contrast guarantees. The base OITO2 scheme stays the default.

## Don't

- Don't type a color by hand: take it from the tokens or from the scheme.
- Don't use pure gray surfaces or the accent of another platform.
- Don't put text in the raw accent or raw status color on a surface; use the text-safe tones of the scheme.
