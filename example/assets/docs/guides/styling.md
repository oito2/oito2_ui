# Styling

oito2_ui is styled through the Flutter theme. One `ThemeData` built by `Oito2Theme` styles every oito2 component and the Material widgets alike, so an app changes its look in one place.

## Build the theme

`Oito2Theme` builds a Material 3 `ThemeData` from a color scheme and the platform. The platform sets the density, control sizes, tap targets and page transitions.

| Builder | Use it for |
|---|---|
| `Oito2Theme.light()` / `Oito2Theme.dark()` | The oito2 base scheme, with an optional `accent` and `highContrast` |
| `Oito2Theme.fromSystem(settings, brightness: ...)` | The system contrast and platform, read by `oito2_ui_settings`; the brand accent, or the system accent with `followSystemAccent: true` |
| `Oito2Theme.fromPreferences(preferences, settings, brightness: ...)` | The appearance the user picked in an `Oito2AppearancePanel` (`Oito2AppearancePreferences`), with the system settings where the preferences follow the system |
| `Oito2Theme.fromColors(colors)` | Any `Oito2ColorTheme`, such as a preset or your own roles |

```dart
MaterialApp(
  theme: Oito2Theme.light(accent: const Color(0xFF26A269)),
  darkTheme: Oito2Theme.dark(accent: const Color(0xFF26A269)),
);
```

## Color schemes

An `Oito2ColorTheme` holds the Material `ColorScheme` and the oito2 color extensions, with every text role checked for WCAG AA contrast. `Oito2ColorTheme.fromRoles` builds one from the dozen colors a theme family defines; the `oito2_ui_themes` package ships named presets built that way.

```dart
import 'package:oito2_ui_themes/oito2_ui_themes.dart';

MaterialApp(theme: Oito2Theme.fromColors(Oito2ThemePreset.dracula.colors));
```

## Theme extensions

Colors that `ColorScheme` has no role for live in theme extensions. Read them from the theme in `build`:

| Extension | Colors |
|---|---|
| `Oito2SemanticColors` | `primaryText`, `errorText`, `success`, `warning`, `info`, `link`: text-safe status and accent tones |
| `Oito2ChromeColors` | `background`, `sidebar`, `mainbar`, `titleBar`, `dialog`: the window surfaces; `frame` and `island`: the colors of the frame and islands layout |

```dart
final colors = Theme.of(context).extension<Oito2SemanticColors>()!;
Text('Saved', style: TextStyle(color: colors.success));
```

## Design tokens

Sizes are constants, so custom widgets line up with the components. Corner radii and the inner spacing of the components come from the theme, because they follow the roundness and the density the user or the system picks. `Oito2Spacing` keeps the standard spacing as constants, for spacing that should stay fixed.

| Token | Examples |
|---|---|
| `Oito2SpacingTheme.of(context)` | `xs`, `sm`, `md`, `lg`, `xl`, `xxl` and `xxxl`, by density |
| `Oito2Spacing` | `xxs` (2), `xs` (4), `sm` (8), `md` (12), `lg` (16), `page` (20), `xl` (24), `xxl` (32), `xxxl` (48): the standard density |
| `Oito2ShapeTheme.of(context)` | `xs`, `s`, `m`, `l` and `full`, with `xsAll`, `sAll`, `mAll`, `lAll` and `fullAll` |
| `Oito2Typography` | `pageTitleSize` (22), `sectionTitleSize` (15), `bodyLargeSize` (16), `bodyMediumSize` (14), `bodySmallSize` (13), `captionSize` (12), `monoSize` (12), `tabularFigures` |
| `Oito2Sizes` | `buttonHeight` (40), `touchButtonHeight` (40), `titleBarHeight` (40), `titleBarItemHeight` (32), `statusBarHeight` (26), `iconSize` (16), `iconSizeLarge` (20) |

```dart
Padding(
  padding: EdgeInsets.all(Oito2SpacingTheme.of(context).md),
  child: DecoratedBox(
    decoration: BoxDecoration(borderRadius: Oito2ShapeTheme.of(context).mAll),
  ),
);
```

## Roundness

`Oito2Theme.light`, `dark` and `fromColors` take a `roundness`, one of the three levels of the COSMIC desktop; `Oito2Theme.fromSystem` uses the roundness COSMIC reports when the app passes none, and `Oito2Theme.fromPreferences` the one the user picked, or the system one.

| Step | Used by | `round` (default) | `slightlyRound` | `square` |
|---|---|---|---|---|
| `xs` | Check boxes, menus and dropdown lists with their items | 4 | 2 | 2 |
| `s` | Text fields, navigation and sidebar items, chips, tooltips, islands | 8 | 8 | 2 |
| `m` | Cards, popovers, dialogs, sheets | 16 | 8 | 2 |
| `l` | Large app surfaces (unused by the built-in widgets) | 32 | 8 | 2 |
| `full` | Buttons, the search field, badges | pill | 8 | 2 |

```dart
MaterialApp(
  theme: Oito2Theme.light(roundness: Oito2Roundness.slightlyRound),
  darkTheme: Oito2Theme.dark(roundness: Oito2Roundness.slightlyRound),
);
```

## Density

`Oito2Theme.light`, `dark` and `fromColors` also take a `density`, one of the three densities of the COSMIC desktop; `Oito2Theme.fromSystem` uses the density COSMIC reports when the app passes none, and `Oito2Theme.fromPreferences` the one the user picked, or the system one. The density changes the inner spacing of the components, never radii, font sizes or control heights. On touch platforms the spacing stays standard.

| Step | `compact` | `standard` (default) | `spacious` |
|---|---|---|---|
| `xs` | 4 | 4 | 8 |
| `sm` | 4 | 8 | 12 |
| `md` | 8 | 12 | 16 |
| `lg` | 8 | 16 | 24 |
| `xl` | 16 | 24 | 32 |
| `xxl` | 24 | 32 | 48 |
| `xxxl` | 32 | 48 | 64 |

```dart
MaterialApp(
  theme: Oito2Theme.light(density: Oito2Density.compact),
  darkTheme: Oito2Theme.dark(density: Oito2Density.compact),
);
```

Padding parameters of the components, such as `Oito2Tile.padding` or `Oito2Popover.padding`, default to null and then follow the density; a value given to them stays fixed.

## Typography

The text theme uses the bundled Inter on this scale; `Oito2Typography` keeps the sizes as constants.

| Role | Text style | Size / line | Constant |
|---|---|---|---|
| Page title | `titleLarge` | 22 / 28, weight 600 | `pageTitleSize` |
| Section title | `titleMedium` | 15 / 22, weight 600 | `sectionTitleSize` |
| Body | `bodyMedium` | 14 / 20 | `bodyMediumSize` |
| Small body | `bodySmall` | 13 / 18 | `bodySmallSize` |
| Caption | `labelSmall` | 12 / 16 | `captionSize` |
| Code | `Oito2CodeBlock.defaultTextStyle` (oito2_ui_syntax) | 12 / 18, JetBrains Mono | `monoSize` |

Numbers that sit in columns or change in place use tabular figures, so every digit has the same width: badges, page numbers, `Oito2NumberEntry` and the cells of an `Oito2TableColumn` with `numeric: true`, which also aligns them at the end. Give other text the same features with `Oito2Typography.tabularFigures`.

```dart
Text('1 024', style: const TextStyle(fontFeatures: Oito2Typography.tabularFigures));
```

Body text has no extra letter spacing. Glyphs that Inter lacks, such as those of other scripts, come from the system families of `Oito2Typography.fontFamilyFallback`. To set the text in another font, pass its family to the theme; every text style and component uses it, with the same sizes and fallback families.

```dart
MaterialApp(
  theme: Oito2Theme.light(fontFamily: 'Noto Sans'),
  darkTheme: Oito2Theme.dark(fontFamily: 'Noto Sans'),
);
```

## Component variants

Components offer their variations as parameters instead of separate widgets: a `style` enum, a named constructor or a color.

```dart
Oito2TabBar(style: Oito2TabBarStyle.subtle, tabs: tabs);
Oito2BorderContainer.tinted(tint: Colors.green, child: content);
Oito2TagsField(style: Oito2TagsFieldStyle.subtle, tags: tags, onChanged: update);
```

## Override one component

To restyle a Material widget in one subtree, wrap it in its theme widget, such as `FilledButtonTheme` or `InputDecorationTheme`, built from the ambient theme. The oito2 components read the same Material themes, so overrides apply to them too.

```dart
FilledButtonTheme(
  data: FilledButtonThemeData(
    style: FilledButton.styleFrom(shape: const StadiumBorder()),
  ),
  child: content,
);
```
