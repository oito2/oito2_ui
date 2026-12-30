# Changelog

All notable changes to `oito2_ui_tokens` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.10.0] - 2026-12-30

### Added

- Tokens: `Oito2MotionTokens.delayLongPress`, the time of a long press, and `Oito2LayoutTokens.columnResizeStep`, the distance the edge of a table column moves for each arrow key press.
- Tokens: 18 layout widths, such as `Oito2LayoutTokens.compactBreakpoint` and `Oito2LayoutTokens.drawerWidth`: the widths at which components change form, the drawer, and the largest widths of sheets, popovers, toasts and other panels.
- Text of the OITO2 UI specification 0.10.0: `Oito2Strings.paste`, the label of the paste command.

## [0.9.0] - 2026-12-28

### Added

- Tokens for the waits of components: `Oito2MotionTokens.delayHoverCardOpen`, `Oito2MotionTokens.delayHoverCardClose`, `Oito2MotionTokens.delayToast`, `Oito2MotionTokens.delayCopied` and `Oito2MotionTokens.delayTypeAhead`.
- Texts of the OITO2 UI specification 0.9.0: the labels of search, copy, confirmation, page, calendar, date and time controls (such as `Oito2Strings.search`, `Oito2Strings.enterDate` and `Oito2Strings.selectTime`), the names of months and days, and the formats of a whole date and of a month and year.
- `Oito2Month` and `Oito2Weekday`, the enums the names of months and days choose on.

## [0.8.1] - 2026-12-26

### Added

- Texts of the OITO2 UI specification 0.8.1: `Oito2Strings.labelledValue`, `Oito2Strings.valueRange` and `Oito2Strings.zoom` (a value with its name, a range of two values and the name of a zoom control), in English and Portuguese.

## [0.8.0] - 2026-12-25

### Changed

- The version follows the OITO2 UI specification 0.8, which adds the focus rules and the selection colors over any background; the API is unchanged.

## [0.7.0] - 2026-12-22

### Added

- `Oito2LayoutTokens.sidebarItemHeight` (36 px), the height of a sidebar item on pointer platforms.

### Changed

- **Breaking:** `Oito2ColorTokens.syntax*` use the brand palette: keywords purple `#6A3DF0`/`#A983FF`, strings green `#0FA358`/`#6ED66B`, numbers orange `#F2780F`/`#FFB547`, functions blue `#008CFF`, types cyan `#12C6EE`, constants pink `#EC2777`/`#FF73A6` (light/dark); comments, tags, attributes, invalid code and plain text keep their colors.
- Token descriptions name the brand colors of the neutrals and accents; the link token is described as the link color where no accent applies.

## [0.6.0] - 2026-12-21

### Added

- `Oito2StringsForwarder`, a mixin that implements `Oito2Strings` by forwarding every text, and `localeName`, to its `strings` getter. A class that mixes it in keeps compiling when a later version adds texts.
- `Oito2LayoutTokens` and `Oito2OpacityTokens`; `Oito2SizeTokens.iconSizeTouch`, `Oito2TypographyTokens.codeLineHeight` and `Oito2MotionTokens.delayTooltip`.
- 14 texts for what the widgets wrote as fixed text: `jsonRoot`, `pageCounter`, `moreCountShort`, `labelledError`, `commandSearchLabel`, the color formats `colorFormatHex`, `colorFormatRgb`, `colorFormatHsl` and the one-letter channel labels `redShort`, `greenShort`, `blueShort`, `hueShort`, `saturationShort`, `lightnessShort`.

## [0.5.0] - 2026-12-18

### Changed

- The version follows the OITO2 UI specification 0.5, which adds the layout and keyboard shortcut rules; the API is unchanged.
- Documentation comments describe every token group, corner radius, spacing step and text style.

## [0.4.0] - 2026-12-17

### Added

- The OITO2 UI design tokens as pure Dart constants, one class per group: `Oito2ColorTokens`, `Oito2RadiusTokens`, `Oito2SpacingTokens`, `Oito2DensityTokens`, `Oito2SizeTokens`, `Oito2TypographyTokens` and `Oito2MotionTokens`, with the `Oito2CubicBezier` and `Oito2TextStyleToken` value types.
- The texts of the widgets in English and Brazilian Portuguese: `Oito2Strings`, with `Oito2StringsEn`, `Oito2StringsPtBr`, `Oito2Strings.forLocale` and the `Oito2TimeUnit` and `Oito2AccentColor` enums.
- The word lists of the password strength estimate: `Oito2PasswordLists`.
