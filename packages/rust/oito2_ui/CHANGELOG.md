# Changelog

All notable changes to `oito2_ui` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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
