# Color schemes

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

A color scheme is the complete set of resolved colors an SDK paints with: the Material-style color roles (`colorScheme`), the page `background`, the text-safe accent and status colors (`semantic`), the structural surfaces of the window (`chrome`) and the syntax highlighting colors (`syntax`). Every scheme, the base scheme and the theme presets alike, is produced by the same assembly step, described under [Base schemes](#base-schemes); the presets only differ in where its inputs come from. The contrast functions named here (contrast ratio, foreground for a background, ensure) are defined in [color.md](color.md).

## Base schemes

The base scheme is the OITO2 scheme itself: the brand neutrals and status colors of the design tokens, with one of the brand accents as the primary hue, in a light and a dark variant and at two contrast levels. Text colors are raised until they reach WCAG AA (4.5:1 for text, 3:1 for outlines) against every surface, or the higher high-contrast targets.

Vectors: [conformance/schemes/base.json](../conformance/schemes/base.json)

**Input**

| Field | Format | Meaning |
|---|---|---|
| `brightness` | `light` or `dark` | The scheme variant |
| `accent` | `blue`, `cyan`, `green`, `orange`, `purple` or `pink` | The accent, the token `color.accent.<accent>`; an SDK that takes the accent as an optional color MUST default to `blue` |
| `highContrast` | boolean | Whether the high-contrast targets apply |

**Output**

An object with these members; every color is a string as defined in rule 3.

| Member | Content |
|---|---|
| `brightness` | The input `brightness` |
| `highContrast` | The input `highContrast` |
| `background` | The page background |
| `colorScheme` | The 46 Material-style roles: `primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`, `primaryFixed`, `primaryFixedDim`, `onPrimaryFixed`, `onPrimaryFixedVariant`, the same eight for `secondary` and for `tertiary`, `error`, `onError`, `errorContainer`, `onErrorContainer`, `surface`, `onSurface`, `surfaceDim`, `surfaceBright`, `surfaceContainerLowest`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`, `surfaceContainerHighest`, `onSurfaceVariant`, `outline`, `outlineVariant`, `shadow`, `scrim`, `inverseSurface`, `onInverseSurface`, `inversePrimary`, `surfaceTint` |
| `semantic` | `primaryText`, `errorText`, `success`, `warning`, `info`, `link` |
| `chrome` | `background`, `sidebar`, `mainbar`, `titleBar`, `dialog`, `frame`, `island`, `selection`, `onSelection`, `islandOutline` |
| `syntax` | `foreground`, `comment`, `keyword`, `string`, `number`, `function`, `type`, `tag`, `attribute`, `constant`, `invalid` |

**Rules**

### Color values

1. Colors MUST be carried with real-valued channels from 0 to 1, as defined in [color.md](color.md). A color mixed from two others (rules 4 and 5) MUST keep its unquantized channels in every later contrast measurement, luminance comparison and mix. Quantizing those intermediate colors to 8 bits changes several expected values of the presets.
2. Colors are quantized to 8 bits, each channel `round(c * 255)` rounding half away from zero and clamped to 0..255, only where a rule says so: in the HSL conversion inside ensure, when a color seeds the tonal roles (rule 30), and on output.
3. An output color MUST be written as `#RRGGBB` in upper case when its alpha is 1, and as `#RRGGBBAA` (alpha last, 8-bit) otherwise. The only non-opaque color of a scheme is `surfaceTint`, `#00000000`.
4. The mix of colors `a` and `b` at `t` MUST be, channel by channel (alpha included), `clamp(a * (1 - t) + b * t, 0, 1)`, with `t` a double (`1/3` and `2/3` are the doubles nearest to those fractions).
5. The blend of a color `f` drawn at opacity `α` over an opaque color `b` MUST be, channel by channel, `α * f + (1 - α) * b`, and opaque.

### Targets

6. The text target MUST be 4.5, or 7 when `highContrast` is true.
7. The non-text target MUST be 3, or 4.5 when `highContrast` is true.
8. The chrome step MUST be 1.04.

### Inputs of the assembly

The base scheme feeds the assembly (rules 12 to 35) with these values, where `<b>` is the input `brightness`:

| Assembly input | Base scheme value |
|---|---|
| `primary` | ensure(`color.accent.<accent>`, [`#FFFFFF`], text target) |
| `primaryTextSource` | `color.accent.<accent>` |
| `onPrimary` | `#FFFFFF` |
| `error` | `color.status.<b>.error` |
| `background` | `color.neutral.<b>.surfaceContainerLow` |
| `surface` | `color.neutral.<b>.surface` |
| `surfaceContainerLowest` | `color.neutral.<b>.surfaceContainerLowest` |
| `surfaceContainerLow` | `color.neutral.<b>.surfaceContainerLow` |
| `surfaceContainer` | `color.neutral.<b>.surfaceContainer` |
| `surfaceContainerHigh` | `color.neutral.<b>.surfaceContainerHigh` |
| `surfaceContainerHighest` | `color.neutral.<b>.surfaceContainerHighest` |
| `titleBar` | `color.neutral.<b>.titleBar` |
| `onSurface` | `color.neutral.<b>.onSurface` |
| `onSurfaceVariant` | `color.neutral.<b>.onSurfaceVariant` |
| `outline` | `color.neutral.<b>.outline` |
| `outlineVariant` | `color.neutral.<b>.outlineVariant` |
| `success` | `color.status.<b>.success` |
| `warning` | `color.status.<b>.warning` |
| `info` | `color.status.<b>.info` |
| `syntax` | The base syntax palette of `<b>` (rule 11) |

9. The primary fill keeps white text: `primary` is the accent moved in lightness only as far as needed for `#FFFFFF` to reach the text target on it, and `onPrimary` MUST be `#FFFFFF` whatever the result. `primary` depends on `highContrast` but not on `brightness`.
10. The text in the accent color starts from the accent itself (`primaryTextSource`), not from the darkened fill (rule 26).
11. The base syntax palette of `<b>` MUST be the tokens `color.syntax.<b>.<role>`, one per syntax role (for example `color.syntax.light.keyword`).

### Assembly: chrome

12. `mainbar` MUST be ensure(`surfaceContainerHighest`, [`background`], chrome step).
13. `sidebar` MUST be ensure(`surfaceContainer`, [`background`, `mainbar`], chrome step), with `mainbar` from rule 12.
14. `chrome.background` MUST be `background`, and `chrome.titleBar` MUST be `titleBar`.
15. `dialog` MUST be `surfaceContainerHigh` in a dark scheme and `surface` in a light one.
16. `frame` and `island` MUST be chosen by relative luminance (as in the contrast ratio): when the luminance of `mainbar` is strictly lower than that of `background`, `frame` is `mainbar` and `island` is `background`; otherwise `frame` is `background` and `island` is `mainbar`.

### Assembly: surfaces

17. The surface list MUST be these eleven colors: `background`, `surface`, `surfaceContainerLowest`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`, `surfaceContainerHighest`, `chrome.titleBar`, `chrome.sidebar`, `chrome.mainbar`, `chrome.dialog`.
18. "Text-ensured" below means ensure(color, surface list, text target).

### Assembly: color roles

19. The roles of `colorScheme` MUST be:

| Role | Value |
|---|---|
| `primary` | `primary` |
| `onPrimary` | `onPrimary` |
| `error` | `error` |
| `onError` | foreground for `error` |
| `surface` | `surface` |
| `onSurface` | `onSurface`, text-ensured |
| `surfaceDim` | dark: `surfaceContainerLowest`; light: `surfaceContainerHighest` |
| `surfaceBright` | dark: `surfaceContainerHighest`; light: `surfaceContainerLowest` |
| `surfaceContainerLowest` … `surfaceContainerHighest` | The five assembly inputs of the same names |
| `onSurfaceVariant` | `onSurfaceVariant`, text-ensured |
| `outline` | ensure(`outline`, surface list, non-text target) |
| `outlineVariant` | `outlineVariant`; with `highContrast`, the resolved `outline` instead |
| `inverseSurface` | The resolved `onSurface` |
| `onInverseSurface` | `surface` |
| `inversePrimary` | ensure(`primary`, [resolved `onSurface`], 4.5); the target is 4.5 also with `highContrast` |
| `shadow` | `#000000` |
| `scrim` | `#000000` |
| `surfaceTint` | Transparent black, `#00000000` |
| The other 24 roles | The tonal roles of rule 30 |

20. `surfaceDim` and `surfaceBright` are not part of the surface list of rule 17, but they always equal two of its members.
21. `surfaceTint` MUST be transparent so that elevated surfaces are not tinted with the primary color.

### Assembly: background and semantic colors

22. `background` (top level) MUST be the assembly input `background`.
23. `semantic.errorText` MUST be `error`, text-ensured. `error` itself, the fill, is not adjusted.
24. `semantic.success`, `semantic.warning` and `semantic.info` MUST be `success`, `warning` and `info`, text-ensured.
25. As a consequence of rule 24, in the base scheme the status tokens, which already reach 4.5:1 on the neutral surfaces, come out unchanged at the normal target and are adjusted with `highContrast`.
26. `semantic.primaryText` MUST be `primaryTextSource` text-ensured, or `primary` text-ensured when there is no `primaryTextSource` (as for the presets).
27. `semantic.link` MUST equal `semantic.primaryText`.

### Assembly: syntax colors

28. The highlighted-line color MUST be the blend (rule 5) of `primary` at opacity 0.14 over `surfaceContainer`. It is not quantized.
29. Each of the eleven `syntax` roles MUST be ensure(role, surface list plus the highlighted-line color, text target), each role adjusted independently.

### Tonal roles

30. The 24 roles `primaryContainer`, `onPrimaryContainer`, `primaryFixed`, `primaryFixedDim`, `onPrimaryFixed`, `onPrimaryFixedVariant`, the eight `secondary` roles, the eight `tertiary` roles, `errorContainer` and `onErrorContainer` MUST be those of the Material 3 dynamic color scheme of the "tonal spot" variant at contrast level 0, built from the source color `primary` (the resolved primary fill, quantized to 8 bits) and the scheme's brightness. Its palettes are tonal palettes in the HCT color space: primary with the source hue and chroma 36, secondary with the source hue and chroma 16, tertiary with the source hue plus 60 degrees and chroma 24, and error with hue 25 and chroma 84. The tones are:

| Role | Palette | Dark tone | Light tone |
|---|---|---|---|
| `primaryContainer` | primary | 30 | 90 |
| `onPrimaryContainer` | primary | 90 | 30 |
| `primaryFixed` | primary | 90 | 90 |
| `primaryFixedDim` | primary | 80 | 80 |
| `onPrimaryFixed` | primary | 10 | 10 |
| `onPrimaryFixedVariant` | primary | 30 | 30 |
| `secondary` | secondary | 80 | 40 |
| `onSecondary` | secondary | 20 | 100 |
| `secondaryContainer` | secondary | 30 | 90 |
| `onSecondaryContainer` | secondary | 90 | 30 |
| `secondaryFixed` | secondary | 90 | 90 |
| `secondaryFixedDim` | secondary | 80 | 80 |
| `onSecondaryFixed` | secondary | 10 | 10 |
| `onSecondaryFixedVariant` | secondary | 30 | 30 |
| `tertiary` | tertiary | 80 | 40 |
| `onTertiary` | tertiary | 20 | 100 |
| `tertiaryContainer` | tertiary | 30 | 90 |
| `onTertiaryContainer` | tertiary | 90 | 30 |
| `tertiaryFixed` | tertiary | 90 | 90 |
| `tertiaryFixedDim` | tertiary | 80 | 80 |
| `onTertiaryFixed` | tertiary | 10 | 10 |
| `onTertiaryFixedVariant` | tertiary | 30 | 30 |
| `errorContainer` | error | 30 | 90 |
| `onErrorContainer` | error | 90 | 30 |

31. An implementation MUST produce the colors of these roles exactly as the Material Color Utilities dynamic scheme does, including its contrast adjustment of tones; the tones above are the nominal values before that adjustment. An SDK SHOULD use a port of Material Color Utilities that follows the 2021 color specification (the reference implementation uses version 0.13.0 of the Dart library, which predates the choice of version and platform). In a later port that offers these choices, the scheme MUST use the 2021 color specification (`SpecVersion.spec2021`), the `phone` platform and contrast level 0.
32. The tonal roles do not depend on `highContrast` except through `primary`, and they are not adjusted for contrast against the OITO2 surfaces.

### Assembly: selection and island outline

33. `chrome.selection`, the background of the selected item of a sidebar or of a navigation bar or rail ([Selection](#selection) gives it over other backgrounds), MUST be the blend (rule 5) of `semantic.primaryText` at opacity 0.12 (the token `opacity.selected`) over `chrome.frame`, quantized to 8 bits. It is measured quantized in rule 34.
34. `chrome.onSelection`, the text and icon color of the selected item, MUST be ensure(`semantic.primaryText`, [`chrome.selection`], text target). With `highContrast` it reaches 7:1 on the selection.
35. `chrome.islandOutline`, the 1 px border of an island against the frame, MUST be the resolved `colorScheme.outline` when `highContrast` is true, and `chrome.island` otherwise, so that the border disappears at the normal contrast level.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/theme/color_theme.dart, `Oito2ColorTheme.light`, `Oito2ColorTheme.dark`, `Oito2ColorTheme._base` and `Oito2ColorTheme._assemble`; chrome in packages/oito2_ui/lib/src/theme/extensions/chrome_colors.dart, `Oito2ChromeColors.fromColorScheme`; syntax in packages/oito2_ui/lib/src/syntax/syntax_palette.dart, `Oito2SyntaxPalette.ensureContrast` and `Oito2SyntaxPalette.highlightedLineOf`; palettes in packages/oito2_ui/lib/src/tokens/colors.dart, `Oito2NeutralPalette`, `Oito2StatusPalette` and `Oito2AccentColor`.

## Theme presets

The theme presets are color schemes built from published third-party theme families: Everforest, Rosé Pine, Nord, Dracula and Catppuccin. Each preset maps its family's palette to a small set of role colors, and the scheme is derived from those roles with the same assembly as the base scheme, so the presets get the same contrast guarantees.

Vectors: [conformance/schemes/presets.json](../conformance/schemes/presets.json) (the source palettes are in its `constants.palettes`)

**Input**

| Field | Format | Meaning |
|---|---|---|
| `preset` | Preset name (rule 1) | The preset |
| `highContrast` | boolean | Whether the high-contrast targets apply |

**Output**

| Member | Format | Meaning |
|---|---|---|
| `label` | string | The display name of the preset |
| `isDark` | boolean | Whether the preset is dark |
| `theme` | object | The resolved scheme, with the same members and formats as the output of [Base schemes](#base-schemes); its `brightness` is `dark` when `isDark` is true and `light` otherwise |

**Rules**

1. The presets, in this order, MUST be:

| `preset` | `label` | `isDark` | Source palette in `constants.palettes` |
|---|---|---|---|
| `everforestLight` | `Everforest Light` | false | `everforest.light` |
| `everforestDark` | `Everforest Dark` | true | `everforest.dark` |
| `rosePine` | `Rosé Pine` | true | `rosePine.main` |
| `rosePineMoon` | `Rosé Pine Moon` | true | `rosePine.moon` |
| `rosePineDawn` | `Rosé Pine Dawn` | false | `rosePine.dawn` |
| `nordDark` | `Nord Dark` | true | `nord` |
| `nordLight` | `Nord Light` | false | `nord` |
| `dracula` | `Dracula` | true | `dracula.dracula` |
| `alucard` | `Alucard` | false | `dracula.alucard` |
| `catppuccinLatte` | `Catppuccin Latte` | false | `catppuccin.latte` |
| `catppuccinFrappe` | `Catppuccin Frappé` | true | `catppuccin.frappe` |
| `catppuccinMacchiato` | `Catppuccin Macchiato` | true | `catppuccin.macchiato` |
| `catppuccinMocha` | `Catppuccin Mocha` | true | `catppuccin.mocha` |

2. The palette colors MUST be the values in `constants.palettes`, read as opaque colors.

### Role colors

3. Each preset MUST define these role colors from its palette, where `mix(a, b, t)` is the mix of [Base schemes](#base-schemes) rule 4, kept unquantized:

| Role | Everforest | Rosé Pine | Nord Dark | Nord Light | Dracula | Alucard | Catppuccin |
|---|---|---|---|---|---|---|---|
| `background` | `bgDim` | `base` | `nord0` | `nord6` | `background` | `background` | `mantle` |
| `card` | `bg0` | `surface` | `nord1` | `nord5` | `currentLine` | `background` | `base` |
| `foreground` | `fg` | `text` | `nord4` | `nord0` | `foreground` | `foreground` | `text` |
| `primary` | `green` | `pine` | `nord8` | `nord10` | `purple` | `purple` | `mauve` |
| `secondary` | `bg1` | `overlay` | `nord2` | `nord4` | mix(`currentLine`, `foreground`, 0.12) | mix(`background`, `foreground`, 0.06) | `surface0` |
| `mutedForeground` | `grey1` | `muted` | `nord3` | `nord3` | `comment` | `comment` | `overlay0` |
| `destructive` | `red` | `love` | `nord11` | `nord11` | `red` | `red` | `red` |
| `border` | dark: `bg2`; light: `bg3` | `overlay` | `nord3` | `nord4` | mix(`currentLine`, `foreground`, 0.15) | mix(`background`, `foreground`, 0.15) | `surface1` |
| `success` | `green` | `foam` | `nord14` | `nord14` | `green` | `green` | `green` |
| `warning` | `yellow` | `gold` | `nord13` | `nord12` | `yellow` | `orange` | `yellow` |
| `info` | `blue` | `iris` | `nord9` | `nord10` | `cyan` | `cyan` | `blue` |

4. Each preset MUST define these syntax colors from its palette (Dracula and Alucard share one mapping):

| Syntax role | Everforest | Rosé Pine | Nord Dark | Nord Light | Dracula, Alucard | Catppuccin |
|---|---|---|---|---|---|---|
| `foreground` | `fg` | `text` | `nord4` | `nord0` | `foreground` | `text` |
| `comment` | `grey1` | `muted` | `nord3` | `nord3` | `comment` | `overlay2` |
| `keyword` | `red` | `pine` | `nord9` | `nord10` | `pink` | `mauve` |
| `string` | `aqua` | `gold` | `nord14` | `nord14` | `yellow` | `green` |
| `number` | `purple` | `gold` | `nord15` | `nord15` | `purple` | `peach` |
| `function` | `green` | `rose` | `nord8` | `nord8` | `green` | `blue` |
| `type` | `yellow` | `foam` | `nord7` | `nord7` | `cyan` | `yellow` |
| `tag` | `orange` | `foam` | `nord9` | `nord10` | `pink` | `blue` |
| `attribute` | `blue` | `iris` | `nord7` | `nord7` | `green` | `yellow` |
| `constant` | `purple` | `gold` | `nord12` | `nord12` | `purple` | `peach` |
| `invalid` | `red` | `love` | `nord11` | `nord11` | `red` | `red` |

### From role colors to the scheme

5. The scheme MUST be the assembly of [Base schemes](#base-schemes) (rules 12 to 35, with the targets of rules 6 to 8 for the input `highContrast`) with these inputs:

| Assembly input | Value |
|---|---|
| `primary` | `primary`, as given (not adjusted) |
| `primaryTextSource` | None: `semantic.primaryText` starts from `primary` |
| `onPrimary` | foreground for `primary` |
| `error` | `destructive` |
| `background` | `background` |
| `surface` | `card` |
| `surfaceContainerLowest` | `lowest` (rule 6) |
| `surfaceContainerLow` | mix(`lowest`, `card`, 0.5) |
| `surfaceContainer` | mix(`card`, `secondary`, 1/3) |
| `surfaceContainerHigh` | mix(`card`, `secondary`, 2/3) |
| `surfaceContainerHighest` | `secondary` |
| `titleBar` | mix(`card`, `secondary`, 1/3), the same color as `surfaceContainer` |
| `onSurface` | `foreground` |
| `onSurfaceVariant` | `mutedForeground` |
| `outline` | mix(`border`, `foreground`, 0.35) |
| `outlineVariant` | `border` |
| `success`, `warning`, `info` | `success`, `warning`, `info` |
| `syntax` | The syntax colors of rule 4 |

6. `lowest` MUST be `background` when it sits below `card`, and `card` otherwise. `background` sits below `card` when its relative luminance is strictly lower than that of `card` in a dark preset, or strictly higher in a light preset. When the two are equal, as in Alucard, `lowest` is `card`.
7. The tonal roles (rule 30 of [Base schemes](#base-schemes)) are seeded with the preset's `primary`.
8. Mixed colors (`secondary` and `border` of Dracula and Alucard, the surface ladder, `outline`) MUST stay unquantized through the assembly, as [Base schemes](#base-schemes) rule 1 requires; they are quantized only when written out.

Reference implementation: oito2_ui_flutter, packages/oito2_ui_themes/lib/src/preset_roles.dart, `presetRoles`; packages/oito2_ui_themes/lib/src/theme_preset.dart, `Oito2ThemePreset`; packages/oito2_ui/lib/src/theme/color_theme.dart, `Oito2ColorTheme.fromRoles` and `Oito2ColorTheme._fromRoles`; packages/oito2_ui/lib/src/theme/color_roles.dart, `Oito2ColorRoles`.

## Selection

The selected item of a collection (a list, a tree, a table, the options of a select or an autocomplete field, the results of the command palette) and of a sidebar or a navigation bar or rail sits on a selection color drawn over the background it is on, and the keyboard focus adds a focus layer of the same color. This section gives those colors over any background of a scheme; over `chrome.frame` they are `chrome.selection` and `chrome.onSelection` ([Base schemes](#base-schemes) rules 33 and 34). A menu item has no selection color: its checked state is a check mark or a radio mark. Which items also draw a focus ring is in [focus.md](focus.md).

Vectors: [conformance/schemes/selection.json](../conformance/schemes/selection.json)

**Input**

| Field | Format | Meaning |
|---|---|---|
| `scheme` | object | The scheme: the input of a [Base schemes](#base-schemes) case (`brightness`, `accent`, `highContrast`) or of a [Theme presets](#theme-presets) case (`preset`, `highContrast`) |
| `background` | string | The scheme member the item is drawn on, as `<group>.<member>`. The vectors use `chrome.frame`, `chrome.island`, `colorScheme.surface`, `colorScheme.surfaceContainer` (the background of menus and popups) and `chrome.dialog` |

**Output**

An object with these members; every color is a string as defined in [Base schemes](#base-schemes) rule 3.

| Member | Content |
|---|---|
| `background` | The background, the scheme member named by the input |
| `selection` | The background of a selected item, and of a focused item that is not selected |
| `onSelection` | The text and icon color on `selection` |
| `focusedSelection` | The background of a selected item that has the keyboard focus |
| `onFocusedSelection` | The text and icon color on `focusedSelection` |

**Rules**

1. `background` MUST be the resolved scheme member, with the unquantized channels that [Base schemes](#base-schemes) rule 1 keeps; it is quantized only when written out.
2. `selection` MUST be the blend ([Base schemes](#base-schemes) rule 5) of `semantic.primaryText` at opacity 0.12 (the token `opacity.selected`) over `background`, quantized to 8 bits.
3. The focus layer is `semantic.primaryText` at opacity 0.12 (the token `opacity.focus`). A focused item that is not selected MUST be the blend of the focus layer over `background`, quantized to 8 bits; since the two opacities are equal, it is `selection`, and its text uses `onSelection`.
4. `focusedSelection` MUST be the blend of the focus layer over `selection`, the quantized color of rule 2, quantized to 8 bits. It is the color an SDK paints when it draws the focus layer over the selected item.
5. `onSelection` MUST be ensure(`semantic.primaryText`, [`selection`], text target), and `onFocusedSelection` MUST be ensure(`semantic.primaryText`, [`focusedSelection`], text target), with the text target of [Base schemes](#base-schemes) rule 6 for the scheme's `highContrast`.
6. When no color reaches the target, ensure returns black or white ([color.md](color.md#ensuring-a-contrast-target) rule 8). In some dark presets with `highContrast`, where `semantic.primaryText` is already white, the text then stays below 7:1 on the lighter backgrounds.
7. With `background` `chrome.frame`, `selection` and `onSelection` MUST equal `chrome.selection` and `chrome.onSelection`.
8. A selected item MUST also set its label in `typography.fontWeight.emphasis`, so that the selection does not rely on color alone; a focused item that is not selected keeps the regular weight.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/theme/selection_colors.dart, `Oito2SelectionColors.over`.
