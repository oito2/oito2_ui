# oito2_ui_tokens

The design tokens of [OITO2 UI](https://github.com/oito2/oito2_ui) as pure Dart constants: no Flutter dependency, so any Dart code can use them. The OITO2 UI SDK for Flutter builds its themes from them.

The constants are generated from the design system's DTCG source files by `oito2-ui-gen`; don't edit them by hand.

## What it holds

| Class | Tokens | Dart type |
|---|---|---|
| `Oito2ColorTokens` | brand accents; neutral, status and base syntax colors for light and dark | `int` (`0xAARRGGBB`) |
| `Oito2RadiusTokens` | corner radii for the `round`, `slightlyRound` and `square` profiles | `double` |
| `Oito2SpacingTokens` | the fixed spacing scale | `double` |
| `Oito2DensityTokens` | spacing for the `compact`, `standard` and `spacious` densities | `double` |
| `Oito2SizeTokens` | component sizes and minimum target sizes | `double` |
| `Oito2TypographyTokens` | font families, sizes, weights and the text style scale | `String`, `List<String>`, `double`, `int`, `Oito2TextStyleToken` |
| `Oito2MotionTokens` | animation durations and easing curves | `Duration`, `Oito2CubicBezier` |

Dimensions are logical pixels.

## Usage

```dart
import 'package:oito2_ui_tokens/oito2_ui_tokens.dart';

void main() {
  const accent = Oito2ColorTokens.accentBlue; // 0xFF008CFF
  const radius = Oito2RadiusTokens.roundM; // 16.0
  final body = Oito2TypographyTokens.scaleBodyMedium;
  print('${body.fontFamily} ${body.fontSize}px, line ${body.fontSize * body.lineHeight}px');
  print('accent #${accent.toRadixString(16)}, radius $radius');
}
```

In Flutter, wrap a color in `Color(Oito2ColorTokens.accentBlue)`.

## License

GPL-3.0 — see [LICENSE](LICENSE).
