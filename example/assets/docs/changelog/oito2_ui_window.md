# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2Window.ensureInitialized`: hides the native title bar on Linux, Windows and macOS (keeping the macOS traffic lights) and returns an `Oito2WindowController` for the `oito2_ui` title bars; it returns null on the web, Android and iOS.
- Window decorations by desktop (`Oito2DecorationMode`): client-side on Windows, macOS, GNOME, COSMIC, KDE Plasma, Budgie and Pantheon, server-side elsewhere, switchable while the app runs.
- `Oito2NativeWindowController`: minimize, maximize, close, drag, the native window menu at the pointer, resize edges drawn by the app on Linux, and a close guard that asks the app before the window closes.
- Requires `window_manager` 0.7 and with it Flutter 3.50, Dart 3.14 and macOS 10.15; on Linux, building it needs the GTK 3, X11 and Xi development files.
