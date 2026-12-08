# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2Settings.load`, `Oito2Settings.watch` and `Oito2Settings.reader`: the operating system preferences read into `Oito2SystemSettings`, and `Oito2SystemSettingsScope`, which keeps an `Oito2SystemScope` in sync with them.
- On Linux: the window button layout of GNOME, Budgie, Pantheon, Unity, Cinnamon, MATE, KDE Plasma, Xfce and COSMIC; the accent color, color scheme, high contrast, reduced motion, text scale and cursor size from the XDG desktop portal, GSettings and the desktop configuration files; and the corner roundness and interface density of COSMIC. Changes are followed while the app runs.
- On Windows, macOS, Android, iOS and the web: the platform accent color (through `system_theme`), brightness and high contrast.
- `Oito2SystemSettingsReader`, the source interfaces and `Oito2ConfigParsers`, for custom sources and tests.
