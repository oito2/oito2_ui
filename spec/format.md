# Formatting

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

Formatting of byte sizes, compact numbers, relative times, durations and the numbers of a number field. The formatters that take a locale share the locale rules below.

Locale rules, common to every section:

1. A locale is given as a BCP 47 tag, such as `en` or `pt-BR`, compared in lower case with `_` read as `-` (so `pt_BR` and `PT-br` are `pt-BR`). SDKs MUST support `en` and `pt-BR`.
2. Number symbols (decimal separator, grouping separator, minus sign, compact suffixes) come from the locale:

   | Locale | Decimal separator | Grouping separator | Minus sign |
   |---|---|---|---|
   | `en` | `.` | `,` | `-` (U+002D) |
   | `pt-BR` | `,` | `.` | `-` (U+002D) |

3. For a locale other than `en` and `pt-BR`, number symbols SHOULD follow the CLDR data of that locale, looked up by the full tag first and then by its language subtag alone. When neither is known, number formatting MUST fall back to `en`. The vectors use the tag `xx` for such an unsupported locale: its output equals the `en` output.
4. Translated words (relative times) exist in English and Brazilian Portuguese. Any locale whose language subtag is `pt` MUST use the Portuguese words; every other locale, `xx` included, MUST use the English words. A formatter MUST take its words from the text catalog of its own locale ([Texts](l10n.md)) unless the app gives it others, so a formatter created for `pt-BR` uses the Portuguese words without further setup.
5. Unless stated otherwise, "rounding" means rounding half away from zero (2.5 becomes 3, -2.5 becomes -3), computed on IEEE 754 binary64 values.

## Byte sizes

Formats a byte count as a short size with a unit, such as "1.5 kB" or "976.6 KiB", in decimal (SI) or binary (IEC) units, with at most a given number of fraction digits.

Vectors: [conformance/format/bytes.json](../conformance/format/bytes.json)

**Input**

- `locale`: the locale tag.
- `bytes`: the byte count, a signed 64-bit integer (from -2^63 to 2^63 - 1), which may exceed 2^53.
- `units`: `si` (powers of 1000) or `iec` (powers of 1024). The default is `si`.
- `fractionDigits`: the most fraction digits shown, an integer of 0 or more. The default is 1.

**Output**

The formatted size, a string.

**Rules**

1. The unit names MUST be exactly:

   | Index | `si` | `iec` |
   |---|---|---|
   | 0 | `B` | `B` |
   | 1 | `kB` | `KiB` |
   | 2 | `MB` | `MiB` |
   | 3 | `GB` | `GiB` |
   | 4 | `TB` | `TiB` |
   | 5 | `PB` | `PiB` |

2. The base is 1000 for `si` and 1024 for `iec`. The sign is `-` when `bytes` is negative and empty otherwise. The value is the absolute value of `bytes` taken after converting it to a binary64 number, so -2^63 gives 2^63 and never overflows; the unit index starts at 0.
3. While the value is at least the base and the unit index is below 5, the value MUST be divided by the base and the unit index increased by 1. Petabytes (index 5) are the largest unit: larger counts stay in petabytes, such as "5,000 PB".
4. After step 3, when the unit index is between 1 and 4 and the value rounded to `fractionDigits` decimals (`round(value × 10^fractionDigits) / 10^fractionDigits`) is at least the base, the value MUST be divided by the base once more and the unit index increased by 1. So 999950 bytes with one fraction digit read "1 MB", not "1,000 kB".
5. The number of fraction digits shown is 0 when the unit index is 0 (plain bytes never show decimals) and `fractionDigits` otherwise.
6. The value MUST be formatted as a decimal number with that many fraction digits at most:
   - The integer part is `floor(value)`; the fraction part is `value - floor(value)` multiplied by 10^digits and rounded. When that rounding reaches 10^digits, the integer part is increased by 1 and the fraction becomes 0 (0.99995 with one digit reads "1"). Rounding the whole value instead gives another result where the binary64 value is not exact: 1150 bytes are 1.15 kB, whose fraction part is just below 0.15, so they read "1.1 kB", not "1.2 kB".
   - Trailing zeros of the fraction are removed. When no fraction digit remains, the decimal separator is omitted (115.0 reads "115").
   - The integer part has at least one digit and is grouped with the locale's grouping separator: by threes from the right in `en` and `pt-BR` ("4,440.9" in `en`, "4.440,9" in `pt-BR`), and as the CLDR data says in other locales (rule 3 of the locale rules).
7. The result MUST be the sign, the formatted number, one space (U+0020) and the unit name, such as `-1.95 KiB`.
8. A count of 0 MUST read `0 B`.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/format/format.dart, `Oito2Format.bytes`.

## Compact numbers

Formats a number in short form with three significant digits and a scale suffix, such as "1.23K" or "1,23 mil".

Vectors: [conformance/format/compact-number.json](../conformance/format/compact-number.json)

**Input**

- `locale`: the locale tag.
- `value`: the number, integer or fractional, positive or negative, or one of the non-finite values `NaN`, `Infinity` and `-Infinity`. The rules cover finite values whose absolute value is below 10^18 (up to `999999T`); the result for a larger finite value is not defined.

**Output**

The formatted number, a string.

**Rules**

1. The scales and their suffixes MUST be:

   | Scale | `en` | `pt-BR` |
   |---|---|---|
   | 10^3 | `K` | `mil` |
   | 10^6 | `M` | `mi` |
   | 10^9 | `B` | `bi` |
   | 10^12 | `T` | `tri` |

   In `en` the suffix follows the number directly (`1.5M`). In `pt-BR` a no-break space (U+00A0) separates the number from the suffix (`1,5 mi`, with U+00A0).
2. "Rounding to three significant digits" in this section means rounding to three significant digits without ever removing digits of the integer part: 12345 stays 12345, 12.345 becomes 12.3 and 0.012345 becomes 0.0123.
3. The scale MUST be chosen as follows. Let `r` be the absolute value rounded to three significant digits, and start with no scale. For each scale of the table, from 10^3 up: when `r` is below the scale, stop; otherwise the scale becomes the chosen one and `r` becomes `r / scale` rounded to three significant digits, multiplied by the scale. When no scale was chosen, no suffix applies. So 999 reads `999`; 999999 first takes the scale 10^3, where it rounds to 1000 × 10^3, and then the scale 10^6, so it reads `1M` and not `1000K`.
4. With a scale, the absolute value MUST be divided by the scale and rounded to three significant digits; without one, the absolute value itself is rounded to three significant digits.
5. Trailing zeros of the fraction MUST be removed, together with the decimal separator when no fraction digit remains. The decimal separator is the locale's. Digits are never grouped (a value of 1.5 × 10^15 reads `1500T`).
6. A negative value MUST start with the minus sign `-`, before the number (`-4.32K`, `-4,32 mil` with U+00A0). Negative zero is not negative: it reads `0`.
7. Examples that MUST hold: 0 reads `0`; 2.5 reads `2.5` in `en` and `2,5` in `pt-BR`; 1000 reads `1K` and `1 mil` (U+00A0); 1234 reads `1.23K`; 12345 reads `12.3K`.
8. NaN MUST read `NaN`, positive infinity `∞` (U+221E) and negative infinity `-∞`, in every locale.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/format/format.dart, `Oito2Format.compactNumber`.

## Relative times

Describes a time relative to the current time in words, such as "3 minutes ago" or "in 2 days".

Vectors: [conformance/format/relative-time.json](../conformance/format/relative-time.json)

**Input**

- `locale`: the locale tag.
- `offsetSeconds`: the time minus the current time, in whole seconds; negative for the past, positive for the future.

**Output**

The description, a string.

**Rules**

1. The difference MUST be counted in whole seconds, truncated toward zero. Let `s` be its absolute value. The time is in the future when the difference is 0 or more, and in the past otherwise.
2. When `s` is below 45, the result MUST be the "just now" word: `now` in English, `agora` in Portuguese, whatever the direction.
3. Otherwise the count and the unit MUST be, with rounding half away from zero:

   | Condition | Count | Unit |
   |---|---|---|
   | `s` < 2700 (45 minutes) | max(1, round(s / 60)) | minute |
   | `s` < 79200 (22 hours) | round(s / 3600) | hour |
   | `s` < 561600 (6.5 days) | round(s / 86400) | day |
   | `s` < 2592000 (30 days) | round(s / 604800) | week |
   | `s` < 31536000 (365 days) | max(1, round(s / 2592000)) | month |
   | otherwise | round(s / 31536000) | year |

   Months are 30 days and years 365 days. Six and a half days read as one week, not seven days. These thresholds make every count at least 1.
4. The English text MUST be `<n> <unit>` with the unit `minute`, `hour`, `day`, `week`, `month` or `year`, followed by `s` when the count is not 1 (`1 hour`, `2 hours`). A past time MUST read `<text> ago`; a future time `in <text>`.
5. The Portuguese text MUST be `<n> <unit>` with the singular unit when the count is 1 and the plural otherwise:

   | Unit | Singular | Plural |
   |---|---|---|
   | minute | `minuto` | `minutos` |
   | hour | `hora` | `horas` |
   | day | `dia` | `dias` |
   | week | `semana` | `semanas` |
   | month | `mês` | `meses` |
   | year | `ano` | `anos` |

   A past time MUST read `há <text>`; a future time `em <text>`.
6. The count is written with ASCII digits and no grouping.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/format/format.dart, `Oito2Format.relativeTime` (strings in packages/oito2_ui/lib/src/l10n/oito2_localizations.dart, `timeAgo` and `timeFromNow`).

## Durations

Writes the time of a stopwatch or of a countdown, such as `1:05` or `1:00:00`. It is the same in every locale.

Vectors: [conformance/format/duration.json](../conformance/format/duration.json)

**Input**

- `milliseconds`: the time, an integer; negative for a time before the start.
- `tenths`: whether tenths of a second show.
- `countdown`: whether the time is what is left of a countdown.

**Output**

The text, a string.

**Rules**

1. The text MUST be the minutes and the seconds joined by `:`, or, from one hour up, the hours, the minutes and the seconds. The first part has no leading zeros and the others have two digits: `0:07`, `59:59`, `1:00:00`. The hours go on past 24: `100:00:00`.
2. With `tenths`, a `.` and the tenths of a second, one digit, MUST follow the seconds.
3. What does not show is cut off, not rounded: 1999 ms read `0:01`, or `0:01.9` with tenths.
4. A countdown without `tenths` MUST be rounded up to the whole second first, so it reads `0:00` only at its end: 1 ms left reads `0:01`.
5. A negative time MUST start with `-` (U+002D), followed by the text of its absolute value, also when that text is `0:00`.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/timer.dart`, `oito2FormatDuration` and `Oito2TimerText`

## Numbers in a field

Writes the value of a number field, with a fixed number of decimal places.

Vectors: [conformance/format/number.json](../conformance/format/number.json)

**Input**

- `locale`: the locale tag.
- `value`: the number, finite, with an absolute value below 10^15.
- `decimals`: the decimal places, an integer from 0 up.

**Output**

The text, a string.

**Rules**

1. The value MUST be rounded to `decimals` places, half away from zero, on the exact decimal expansion of the binary64 value. With 2 places 0.125 reads `0.13`, and 1.115, whose exact value is just below 1.115, reads `1.11`. Multiplying by a power of ten before rounding gives other results.
2. The text MUST have exactly `decimals` digits after the decimal separator, and no separator when `decimals` is 0.
3. The integer part MUST be grouped by thousands with the grouping separator of the locale.
4. A negative number MUST start with the minus sign of the locale. A number that rounds to zero has no sign.

When the user leaves the field, the number read from its text ([Reading a number](#reading-a-number)) is rounded by rule 1, limited to the minimum and the maximum of the field, and written again. A text that is not a number brings back the last value.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/number_entry.dart`, `Oito2NumberEntry`

## Reading a number

Reads the text of a number field.

Vectors: [conformance/format/parse-number.json](../conformance/format/parse-number.json)

**Input**

- `locale`: the locale tag.
- `text`: the text of the field.

**Output**

- `expected`: the number, or null when the text is not a number.

**Rules**

1. The text, trimmed, MAY start with one sign: `+`, `-` (U+002D) or `−` (U+2212, the minus of tables, which reaches a field by pasting).
2. In the rest, white space and the grouping separator of the locale MUST be ignored wherever they are, so `1,234`, `1 234` and `12,34` are 1234 in `en`. In `pt-BR`, `1.5` is therefore 15.
3. What is left MUST be ASCII digits with at most one decimal separator of the locale, and at least one digit. The digits before or after the separator MAY be missing: `.5` is 0.5 and `5.` is 5 in `en`.
4. Any other text gives null, such as a second sign, an exponent, a percent sign, a currency or the name of a value that is not finite.
5. The number is the binary64 value nearest to the decimal text; zero has no sign.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/number_entry.dart`, `Oito2NumberEntry`
