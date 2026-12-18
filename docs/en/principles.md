# Principles

🌐 **Language:** English · [Português](../pt-br/principles.md)

OITO2 UI has four traits. Each one has its own place in the interface, so they don't compete.

| Trait | Where it shows |
|---|---|
| **Sober, professional** | A cool neutral base tinted with slate, no shadows on fixed panels, one action color |
| **Precise, technical** | A 4 px grid, measured contrast (WCAG AA, AAA in high contrast), tabular figures, a monospaced face for data |
| **Warm, human** | Generous corner radii, pill-shaped buttons, short and direct text, a visible and gentle focus ring |
| **Modern, expressive** | A few controlled accents: the accent color the user picks, short motion with an emphatic curve |

## In practice

1. **One action color.** The accent marks what can be done: the primary button, the selection, the focus ring and links. Everything else stays neutral.
2. **Layers, not shadows.** Fixed panels are told apart by their surface tone and a thin line; only things that float over the content (menus, popovers, dialogs, toasts) cast a shadow.
3. **Status is state, accent is identity.** Success, warning, error and info colors only report the state of something; the accent never reports state, and a status color is never used as decoration.
4. **The system is respected.** Light or dark style, high contrast, reduced motion, text scale, window button layout and, on the COSMIC desktop, roundness and density come from the system unless the user picks otherwise in the app.
5. **Every value is a token.** Colors, radii, spacing, sizes, type and motion come from the [design tokens](tokens.md), never typed by hand, so all SDKs look the same.
6. **Behavior is specified.** What can be measured (contrast, layouts, formats, detection) is written in the [behavior specification](../../spec/README.md) and tested with the same vectors in every SDK.

## Signature elements

These details make an app recognizably OITO2:

1. **Pill buttons**: the primary one filled with the accent, the secondary one tonal.
2. **Cool tonal layers** tinted with slate, never pure gray.
3. **Selection** as a soft accent background with accent text, on an item with the `s` radius.
4. **Frame and islands**: the content sits on cards over the window frame (see [Layout](layout.md)).
5. **Focus** as a 2 px ring in the text-safe accent tone.
