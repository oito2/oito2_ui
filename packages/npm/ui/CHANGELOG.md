# Changelog

All notable changes to `@oito2/ui` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.10.0] - 2026-12-30

### Added

- Tokens: `motion.delayLongPress`, the time of a long press, and `layout.columnResizeStep`, the distance the edge of a table column moves for each arrow key press.
- Tokens: 18 layout widths, such as `layout.compactBreakpoint` and `layout.drawerWidth`: the widths at which components change form, the drawer, and the largest widths of sheets, popovers, toasts and other panels.
- Text of the OITO2 UI specification 0.10.0: `Strings.paste`, the label of the paste command.

## [0.9.0] - 2026-12-28

### Added

- Tokens for the waits of components: `motion.delayHoverCardOpen`, `motion.delayHoverCardClose`, `motion.delayToast`, `motion.delayCopied` and `motion.delayTypeAhead`.
- Texts of the OITO2 UI specification 0.9.0: the labels of search, copy, confirmation, page, calendar, date and time controls (such as `Strings.search`, `Strings.enterDate` and `Strings.selectTime`), the names of months and days, and the formats of a whole date and of a month and year.
- The types `Month` and `Weekday`, the enums the names of months and days choose on.

## [0.8.1] - 2026-12-26

### Added

- Texts of the OITO2 UI specification 0.8.1: `Strings.labelledValue`, `Strings.valueRange` and `Strings.zoom` (a value with its name, a range of two values and the name of a zoom control), in English and Portuguese.

## [0.8.0] - 2026-12-25

### Changed

- The version follows the OITO2 UI specification 0.8, which adds the focus rules and the selection colors over any background; the API is unchanged.

## [0.7.0] - 2026-12-22

### Added

- `layout.sidebarItemHeight` and `--oito2-layout-sidebar-item-height` (36 px), the height of a sidebar item on pointer platforms.

### Changed

- **Breaking:** the `syntax` colors use the brand palette: keywords purple `#6A3DF0`/`#A983FF`, strings green `#0FA358`/`#6ED66B`, numbers orange `#F2780F`/`#FFB547`, functions blue `#008CFF`, types cyan `#12C6EE`, constants pink `#EC2777`/`#FF73A6` (light/dark); comments, tags, attributes, invalid code and plain text keep their colors.
- Token descriptions name the brand colors of the neutrals and accents; the link token is described as the link color where no accent applies.

## [0.6.0] - 2026-12-21

### Added

- The token groups `layout` and `opacity`; `size.iconSizeTouch`, `typography.codeLineHeight` and `motion.delayTooltip`, with their CSS custom properties.
- 14 texts for what the widgets wrote as fixed text: `jsonRoot`, `pageCounter`, `moreCountShort`, `labelledError`, `commandSearchLabel`, the color formats `colorFormatHex`, `colorFormatRgb`, `colorFormatHsl` and the one-letter channel labels `redShort`, `greenShort`, `blueShort`, `hueShort`, `saturationShort`, `lightnessShort`.

## [0.5.0] - 2026-12-18

### Changed

- The version follows the OITO2 UI specification 0.5, which adds the layout and keyboard shortcut rules; the API is unchanged.
- Documentation comments describe every token group, corner radius, spacing step and text style.

## [0.4.0] - 2026-12-17

### Added

- The OITO2 UI design tokens as CSS custom properties (`tokens.css`) and as an ES module with TypeScript declarations: `color`, `radius`, `spacing`, `density`, `size`, `typography` and `motion`.
- The texts of the widgets in English and Brazilian Portuguese: `forLocale`, `stringsEn`, `stringsPtBr` and `supportedLocales`, with the `Strings`, `TimeUnit` and `AccentColor` types.
- The word lists of the password strength estimate: `commonPasswords` and `commonWords`.
