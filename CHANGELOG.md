# Changelog

All notable changes to OITO2 UI (the design system: tokens, generator and token packages) are documented in this file. Each package also keeps its own changelog.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Design tokens in the DTCG format (Design Tokens Format Module 2025.10) under `tokens/`: brand accents, neutral, status and base syntax colors for light and dark, corner radii per roundness, spacing per density, component sizes, typography and motion. The values are the ones the Flutter SDK 0.3 ships; motion is new.
- `oito2-ui-gen`, the token generator (Rust): validates the token files and writes the Dart token package; `--check` reports out-of-date generated files.
- `oito2_ui_tokens`, the tokens as pure Dart constants, with the texts (`Oito2Strings`) and the password word lists (`Oito2PasswordLists`) (not published yet).
- Behavior specification (`spec/`) and conformance vectors (`conformance/`, spec 0.4.0): 31 suites taken from the Flutter SDK 0.3.1 — contrast, base schemes and theme presets, desktop environment and platform flags, fallback system settings, window button layouts and control style, byte sizes, compact numbers and relative times, password strength, QR codes, MIME icons, gitignore matching, syntax scope roles and widget rules. `oito2-ui-gen --check` validates them.
- Text catalog (`l10n/en.arb`, `l10n/pt-BR.arb`): the 207 texts of the widgets in English and Brazilian Portuguese, taken from the Flutter SDK 0.3.1, as ARB files with ICU messages, with the `l10n/messages` and `l10n/locale-fallback` suites and `spec/l10n.md`.
- Password word lists (`data/password/`): the 508 common passwords and 1341 common words of the password strength estimate.
