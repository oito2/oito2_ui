# Styling

oito2_ui is styled through the Flutter theme. One `ThemeData` built by `Oito2Theme` styles every oito2 component and the Material widgets alike, so an app changes its look in one place.

## Build the theme

`Oito2Theme` builds a Material 3 `ThemeData` from a color scheme and the platform. The platform sets the density, control sizes, tap targets and page transitions.

| Builder | Use it for |
|---|---|
| `Oito2Theme.light()` / `Oito2Theme.dark()` | The oito2 base scheme, with an optional `accent` and `highContrast` |
| `Oito2Theme.fromSystem(settings, brightness: ...)` | The system contrast and platform, read by `oito2_ui_settings`; the brand accent, or the system accent with `followSystemAccent: true` |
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
| `Oito2ChromeColors` | `background`, `sidebar`, `mainbar`, `titleBar`, `dialog`: the window surfaces |

```dart
final colors = Theme.of(context).extension<Oito2SemanticColors>()!;
Text('Saved', style: TextStyle(color: colors.success));
```

## Design tokens

Spacing and sizes are constants, so custom widgets line up with the components. Corner radii come from the theme, because they follow the roundness the user or the system picks.

| Token | Examples |
|---|---|
| `Oito2Spacing` | `xxs` (2), `xs` (4), `sm` (8), `md` (12), `lg` (16), `xl` (24), `xxl` (32) |
| `Oito2ShapeTheme.of(context)` | `xs`, `s`, `m`, `l` and `full`, with `xsAll`, `sAll`, `mAll`, `lAll` and `fullAll` |
| `Oito2Sizes` | `buttonHeight` (34), `touchButtonHeight` (40), `iconSize` (20) |

```dart
Padding(
  padding: const EdgeInsets.all(Oito2Spacing.md),
  child: DecoratedBox(
    decoration: BoxDecoration(borderRadius: Oito2ShapeTheme.of(context).mAll),
  ),
);
```

## Roundness

`Oito2Theme.light`, `dark` and `fromColors` take a `roundness`, one of the three levels of the COSMIC desktop; `Oito2Theme.fromSystem` uses the roundness COSMIC reports when the app passes none.

| Step | Used by | `round` (default) | `slightlyRound` | `square` |
|---|---|---|---|---|
| `xs` | Check boxes | 4 | 2 | 2 |
| `s` | Text fields, menu and navigation items, chips, tooltips | 8 | 8 | 2 |
| `m` | Cards, popovers, menus, dialogs, sheets | 16 | 8 | 2 |
| `l` | Large app surfaces (unused by the built-in widgets) | 32 | 8 | 2 |
| `full` | Buttons, choice chips, the search field, badges | pill | 8 | 2 |

```dart
MaterialApp(
  theme: Oito2Theme.light(roundness: Oito2Roundness.slightlyRound),
  darkTheme: Oito2Theme.dark(roundness: Oito2Roundness.slightlyRound),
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
