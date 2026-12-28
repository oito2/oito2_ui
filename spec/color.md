# Color and contrast

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

These rules measure the contrast between two colors and adjust a color until it reaches a contrast target. The color schemes in [schemes.md](schemes.md) are built on them.

Colors in these rules are sRGB colors. A color read from a `#RRGGBB` string has the channels `R/255`, `G/255` and `B/255`, each a real number from 0 to 1, where `R`, `G` and `B` are the 8-bit values of the string. Some colors produced by the schemes have channels that are not multiples of 1/255 (see [schemes.md](schemes.md#base-schemes)); the rules below take such channels as they are unless a rule says to quantize them. All arithmetic is IEEE 754 double precision. The vectors give opaque colors only; the rules that mention alpha describe what an SDK does with a color that carries one.

## Contrast ratio

The contrast ratio tells how far apart two colors are in perceived lightness, from 1 (the same luminance) to 21 (black against white). It follows the WCAG 2 definition of relative luminance and contrast ratio, with the linearization threshold the reference implementation uses.

Vectors: [conformance/color/contrast-ratio.json](../conformance/color/contrast-ratio.json)

**Input**

| Field | Format | Meaning |
|---|---|---|
| `a` | `#RRGGBB` | First color |
| `b` | `#RRGGBB` | Second color |

**Output**

A number: the contrast ratio, from 1 to 21.

**Rules**

1. The relative luminance `L` of a color with channels `r`, `g`, `b` (each from 0 to 1) MUST be `L = 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)`.
2. The linearization of a channel `c` MUST be `lin(c) = c / 12.92` when `c <= 0.03928`, and `lin(c) = ((c + 0.055) / 1.055) ^ 2.4` otherwise. The threshold is `0.03928`, not the `0.04045` of the sRGB standard; the two differ only for 8-bit values that never fall between them, but an implementation MUST use `0.03928` so that unquantized channels give the same result.
3. The alpha channel MUST be ignored: every color is measured as if it were opaque.
4. With `La` and `Lb` the luminances of `a` and `b`, the ratio MUST be `(max(La, Lb) + 0.05) / (min(La, Lb) + 0.05)`. The ratio is symmetric: swapping `a` and `b` gives the same value.
5. The ratio of a color with itself MUST be exactly 1, and the ratio of `#000000` and `#FFFFFF` MUST be 21 (within the tolerance).
6. Results are compared with the absolute tolerance of the suite (`tolerance`, 1e-9).

The minimum ratio of a color against a list of backgrounds, used by [Ensuring a contrast target](#ensuring-a-contrast-target), is the lowest ratio between the color and any background of the list; it MUST start at 21, so an empty list gives 21.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/contrast.dart, `Oito2Contrast.ratio` and `Oito2Contrast.minRatio` (luminance from the framework's `Color.computeLuminance`).

## Foreground for a background

Picks the text color, black or white, that reads best on a background. The schemes use it for the text on fills whose color is given, such as the primary fill of a preset and the error fill.

Vectors: [conformance/color/foreground-for.json](../conformance/color/foreground-for.json)

**Input**

| Field | Format | Meaning |
|---|---|---|
| `background` | `#RRGGBB` | The background color |

**Output**

A color, `#000000` or `#FFFFFF`.

**Rules**

1. The result MUST be `#000000` when the [contrast ratio](#contrast-ratio) of `#000000` and `background` is greater than or equal to the contrast ratio of `#FFFFFF` and `background`, and `#FFFFFF` otherwise.
2. A tie MUST resolve to `#000000`.
3. The result is always opaque, whatever the alpha of `background`.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/contrast.dart, `Oito2Contrast.foregroundFor`.

## Ensuring a contrast target

Returns the color closest to a given color, in HSL lightness, that reaches a contrast target against every color of a list of backgrounds. It keeps the hue and the saturation, so an accent stays recognizable while becoming readable. The schemes use it for every text, outline and syntax color, for the primary fill of the base scheme and for the chrome surfaces.

Vectors: [conformance/color/contrast-ensure.json](../conformance/color/contrast-ensure.json)

**Input**

| Field | Format | Meaning |
|---|---|---|
| `color` | `#RRGGBB` | The color to adjust |
| `backgrounds` | array of `#RRGGBB` | The colors the result is measured against; duplicates and order do not matter |
| `target` | number | The minimum contrast ratio to reach, such as 3, 4.5 or 7 |

**Output**

A color, `#RRGGBB`.

**Rules**

1. Let `min(x)` be the minimum [contrast ratio](#contrast-ratio) of a color `x` against `backgrounds` (21 when the list is empty). A color satisfies the target when `min(x) >= target`.
2. When `color` satisfies the target, the result MUST be `color` itself, unchanged and unquantized.
3. Otherwise the implementation MUST convert `color` to HSL as follows. First quantize each channel to 8 bits, `round(c * 255)` (rounding half away from zero, clamped to 0..255), and divide by 255, giving `r`, `g`, `b`. With `max` and `min` the largest and smallest of them and `delta = max - min`:
   - lightness `L = (max + min) / 2`;
   - saturation `S = 0` when `max == min`, else `S = clamp(delta / (1 - |2L - 1|), 0, 1)`;
   - hue `H = 0` when `delta == 0`; else, checking in this order, `H = 60 * (((g - b) / delta) mod 6)` when `max == r`, `H = 60 * ((b - r) / delta + 2)` when `max == g`, and `H = 60 * ((r - g) / delta + 4)` when `max == b`, where `mod` returns a result from 0 (inclusive) to 6 (exclusive).
4. The search MUST try, for `step` from 1 to 200 inclusive, first the darker lightness `L - step * 0.005` and then the lighter lightness `L + step * 0.005`, computed as `L + (sign * step) * 0.005` with `sign` -1 then +1. A lightness below 0 or above 1 MUST be skipped; 0 and 1 themselves are tried.
5. Each candidate MUST keep `H` and `S` and use the new lightness `L'`, converted back to 8-bit RGB as follows: `C = (1 - |2L' - 1|) * S`, `X = C * (1 - |((H / 60) mod 2) - 1|)`, `m = L' - C / 2`; `(r', g', b')` is `(C, X, 0)` when `H < 60`, `(X, C, 0)` when `H < 120`, `(0, C, X)` when `H < 180`, `(0, X, C)` when `H < 240`, `(X, 0, C)` when `H < 300`, and `(C, 0, X)` otherwise; each channel is `round((v + m) * 255)`, rounding half away from zero.
6. The candidate MUST keep the alpha of `color`.
7. The result MUST be the first candidate, in the order of rule 4, that satisfies the target. At equal distance the darker candidate wins.
8. When no candidate satisfies the target, the result MUST be `#000000` when `min(#000000) >= min(#FFFFFF)`, and `#FFFFFF` otherwise. This fallback is opaque.
9. With an empty `backgrounds` list, `min` is 21, so a target of 21 or less is always satisfied and the result is `color`.
10. Results compare exactly as `#RRGGBB` strings.

For example, `#008CFF` against `#FFFFFF` with target 4.5 has a ratio of about 3.39. Its HSL form is H ≈ 207.06, S = 1, L = 0.5; the search darkens it until `#0077D9` (L = 0.425, step 15) reaches the target, which is the primary fill of the base scheme with the blue accent.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/foundation/contrast.dart, `Oito2Contrast.ensure` (HSL conversion from the framework's `HSLColor.fromColor` and `HSLColor.toColor`).

## Writing a color

Writes a color as the hexadecimal text a color picker shows and copies.

Vectors: [conformance/color/format-hex.json](../conformance/color/format-hex.json)

**Input**

- `red`, `green`, `blue`, `alpha`: the channels, from 0 to 1.
- `withAlpha`: whether the text may hold the opacity.

**Output**

The text, a string.

**Rules**

1. Each channel `c` MUST be the integer nearest to `c * 255`, half away from zero, in two upper-case hexadecimal digits.
2. The text MUST be `#` and the red, green and blue channels.
3. The alpha channel MUST follow when `withAlpha` is true and `alpha` is below 1, even when it rounds to `FF`. Otherwise it is left out.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/color_picker.dart`, `oito2ColorToHex`

## Reading a color

Reads the hexadecimal text of a color field.

Vectors: [conformance/color/parse-hex.json](../conformance/color/parse-hex.json)

**Input**

- `text`: the text of the field.

**Output**

- `expected`: the color, or null when the text is not a color.

**Rules**

1. The text is trimmed, and one `#` at its start MUST be ignored.
2. The rest MUST be 3, 6 or 8 hexadecimal digits, in any letter case; any other text gives null, 4 digits included.
3. Three digits are red, green and blue, each digit doubled: `08F` is `#0088FF`. Six digits are red, green and blue, two digits each. Both are opaque.
4. Eight digits are red, green, blue and alpha, with the alpha last.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/color_picker.dart`, `oito2ColorFromHex`
