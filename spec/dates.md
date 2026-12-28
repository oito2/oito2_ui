# Dates and times

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

How calendars, date fields and time fields write dates and times, and how the fields read what the user types. A date is a day of the Gregorian calendar from year 1 to year 9999, and a time is an hour and a minute; neither has a time zone.

Locale rules, common to every section:

1. A locale is given and compared as in [Formatting](format.md) (rule 1 there). SDKs MUST support `en` and `pt-BR`.
2. The words (names of months and days, AM and PM) MUST come from the [text catalog](l10n.md), in the catalog locale its [fallback](l10n.md#locale-fallback) gives.
3. The formats below are those of `en` and of the locales whose language is `pt`. For any other locale, the order of the parts, the separators and the clock SHOULD follow the CLDR data of that locale; when the SDK does not have them, they MUST be those of `en`. The vectors use the tag `xx` for such an unknown locale.

## Date formats

Writes a date in one of three formats: compact, for fields; full, for assistive technologies; and month and year, for the heading of a calendar.

Vectors: [conformance/dates/format-date.json](../conformance/dates/format-date.json)

**Input**

- `locale`: the locale tag.
- `date`: the date, as `YYYY-MM-DD`.
- `format`: `compact`, `full` or `monthYear`.

**Output**

- `expected`: the text.

**Rules**

1. `compact` MUST be the month, the day and the year in `en`, and the day, the month and the year in `pt`, joined by `/`. The month and the day have two digits and the year four, with leading zeros, as the hint of the field shows (the text `dateHint`): `11/09/2026` in `en` and `09/11/2026` in `pt-BR` for November 9. With four digits, a year before 100 reads back as itself ([Reading a date](#reading-a-date) rule 3).
2. `full` MUST be the text `fullDate`, with the names of the day and the month from `weekdayName` and `monthName`: `Monday, November 9, 2026`, `segunda-feira, 9 de novembro de 2026`.
3. `monthYear` MUST be the text `monthYear`, with the name of the month from `monthName`: `November 2026`, `novembro de 2026`.
4. In `full` and `monthYear`, the day and the year have no leading zeros.

Reference implementation: none yet.

## Reading a date

Reads the text of a date field.

Vectors: [conformance/dates/parse-date.json](../conformance/dates/parse-date.json)

**Input**

- `locale`: the locale tag.
- `text`: the text of the field.
- `referenceYear`: the current year, which places a year written with one or two digits.

**Output**

- `expected`: the date, as `YYYY-MM-DD`, or null when the text is not a date.

**Rules**

1. The text, trimmed, MUST be three groups of one or more ASCII digits separated by `/`, with nothing else, in the order of the `compact` format of the locale. Leading zeros don't matter in the day and the month.
2. A year written with one or two digits MUST be the year with those last digits from 80 years before `referenceYear` to 19 years after it. In 2026, `45` is 2045 and `46` is 1946.
3. A year written with three or more digits MUST be used as written, so `0026` is the year 26.
4. The year MUST be from 1 to 9999, and the date MUST exist in the calendar; any other text gives null, February 29 of a common year included.

A field shows the text `invalidDate` for a text that is not a date, and `dateOutOfRange` for a date outside the limits the app sets.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/entries.dart`, `Oito2DateEntry.parseDate`

## Time format

Writes a time of the day.

Vectors: [conformance/dates/format-time.json](../conformance/dates/format-time.json)

**Input**

- `locale`: the locale tag.
- `time`: the time, as `HH:MM` on the 24-hour clock.
- `use24Hour`: whether the system or the app asks for the 24-hour clock.

**Output**

- `expected`: the text.

**Rules**

1. With `use24Hour`, and always in `pt`, the text MUST be the hour from 00 to 23 and the minute, both with two digits, joined by `:`, such as `09:30`.
2. Otherwise, in `en`, the text MUST be the hour from 1 to 12 without a leading zero, `:`, the minute with two digits, one space (U+0020) and the text `timeAm` before noon or `timePm` from noon on. Midnight is `12:00 AM` and noon is `12:00 PM`.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/entries.dart`, `Oito2TimeEntry` (through `formatTimeOfDay` of the framework's `MaterialLocalizations`)

## Reading a time

Reads the text of a time field, on either clock, whatever the locale writes.

Vectors: [conformance/dates/parse-time.json](../conformance/dates/parse-time.json)

**Input**

- `locale`: the locale tag.
- `text`: the text of the field.

**Output**

- `expected`: the time, as `HH:MM` on the 24-hour clock, or null when the text is not a time.

**Rules**

1. The text MUST be, in this order: an optional marker, an hour of one or two ASCII digits, a separator (`:`, `.`, `h` or `H`), a minute of exactly two ASCII digits and an optional marker. White space MAY surround each part. A marker holds no ASCII digit.
2. A marker MUST be compared in lower case, without its white space and dots, so `P.M.` and `p m` are `pm`. A marker with nothing left counts as absent.
3. The marker MUST be `a`, `am` or the text `timeAm` of the locale for the hours before noon, and `p`, `pm` or the text `timePm` for the hours from noon on. Any other marker, or a marker on both sides, gives null.
4. Without a marker, the hour MUST be from 0 to 23. With one, it MUST be from 1 to 12, and 12 is the first hour of its half: `12:30 AM` is 00:30 and `12:30 PM` is 12:30. The minute MUST be from 0 to 59. Any other number gives null.
5. An SDK MAY refuse a text longer than 32 characters without reading it.

A field shows the text `invalidTime` for a text that is not a time.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/entries.dart`, `Oito2TimeEntry.parseTime`

## Week numbers

The number a calendar shows beside each week, and the day its weeks start on.

Vectors: [conformance/dates/week-number.json](../conformance/dates/week-number.json)

**Input**

- `date`: the date, as `YYYY-MM-DD`.

**Output**

- `expected`: the number of the week that holds the date, from 1 to 53.

**Rules**

1. The number MUST be that of ISO 8601, in every locale: weeks go from Monday to Sunday, and week 1 is the week that holds the first Thursday of the year. So the first days of January can be in week 52 or 53 of the year before, and the last days of December in week 1 of the next year.
2. The first column of a calendar MUST be the first day of the week of the locale, `firstDayOfWeekIndex` of [Week schedule day order](widgets.md#week-schedule-day-order), unless the app sets another day.
3. A row of a calendar whose weeks do not start on Monday holds days of two ISO weeks. Its number MUST be that of its Thursday, the ISO week most of its days belong to.
4. The number is shown under the heading `weekNumberHeading` and read by assistive technologies with the text `weekNumber`.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/calendar.dart`, `oito2IsoWeekNumber`
