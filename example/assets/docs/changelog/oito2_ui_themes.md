# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2ThemePreset` with 13 named presets: Everforest Light and Dark, Rosé Pine, Rosé Pine Moon and Rosé Pine Dawn, Nord Dark and Nord Light (an unofficial derivation), Dracula and Alucard, and Catppuccin Latte, Frappé, Macchiato and Mocha, each mapped to a complete, WCAG-checked oito2 scheme with a high-contrast variant (`theme(highContrast:)`) and a display name (`label`).
- The official palettes of Nord, Dracula/Alucard, Everforest and Rosé Pine (`Oito2NordPalette`, `Oito2DraculaPalette`, `Oito2EverforestPalette`, `Oito2RosePinePalette`), with Catppuccin read from `catppuccin_flutter`.
- Syntax highlighting colors for every preset, following each theme's VS Code and Neovim ports.
