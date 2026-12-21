# OITO2 UI guidelines

🌐 **Language:** English · [Português](../pt-br/README.md)

OITO2 UI is a design system for desktop, mobile and web apps. These guidelines describe how an OITO2 app looks, behaves and speaks, whatever technology it is built with. Each SDK implements them: [Flutter](https://github.com/oito2/oito2_ui_flutter), Rust with [Iced](https://github.com/oito2/oito2_ui_iced) and [Svelte](https://github.com/oito2/oito2_ui_svelte).

The guidelines say what to do and why. The exact values are the [design tokens](tokens.md), and the exact behavior is the [behavior specification](../../spec/README.md), with conformance vectors that every SDK runs as tests.

## Contents

| Page | What it covers |
|---|---|
| [Principles](principles.md) | The four traits of the system and where each one shows |
| **Foundations** | |
| [Color](color.md) | Accents, neutrals, status colors, light and dark, high contrast |
| [Typography](typography.md) | Typefaces, the type scale, tabular figures |
| [Shape](shape.md) | Corner radii and the three roundness levels |
| [Spacing and sizes](spacing.md) | The 4 px grid, the three densities, control and bar sizes |
| [Elevation and motion](elevation-and-motion.md) | Tonal layers, shadows, durations and easing |
| [Icons](icons.md) | Icon set, sizes and file icons |
| **Patterns** | |
| [User workflow](user-workflow.md) | First launch, restoring state, undo, saving, closing, background work |
| [Layout](layout.md) | The frame and islands layout, panes, window decorations |
| [Adaptation](adaptation.md) | Pointer and touch, window widths, desktop integration |
| [Accessibility](accessibility.md) | Contrast, keyboard and default shortcuts, focus, assistive technologies, motion |
| [Feedback and dialogs](feedback.md) | Toasts, alerts, dialogs, notifications, badges and progress |
| [Choosing controls](controls.md) | Which control for which choice, labels, disabled or hidden |
| [Content](content.md) | Writing interface text, formats, typography, truncation, titles, app names |
| [Components](components.md) | The component catalog, with its status in each SDK |
| **Reference** | |
| [Names and versions](names-and-versions.md) | Package names, version numbers and the stability policy |
| [Token reference](tokens.md) | Every design token with its value (generated) |

## Using these guidelines

- **Designing an app:** start with the [principles](principles.md) and [layout](layout.md), then use the components of your SDK; they already follow the foundations.
- **Building a component:** follow the foundations and [accessibility](accessibility.md), take every value from the tokens, and add it to the [catalog](components.md).
- **Writing an SDK:** implement the [behavior specification](../../spec/README.md), pass its conformance vectors, and depend on the token package of your technology (see [Names and versions](names-and-versions.md)).

The key words MUST, MUST NOT, SHOULD and MAY, where these pages use them, mean what RFC 2119 says.

## License

These guidelines are licensed under [CC BY-SA 4.0](../LICENSE). The code of the generator and the token packages is GPL-3.0.
