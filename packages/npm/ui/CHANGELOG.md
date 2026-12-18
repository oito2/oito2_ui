# Changelog

All notable changes to `@oito2/ui` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.5.0] - 2026-12-18

### Changed

- The version follows the OITO2 UI specification 0.5, which adds the layout and keyboard shortcut rules; the API is unchanged.
- Documentation comments describe every token group, corner radius, spacing step and text style.

## [0.4.0] - 2026-12-17

### Added

- The OITO2 UI design tokens as CSS custom properties (`tokens.css`) and as an ES module with TypeScript declarations: `color`, `radius`, `spacing`, `density`, `size`, `typography` and `motion`.
- The texts of the widgets in English and Brazilian Portuguese: `forLocale`, `stringsEn`, `stringsPtBr` and `supportedLocales`, with the `Strings`, `TimeUnit` and `AccentColor` types.
- The word lists of the password strength estimate: `commonPasswords` and `commonWords`.
