# Changelog

All notable changes to `oito2_ui` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.10.0] - 2026-12-30

### Added

- Tokens: `tokens::motion::DELAY_LONG_PRESS`, the time of a long press, and `tokens::layout::COLUMN_RESIZE_STEP`, the distance the edge of a table column moves for each arrow key press.
- Tokens: 18 layout widths, such as `tokens::layout::COMPACT_BREAKPOINT` and `tokens::layout::DRAWER_WIDTH`: the widths at which components change form, the drawer, and the largest widths of sheets, popovers, toasts and other panels.
- Text of the OITO2 UI specification 0.10.0: `Strings::paste`, the label of the paste command.

## [0.9.0] - 2026-12-28

### Added

- Tokens for the waits of components: `tokens::motion::DELAY_HOVER_CARD_OPEN`, `tokens::motion::DELAY_HOVER_CARD_CLOSE`, `tokens::motion::DELAY_TOAST`, `tokens::motion::DELAY_COPIED` and `tokens::motion::DELAY_TYPE_AHEAD`.
- Texts of the OITO2 UI specification 0.9.0: the labels of search, copy, confirmation, page, calendar, date and time controls (such as `Strings::search`, `Strings::enter_date` and `Strings::select_time`), the names of months and days, and the formats of a whole date and of a month and year.
- `Month` and `Weekday`, the enums the names of months and days choose on.

### Fixed

- The documentation of the texts writes their arguments as code instead of broken links.

## [0.8.1] - 2026-12-26

### Added

- Texts of the OITO2 UI specification 0.8.1: `Strings::labelled_value`, `Strings::value_range` and `Strings::zoom` (a value with its name, a range of two values and the name of a zoom control), in English and Portuguese.

## [0.8.0] - 2026-12-25

### Changed

- The version follows the OITO2 UI specification 0.8, which adds the focus rules and the selection colors over any background; the API is unchanged.

## [0.7.0] - 2026-12-22

### Added

- `layout::SIDEBAR_ITEM_HEIGHT` (36 px), the height of a sidebar item on pointer platforms.

### Changed

- **Breaking:** `color::SYNTAX_*` use the brand palette: keywords purple `#6A3DF0`/`#A983FF`, strings green `#0FA358`/`#6ED66B`, numbers orange `#F2780F`/`#FFB547`, functions blue `#008CFF`, types cyan `#12C6EE`, constants pink `#EC2777`/`#FF73A6` (light/dark); comments, tags, attributes, invalid code and plain text keep their colors.
- Token descriptions name the brand colors of the neutrals and accents; the link token is described as the link color where no accent applies.

## [0.6.0] - 2026-12-21

### Added

- The token groups `tokens::layout` and `tokens::opacity`; `size::ICON_SIZE_TOUCH`, `typography::CODE_LINE_HEIGHT` and `motion::DELAY_TOOLTIP`.
- 14 texts for what the widgets wrote as fixed text: `jsonRoot`, `pageCounter`, `moreCountShort`, `labelledError`, `commandSearchLabel`, the color formats `colorFormatHex`, `colorFormatRgb`, `colorFormatHsl` and the one-letter channel labels `redShort`, `greenShort`, `blueShort`, `hueShort`, `saturationShort`, `lightnessShort`.

## [0.5.0] - 2026-12-18

### Changed

- The version follows the OITO2 UI specification 0.5, which adds the layout and keyboard shortcut rules; the API is unchanged.
- Documentation comments describe every token group, corner radius, spacing step and text style.

## [0.4.0] - 2026-12-17

### Added

- The OITO2 UI design tokens as Rust constants, one module per group under `tokens` (`color`, `radius`, `spacing`, `density`, `size`, `typography`, `motion`), with the `Color`, `CubicBezier` and `TextStyle` value types.
- The texts of the widgets in English and Brazilian Portuguese: `Strings`, `Locale` and the `TimeUnit` and `AccentColor` enums.
- The word lists of the password strength estimate: `password_lists::COMMON_PASSWORDS` and `COMMON_WORDS`.
