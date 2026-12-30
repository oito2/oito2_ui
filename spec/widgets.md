# Widget rules

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

These rules are the pure computations behind several widgets: they take plain values and return plain values, so every SDK can check them against the conformance vectors. When a vector file declares a `tolerance`, every number in `expected` is compared with an absolute tolerance of that value; enum names, strings, booleans, integers and indexes are compared exactly.

## Information severity

Every information type (used by info boxes, badges and alerts) has a severity, an integer that orders the types by urgency. Alert stacks sort by it.

Vectors: [conformance/widgets/info-severity.json](../conformance/widgets/info-severity.json)

**Input**

- `type`: one of `information`, `success`, `warning`, `danger`, `important`.

**Output**

- `expected`: the severity, an integer from 0 to 4.

**Rules**

1. The severity MUST be: `danger` 4, `warning` 3, `important` 2, `information` 1, `success` 0.
2. A higher severity MUST mean a more urgent type. No two types share a severity.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/info.dart`, `Oito2InfoType.severity`

## Alert stack

An alert stack shows a column of alerts ordered by urgency, at most a given number of them, with a button below that reveals the others and hides them again. This rule decides which alerts show, in which order, and how many the button reveals. Alerts that are being dismissed (shrinking out) still show while they leave but no longer take a place.

Vectors: [conformance/widgets/alert-stack.json](../conformance/widgets/alert-stack.json)

**Input**

- `types`: the information types of the alerts (names as in [Information severity](#information-severity)), in the order the alerts were added. The index of an alert is its position in this list.
- `maxVisible`: how many alerts show when the stack is collapsed; a positive integer (the widget default is 3).
- `expanded`: whether the user expanded the stack to show every alert.
- `leaving`: the indexes of the alerts that are shrinking out, in ascending order (a set; order carries no meaning).

**Output**

- `visible`: the indexes of the alerts that show, in display order (top to bottom).
- `hidden`: how many alerts the button below the stack reveals; 0 when the button does not show.

**Rules**

1. The alerts MUST be sorted by the severity of their type, highest first. Alerts of equal severity MUST keep the order they were added in (ascending index). The sort is therefore total and deterministic.
2. Walk the sorted alerts in order, keeping a counter `count` that starts at 0. For each alert:
   1. The alert fits when `expanded` is true or `count < maxVisible`, evaluated before the counter changes for this alert.
   2. If the alert is not in `leaving`, increment `count` by 1. A leaving alert does not increment it.
   3. If the alert fits, append its index to `visible`.
3. `hidden` MUST be `max(0, count - maxVisible)`, where `count` is the final counter, that is, the number of alerts not in `leaving`. This value does not depend on `expanded`: an expanded stack reports the same `hidden` as the collapsed one, so the button stays to collapse it again.
4. Consequences of rule 2 that implementations MUST reproduce:
   - A leaving alert sorted before the cut shows and lets one more alert after it show, so `visible` can hold more than `maxVisible` indexes.
   - A leaving alert sorted after the cut does not show.
   - A leaving alert never counts towards `hidden`.
5. When `types` is empty, `visible` MUST be empty and `hidden` MUST be 0.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/alert.dart`, `Oito2AlertStack.arrange`

## Table sort cycle

Activating the header of a sortable column in a data table cycles that column through ascending, descending and unsorted. This rule returns the table's next sort from its current sort and the activated column.

Vectors: [conformance/widgets/sort-cycle.json](../conformance/widgets/sort-cycle.json)

**Input**

- `current`: the current sort, or `null` when the table is not sorted. A sort is an object with `column` (the column id, a string) and `direction` (`ascending` or `descending`).
- `activated`: the id of the column whose header was activated.

**Output**

- `expected`: the next sort, an object with `column` and `direction`, or `null` for unsorted.

**Rules**

1. When `current` is `null`, or `current.column` differs from `activated`, the next sort MUST be `activated` in `ascending` direction. The previous column's direction plays no part.
2. When `current.column` equals `activated` and `current.direction` is `ascending`, the next sort MUST be `activated` in `descending` direction.
3. When `current.column` equals `activated` and `current.direction` is `descending`, the next sort MUST be `null`.
4. Column ids MUST be compared as exact strings.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/data_table.dart`, `Oito2DataTable.nextSort`

## Usage bar

A usage bar shows an amount used over a quota, such as storage over a disk size. This rule computes the used fraction and the tone of the bar: neutral, warning or danger, depending on thresholds of the fraction.

Vectors: [conformance/widgets/usage-bar.json](../conformance/widgets/usage-bar.json)

**Input**

- `value`: the amount used; any number, including negative values and values above `total`.
- `total`: the quota. The widget default is 1, in which case `value` is itself a fraction.
- `warningAt`: the fraction from which the bar takes the warning tone (widget default 0.7).
- `dangerAt`: the fraction from which the bar takes the danger tone (widget default 0.9).

**Output**

- `fraction`: the used fraction, not clamped.
- `tone`: `warning`, `danger`, or `null` for the neutral tone.

**Rules**

1. When `total <= 0`, `fraction` MUST be 0, whatever `value` is. Otherwise `fraction` MUST be `value / total`.
2. `fraction` MUST NOT be clamped: it is negative for a negative `value` and above 1 when over quota.
3. The tone MUST be decided from the unrounded `fraction`, in this order:
   1. `danger` when `fraction > 1` or `fraction >= dangerAt`;
   2. otherwise `warning` when `fraction >= warningAt`;
   3. otherwise `null`.
4. The thresholds are inclusive: a fraction equal to `warningAt` is `warning` and one equal to `dangerAt` is `danger`.
5. Being over quota (`fraction > 1`) MUST give `danger` even when `dangerAt` is above 1.
6. The thresholds MUST NOT be validated or reordered. Because the danger test comes first, when `dangerAt` is lower than `warningAt` every fraction from `dangerAt` up is `danger`, and the warning tone can only apply to fractions in `[warningAt, dangerAt)`, which is then empty. A `warningAt` of 0 makes every fraction from 0 up at least `warning`.
7. The drawn fill of the bar MUST be the fraction clamped to `[0, 1]`, and 0 when the fraction is not finite. This clamping applies only to drawing; the `fraction` output is never clamped.
8. Numeric outputs are compared with the file's `tolerance`; the tone thresholds themselves are applied with exact comparisons.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/usage_bar.dart`, `Oito2UsageBar.fraction` and `Oito2UsageBar.tone`

## Table column widths

Table columns have either a fixed width or a flexible width that takes shares of the space the fixed columns leave, never below a minimum. The user may resize columns, which records a width override by column id. This rule returns the width of each column for a given available width.

Vectors: [conformance/widgets/column-widths.json](../conformance/widgets/column-widths.json)

**Input**

- `columns`: the columns, in display order. Each has an `id` (a string, unique in the list) and a `width`, which is one of:
  - `{"fixed": w}`: a fixed width `w >= 0`;
  - `{"flex": f, "min": m}`: a flexible width of `f > 0` shares, at least `m >= 0` wide (the default `min` is 0).
- `available`: the width available to the columns.
- `overrides`: an object mapping column ids to widths set by the user. It MAY hold ids that match no column.

**Output**

- `expected`: the width of each column, in the order of `columns`.

**Rules**

1. A column is overridden when `overrides` holds its id. This applies to fixed and flexible columns alike.
2. Compute two sums over `columns`:
   - `fixedTotal`: for each overridden column, its override; for each other fixed column, its fixed width.
   - `flexTotal`: the `flex` of each flexible column that is not overridden.
3. `free` MUST be `max(0, available - fixedTotal)`.
4. The width of each column MUST be:
   - for an overridden column, its override (it replaces both a fixed width and a flexible spec, and the column's `min` no longer applies);
   - for a fixed column, its fixed width;
   - for a flexible column, `max(min, free * flex / flexTotal)`, computed as `(free * flex) / flexTotal`.
5. Entries of `overrides` whose id matches no column MUST be ignored: they neither add to `fixedTotal` nor change any width.
6. Fixed and overridden widths MUST NOT shrink when they exceed `available`; `free` is then 0 and every flexible column takes its `min`.
7. Minimums are applied per column after the shares are computed. The space a column takes above its share to reach its `min` MUST NOT be taken from the other columns, so the widths MAY add up to more than `available`. For example, a fixed column of 100 and flexible columns of 1 share (min 80) and 3 shares (min 0) in 300 give `[100, 80, 150]`, 330 in all.
8. When `available` is 0 and there are no fixed widths, every flexible column takes its `min`.
9. `flexTotal` is 0 only when no flexible column is left without an override; the division in rule 4 then never happens.
10. Widths are compared with the file's `tolerance`.
11. The user resizes a column by [dragging](layout.md#dragging-a-divider) its edge or, when the edge has the focus, with the arrow keys, by 8 pixels per press, the token `layout.columnResizeStep`. A resize MUST NOT make the column narrower than 32 pixels, or than its `min` when that is larger.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/table_column.dart`, `Oito2TableColumn.resolveWidths`

## Table columns

A table may let the user hide, show and move its columns, and keep the first ones in place while the others scroll sideways. The app keeps the choices, by column id.

**Input**

- `columns`: the ids of the columns, as the app declares them.
- `order`: the order of the columns the user chose, by id, or null for the declared one.
- `hidden`: the ids of the hidden columns.
- `firstColumnFixed`: whether the first declared column always shows first, as the names of a tree with columns.

Both lists MAY hold ids that match no column.

### Visible columns

Vectors: [conformance/widgets/visible-columns.json](../conformance/widgets/visible-columns.json)

**Output**

- `expected`: the ids of the columns shown, in order.

**Rules**

1. The columns MUST follow `order`, and then the ones `order` leaves out, as declared. An id that matches no column, or that was already used, MUST be ignored.
2. The columns in `hidden` MUST NOT show. When that hides every column, the first one in the order MUST show.
3. With `firstColumnFixed`, the first declared column MUST show first, whatever `order` and `hidden` say.

### Moving a column

Vectors: [conformance/widgets/column-move.json](../conformance/widgets/column-move.json)

More input:

- `pinned`: how many of the columns shown stay in place, from the first one.
- `column`: the id of the column that moves.
- `gap`: the gap it goes to among the columns shown, from 0, before the first one, to their number, after the last one.

**Output**

- `expected`: the ids of all the columns, hidden ones included, in the new order, or null when the column does not move.

**Rules**

4. At least one column shown MUST NOT be pinned, so there is always something to scroll: when `pinned` is as large as their number, the last one is left out.
5. A pinned column MUST move only among the pinned ones, and the others only after them. Nothing goes before a fixed first column, which does not move.
6. The column MUST go right before the column shown after the gap or, in the last gap, right after the last column shown. The hidden columns keep their places among the others.
7. Both gaps beside the column leave it in place.

These rules have no vectors:

8. With the focus on the header of a column, Alt+Left and Alt+Right MUST move the column one place to that side of the screen, also in a right-to-left layout. The move MUST be announced with the text `movedColumn`, with the position among the columns shown.
9. The context menu of the header MUST offer what the app allows: a checkbox for each column, the items `moveColumnLeft` and `moveColumnRight`, disabled where the column cannot go, and `resetColumns`. The last column shown, a fixed one and one the app does not let hide have the checkbox disabled.
10. Dragging a header with the mouse moves the column, with the line, the scrolling at the edges and Escape as in [Reordering](collections.md#reordering). With touch, the menu moves it.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/table_columns_customization.dart`

## Breadcrumb collapse

A breadcrumb shows the path from the root to the current location as a row of segments separated by chevrons. When the segments do not fit, the segments after the first collapse into a single "…" button that opens a menu with them, as few as needed so the last segments stay visible. When even the first and the last segment do not fit with the button, every segment but the last collapses, and the last one is cut with an ellipsis when it is still too wide. This rule decides which segments collapse and whether the last one is truncated.

Vectors: [conformance/widgets/breadcrumb.json](../conformance/widgets/breadcrumb.json)

**Constants** (the file's `constants`)

- `separatorWidth` = 20: the width of the chevron between two adjacent items of the row. It is not part of a case's input; every case uses this value.
- `buttonWidth` = 28: the width of the "…" button and of the edit button, before any padding to the touch target.
- `editGap` = 4: the gap between the end of the segments and the edit button.
- `minTouchTarget` = 48: the least width of a tap target on touch layouts.

**Input**

- `widths`: the natural width of each segment, from the root (index 0) to the current location (the last index). In the reference widget a segment is `2 * 8` of horizontal padding, plus `16 + 4` when it has an icon (icon size and icon gap), plus the width of its label rounded up to a whole unit; the last segment is measured in its own (current) text style.
- `maxWidth`: the width available to the whole breadcrumb.
- `buttonWidth`: the width the "…" button takes in this layout. A widget MUST pass `max(buttonWidth constant, minimum button width)`: 28 normally, 48 when tap targets are padded to `minTouchTarget`.
- `minSegmentWidth`: the least width of every segment but the last, which are buttons: 0 normally, `minTouchTarget` (48) when tap targets are padded.
- `editWidth`: the width kept free at the end of the row for the edit button and its gap. 0 when the breadcrumb has no edit mode; otherwise the effective `buttonWidth` plus `editGap` (28 + 4 = 32 normally, 48 + 4 = 52 with padded tap targets).

**Output**

- `visible`: the indexes of the segments that show, ascending.
- `collapsed`: the indexes of the segments in the "…" menu, ascending. They always form one contiguous range.
- `lastTruncated`: whether the row is still wider than the space after collapsing, so the last segment is cut with an ellipsis.

**Rules**

1. Let `n` be the number of segments. The laid-out width of segment `i` MUST be `max(widths[i], minSegmentWidth)` for `i < n - 1`, and `widths[n - 1]` for the last segment (the minimum does not apply to it).
2. Let `available = maxWidth - editWidth`.
3. For a collapsed range `[start, end)` (start inclusive, end exclusive; empty when `start == end`), the row width `W(start, end)` MUST be computed as:
   1. the sum of the laid-out widths of the segments outside the range, counting them as items;
   2. plus `buttonWidth`, counted as one more item, when the range is not empty;
   3. plus `(items - 1) * separatorWidth`, where `items` is the number of items counted.
4. The range MUST be chosen as follows, taking the first that applies:
   1. If `n < 2`, or `W(0, 0) <= available`, nothing collapses: the range is `[0, 0)`. A single segment never collapses, however wide.
   2. Otherwise, for `end` from 2 up to `n - 1` inclusive, in increasing order, the first `end` with `W(1, end) <= available` gives the range `[1, end)`: segment 0 and segments `end` to `n - 1` stay visible.
   3. Otherwise the range is `[0, n - 1)`: only the last segment stays visible, after the "…" button.
5. `lastTruncated` MUST be `n > 0 and W(start, end) > available` for the chosen range. It is `false` for an empty list.
6. Every comparison with `available` is inclusive on the fitting side: a row exactly as wide as `available` fits.
7. `visible` MUST list the indexes outside the chosen range and `collapsed` the indexes inside it, both ascending. The "…" button is drawn in the place of the first collapsed segment.
8. Worked examples with `buttonWidth` 28 and no minimum or edit width, for three segments of 100: at `maxWidth` 340 the row `100 + 100 + 100 + 2 * 20 = 340` fits; at 339 the range `[1, 2)` gives `100 + 100 + 28 + 2 * 20 = 268`, which fits; at 148 rule 4.2 has no candidate that fits, so the range is `[0, 2)` with `100 + 28 + 20 = 148`, not truncated; at 120 the same range is truncated. With padded tap targets (`buttonWidth` 48, `minSegmentWidth` 48, `editWidth` 52), segments `[10, 10, 100]` in 196 lay out as `[48, 48, 100]` in `available` 144: `W(0, 0) = 236`, `W(1, 2) = 236`, so the range is `[0, 2)` with `W = 168 > 144`, truncated.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/breadcrumb.dart`, `Oito2Breadcrumb.collapse` (inputs derived in `_Oito2BreadcrumbState._collapsed`)

## Week schedule index

A week schedule grid edits a value for each time slot of each day of the week. The schedule is a flat list of `7 * slotsPerDay` values, day after day. This rule returns the position in that list of a given day and slot.

Vectors: [conformance/widgets/week-schedule-index.json](../conformance/widgets/week-schedule-index.json)

**Input**

- `day`: the day of the week, from 0 (Monday) to 6 (Sunday).
- `slot`: the slot of the day, from 0 to `slotsPerDay - 1`.
- `slotsPerDay`: how many slots a day has, a positive integer: 24 (hours) by default, 48 for half hours, for example.

**Output**

- `expected`: the index in the schedule list, an integer.

**Rules**

1. The index MUST be `day * slotsPerDay + slot`.
2. Days MUST count from Monday 0 to Sunday 6, independently of the locale's first day of the week; the locale only changes the order of the rows (see [Week schedule day order](#week-schedule-day-order)).
3. The inputs are expected within their ranges; the rule does not validate them.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/week_schedule_grid.dart`, `Oito2WeekScheduleGrid.indexOf`

## Week schedule day order

A week schedule grid shows one row per day, starting at the first day of the week of the locale. This rule returns the locale's first day of the week and the day shown on each of the seven rows.

Vectors: [conformance/widgets/week-schedule-day-order.json](../conformance/widgets/week-schedule-day-order.json)

**Input**

- `locale`: a locale tag such as `en`, `en-GB` or `pt-BR`.

**Output**

- `firstDayOfWeekIndex`: the first day of the week of the locale, counted from Sunday 0 to Saturday 6.
- `days`: seven day numbers, one per row from the top row (row 0) to the bottom row (row 6). Each is a day in the schedule's numbering, Monday 0 to Sunday 6.

**Rules**

1. The two numberings differ and MUST NOT be mixed: `firstDayOfWeekIndex` counts from Sunday 0; `days` counts from Monday 0, as the schedule does.
2. `firstDayOfWeekIndex` MUST come from the locale's week data in the Unicode CLDR. The reference implementation reads the first day of the week of the locale's date symbols (counted from Monday 0, as CLDR data is exposed by the `intl` package) and converts it as `(firstDay + 1) % 7`. A locale without its own week data takes the CLDR world default (territory `001`), Monday, so `xx` gives 1. The vectors fix: `en` 0 (Sunday), `en-GB` 1 (Monday), `pt-BR` 0 (Sunday), `pt-PT` 0 (Sunday), `de` 1 (Monday), `ar-EG` 6 (Saturday), `xx` 1 (Monday).
3. The day on row `row` MUST be `(firstDayOfWeekIndex + row + 6) % 7`, for `row` from 0 to 6. So a Sunday-first locale gives `[6, 0, 1, 2, 3, 4, 5]` and a Monday-first locale gives `[0, 1, 2, 3, 4, 5, 6]`.
4. The value of a cell on row `row` at slot `slot` MUST be read from and written to the schedule index of `(days[row], slot)`, as given by [Week schedule index](#week-schedule-index).

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/week_schedule_grid.dart`, `Oito2WeekScheduleGrid.dayOfRow`

## Sparkline statistics

A sparkline draws a small line chart of a series of numbers. Its accessible summary states the minimum, the maximum, the last value and the trend of the series. This rule computes those statistics, skipping values that are not finite, and the summary text in English and Brazilian Portuguese.

Vectors: [conformance/widgets/sparkline.json](../conformance/widgets/sparkline.json)

**Constants** (the file's `constants`)

- `defaultTrendThreshold` = 0.1: the trend threshold when the caller sets none, a tenth of the range of the values. Every case states its `trendThreshold` explicitly.

**Input**

- `values`: the series, in order. Each item is a number, or one of the strings `"NaN"`, `"Infinity"` and `"-Infinity"`, which stand for the non-finite values NaN, positive infinity and negative infinity. The summary rules cover finite values whose absolute value is below 10^18; the summary of a larger value is not defined.
- `trendThreshold`: the fraction of the range of the values that the change from the first to the last value must exceed to count as a trend.

**Output**

- `stats`: `null` when no value is finite; otherwise an object with:
  - `count`: the number of finite values;
  - `min`, `max`: the lowest and highest finite values;
  - `first`, `last`: the first and last finite values;
  - `minIndex`, `maxIndex`: the positions in `values` of the first occurrence of `min` and of `max`;
  - `lastIndex`: the position in `values` of `last`;
  - `trend`: `rising`, `steady` or `falling`.
- `summary`: an object with the summary text for `en` and for `pt-BR`.

**Rules**

1. Values that are not finite (NaN and both infinities) MUST be skipped: they count for nothing, and they never become `min`, `max`, `first` or `last`. Positions (`minIndex`, `maxIndex`, `lastIndex`) are still positions in the full `values` list, skipped items included.
2. When no value is finite (including an empty list), `stats` MUST be `null`.
3. The finite values MUST be scanned in order. The first one sets `first`, `min` and `max`, and `minIndex` and `maxIndex` to its position. Each later one replaces `min` (and `minIndex`) only when it is strictly lower than the current `min`, and replaces `max` (and `maxIndex`) only when it is strictly higher than the current `max`. On ties the earliest position therefore wins. Every finite value sets `last` and `lastIndex`.
4. The trend MUST be computed from `first`, `last`, `min` and `max`:
   1. Let `range = max - min`. When `range` is not greater than 0 (one value, or all values equal), the trend is `steady`.
   2. Otherwise let `change = last - first` and `limit = trendThreshold * range`. The trend is `rising` when `change > limit`, `falling` when `change < -limit`, and `steady` otherwise. Both comparisons are strict: a change exactly equal to the limit is `steady`.
   3. A `trendThreshold` of 0 makes any increase `rising` and any decrease `falling`.
5. The summary MUST be:
   - when `stats` is `null`: `en` "No data", `pt-BR` "Sem dados";
   - when `count` is 1: `en` "Value {last}", `pt-BR` "Valor {last}";
   - otherwise: `en` "Minimum {min}, maximum {max}, last {last}, {trend}", `pt-BR` "Mínimo {min}, máximo {max}, último valor {last}, {trend}", where `{trend}` is, for `rising`, `steady` and `falling`: `en` "rising", "steady", "falling"; `pt-BR` "em alta", "estável", "em queda".
6. Each number in the summary MUST be formatted with the locale's decimal pattern `#,##0.###`:
   - at least one integer digit and at most three fraction digits, rounding the magnitude to the nearest multiple of 0.001 (ties away from zero); trailing fraction zeros and a trailing decimal separator are dropped, so a whole number has no fraction part (5 is "5", 5.4 is "5.4", 1.25 is "1.25");
   - the integer part grouped by thousands;
   - `en`: decimal separator "." and group separator ","; `pt-BR`: decimal separator "," and group separator "." (1499.75 is "1,499.75" in `en` and "1.499,75" in `pt-BR`);
   - a negative number starts with "-" (U+002D HYPHEN-MINUS): -1.5 is "-1.5" in `en` and "-1,5" in `pt-BR`; a number that rounds to zero, such as -0.0004, has no sign and reads "0".
7. Numeric fields of `stats` are compared with the file's `tolerance`; `count`, the indexes, `trend` and the summary strings are compared exactly.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/sparkline.dart`, `Oito2SparklineStats.of`, `Oito2SparklineStats.trendOf` and `Oito2SparklineStats.describe` (strings in `packages/oito2_ui/lib/src/l10n/oito2_localizations.dart`)

## Pagination items

A pagination shows a button for some of its pages and an ellipsis for the ones it leaves out. The number of items does not change with the page, so the buttons stay in place while the user moves through the pages.

Vectors: [conformance/widgets/pagination.json](../conformance/widgets/pagination.json)

**Input**

- `page`: the current page, from 1 to `count`.
- `count`: the number of pages.
- `siblingCount` (`s`): the pages shown on each side of the current one, 0 or more; 1 by default.
- `boundaryCount` (`b`): the pages always shown at each end, 0 or more; 1 by default.

**Output**

- `expected`: the items in order, each a page number, or null for an ellipsis.

**Rules**

1. With a `count` of 0 or less, the list MUST be empty.
2. When `count` is at most `2b + 2s + 3`, every page MUST show.
3. Otherwise the list MUST have `2b + 2s + 3` items, in this order:
   1. the pages from 1 to `b`;
   2. null when `start` is above `b + 2`, otherwise the page `b + 1`;
   3. the pages from `start` to `end`;
   4. null when `end` is below `count - b - 1`, otherwise the page `count - b`;
   5. the pages from `count - b + 1` to `count`.
4. `start` is `page - s`, at most `count - b - 2s - 1` and then at least `b + 2`. `end` is `page + s`, at least `b + 2s + 2` and then at most `count - b - 1`.
5. An ellipsis therefore never stands for a single page.
6. After the user activates the button of a page, the focus MUST stay on the button of that page, wherever it moves to in the list, and not on the position it had. A second Enter therefore never goes to another page.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/pagination.dart`, `oito2PaginationItems`

## Avatar fallback

What an avatar shows while it has no picture: the initials of the name over an accent color picked from the name, so a person keeps the same color in every app.

Vectors: [conformance/widgets/avatar.json](../conformance/widgets/avatar.json)

**Constants** (the file's `constants`)

- `accents`: the names of the accents (`color.accent.*`), in the order rule 5 counts them.

**Input**

- `name`: the name.

**Output**

- `initials`: the initials, empty when the name is blank.
- `color`: the name of the accent, or null when the name is blank.

**Rules**

1. The words of a name are its parts separated by white space.
2. The initials MUST be the first character of the first word and, when there is more than one word, the first character of the last one. A character here is an extended grapheme cluster (UAX #29), so a letter keeps its combining accents and an emoji sequence stays whole. Punctuation counts as a character.
3. The initials MUST be in upper case, with the simple Unicode uppercase mapping (`UnicodeData.txt`) of each code point: `é` becomes `É`, and `ß`, which has no such mapping, stays `ß`. This replaces the ASCII-only upper case of the [conventions](README.md#conventions).
4. The hash of a name starts at 0. For each UTF-16 code unit `u` of the name as given, spaces included, it becomes `(hash * 31 + u)` with only its lowest 31 bits kept (`& 0x7FFFFFFF`).
5. The color MUST be the accent at the position `hash mod 6` of `accents`, counted from 0. The initials take the [foreground](color.md#foreground-for-a-background) of that color.
6. A blank name shows an icon over `surfaceContainerHighest` instead.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/avatar.dart`, `oito2Initials` and `Oito2Avatar`

## Tour card

A guided tour highlights a part of the window, the target, and explains it in a card beside it, with an arrow that points to the target. This rule decides on which side of the target the card opens and where.

Vectors: [conformance/widgets/tour-placement.json](../conformance/widgets/tour-placement.json)

**Input**

- `available`: the size of the window's content, `width` and `height`.
- `target`: the highlighted rectangle: `left`, `top`, `width` and `height`. It MAY lie partly outside the window.
- `card`: the size of the card, `width` and `height`, measured within the available size less `margin` on each edge.
- `placement`: the side the step asks for: `top`, `bottom`, `start` or `end`.
- `rightToLeft`: whether the text reads from right to left, which makes `start` the right side.

The `constants` of the suite are `gap`, 9, the distance between the target and the card, arrow included, and `margin`, 8, the space kept free at the edges of the window.

**Output**

- `expected`: `side`, the side of the target the card is on (`top`, `bottom`, `left` or `right`), or null when it is on none; and `left` and `top`, the position of the card.

**Rules**

1. The card fits on a side when its size along that axis is at most the room between the target and the edge of the window, less `gap` and `margin`.
2. The card MUST open on the first side where it fits, tried in this order: the side of `placement`, the opposite one, and then the two others, `end` before `start` and `bottom` before `top`.
3. Beside the target, the card MUST be at `gap` from it and centered on it along the other axis, then moved as little as needed to keep `margin` free at the edges.
4. When the card fits on no side, it MUST be centered in the window, over the target, without the arrow.
5. The card MUST NOT be made smaller to fit on a side.
