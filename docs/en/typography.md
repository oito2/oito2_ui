# Typography

🌐 **Language:** English · [Português](../pt-br/typography.md)

Values: [`typography` tokens](tokens.md#typography).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/guide-typography-dark.svg">
  <img alt="The type scale in Inter, from displayLarge to labelSmall, and code in JetBrains Mono" src="../img/guide-typography-light.svg" width="100%">
</picture>

## Typefaces

| Typeface | Token | Use |
|---|---|---|
| **Inter** | `typography.fontFamily.ui` | All interface text |
| **JetBrains Mono** | `typography.fontFamily.mono` | Code, identifiers, paths and other data that must line up character by character |
| System fallback | `typography.fontFamily.fallback` | Glyphs Inter lacks, such as other scripts: Ubuntu, Cantarell, Roboto, Segoe UI, SF Pro Text, Noto Sans |

SDKs bundle Inter and JetBrains Mono so the app looks the same everywhere. An app MAY set its text in another family; the sizes, weights and fallback stay the same. The brand typeface (Michroma) is not part of the interface.

## Scale

The scale has fifteen text styles (`typography.scale.*`). These are the ones an interface uses most:

| Role | Style | Size / line height | Weight |
|---|---|---|---|
| Page title | `titleLarge` | 22 / 28 | 600 |
| Section title | `titleMedium` | 15 / 22 | 600 |
| Body | `bodyMedium` | 14 / 20 | 400 |
| Small body | `bodySmall` | 13 / 18 | 400 |
| Labels of buttons and fields | `labelLarge` | 14 / 20 | 600 |
| Caption | `labelSmall` | 12 / 16 | 500 |
| Code | `typography.fontFamily.mono`, `typography.fontSize.mono`, `typography.codeLineHeight` | 12 / 18 | 400 |

The display and headline styles are for the few places that need large text, such as a welcome screen or an empty page.

- Use weight 600 (`typography.fontWeight.emphasis`) for titles and emphasis; don't use bold body text for structure, use a title style.
- Body text has no extra letter spacing.
- Keep one page title per page.
- The `typography.fontSize.*` tokens are shortcuts to the sizes of the scale: `pageTitle` is the size of `titleLarge`, `sectionTitle` of `titleMedium`, `bodyLarge`, `bodyMedium` and `bodySmall` of the styles of the same names, and `caption` of `labelSmall`. The scale refers to them, so each size has one value. `mono` is the size of code.

## Numbers

Numbers that sit in columns or change in place use **tabular figures**, so every digit has the same width: table cells, counters, timers, page numbers and number fields. Numbers in a table column align at the end.

## Text scale

The text follows the system text scale. Layouts MUST keep working when text grows: let rows grow in height, wrap or truncate with an ellipsis and a tooltip, and never clip text.
