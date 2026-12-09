<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/github-header-dark.svg">
  <img alt="oito2_ui by OITO2 Labs — Material 3 design system for Flutter apps on every platform" src="docs/img/github-header-light.svg" width="100%">
</picture>

[![CI](https://github.com/oito2/oito2_ui/actions/workflows/ci.yml/badge.svg)](https://github.com/oito2/oito2_ui/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-%E2%89%A53.47-02569B?logo=flutter)](https://flutter.dev)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue.svg)](LICENSE)

![The oito2_ui showcase: an app skeleton with the title bar, sidebar, content, context panel and status bar, built only from kit widgets.](packages/oito2_ui/doc/screenshot.png)

## Table of Contents

- [Overview](#overview)
- [Packages](#packages)
- [Prerequisites & Quick Installation](#prerequisites--quick-installation)
- [Development](#development)
- [Releasing](#releasing)
- [Documentation](#documentation)
- [License](#license)

## Overview

This repository is a Dart workspace with the oito2_ui packages and their showcase app.

- **Components:** buttons, fields, lists, menus, dialogs, title bars, sidebars, status bars and more, styled with the oito2 tokens.
- **Themes:** light, dark and high-contrast schemes, the system accent color, corner roundness and density, and 13 named color presets.
- **Desktop integration:** client-side or server-side window decorations by desktop environment, window buttons in the system layout, and the system settings kept in sync while the app runs.
- **Showcase:** every component, live, with its API reference and guides, at <https://oito2.github.io/oito2_ui/>.

## Packages

| Package | Description |
|---|---|
| [`oito2_ui`](packages/oito2_ui) | The design system: theme, tokens, components and localizations. |
| [`oito2_ui_themes`](packages/oito2_ui_themes) | The 13 named color presets: Everforest, Rosé Pine, Nord, Dracula/Alucard and Catppuccin. |
| [`oito2_ui_settings`](packages/oito2_ui_settings) | System integration: desktop environment, window button layout, accent color, high contrast, roundness and density. |
| [`oito2_ui_window`](packages/oito2_ui_window) | Window chrome: client-side decorations and window controls on Linux, Windows and macOS. |
| [`oito2_ui_syntax`](packages/oito2_ui_syntax) | Syntax highlighting in pure Dart with the oito2 color schemes, and a code block widget. |
| [`oito2_ui_code_editor`](packages/oito2_ui_code_editor) | A code editor on `re_editor` with the oito2 syntax palette, line numbers and line markers. |
| [`oito2_ui_extras`](packages/oito2_ui_extras) | Optional components: QR codes, a signature pad, an image cropper and a website-style navigation menu. |
| [`oito2_ui_files`](packages/oito2_ui_files) | File components on `file_selector`: a file upload with a drop zone, and a download trigger. |
| [`oito2_ui_test_utils`](packages/oito2_ui_test_utils) | Golden test helpers: the real fonts and a tolerant comparator. |

Each package README has its installation steps and a minimal example.

## Prerequisites & Quick Installation

Requires Flutter 3.47 or later (Dart 3.13 or later); `oito2_ui_window` requires Flutter 3.50 or later (Dart 3.14 or later). The CI builds with Flutter 3.50.1.

Add the packages an app needs from pub.dev, starting with the design system and `material_ui`, the Material library it builds on:

```bash
flutter pub add oito2_ui material_ui
```

To run the showcase from a clone:

```bash
git clone https://github.com/oito2/oito2_ui.git
cd oito2_ui
flutter pub get
cd example
flutter run -d linux   # or windows, macos, chrome, an Android/iOS device
```

## Development

Run the tests of each package from its own directory, not from the workspace root:

```bash
cd packages/oito2_ui
flutter test
```

| Folder | Content |
|---|---|
| `packages/` | The published packages. |
| `example/` | The showcase app, published at <https://oito2.github.io/oito2_ui/>. |
| `tools/parity/` | The design data exported as JSON fixtures for the sibling implementations; see its [README](tools/parity/README.md). |
| `tool/generate_docs.dart` | Regenerates the API reference and changelogs shown by the showcase; `--check` fails when they are stale. |
| `tool/check_web_build.dart` | Checks a web build of the showcase. |

The pub.dev screenshot of each package (`packages/<package>/doc/screenshot.png`) is a showcase page in the oito2 brand frame. This test renders the raw 1280 × 800 page into that file, which is then framed before it is committed:

```bash
cd example
OITO2_SCREENSHOTS=1 flutter test test/screenshots
```

## Releasing

Each package is published to pub.dev by the `Publish to pub.dev` workflow when its tag is pushed, after a reviewer approves the run in the `pub.dev` environment:

```bash
git tag oito2_ui_syntax-v0.3.1
git push origin oito2_ui_syntax-v0.3.1
```

The tag is `<package>-v<version>`; the workflow checks that the version is the one in the package's `pubspec.yaml` and that its `CHANGELOG.md` has a section for it. Publish the packages in dependency order: `oito2_ui_test_utils`, `oito2_ui`, `oito2_ui_syntax`, then `oito2_ui_themes`, `oito2_ui_settings`, `oito2_ui_window`, `oito2_ui_extras` and `oito2_ui_files`, and `oito2_ui_code_editor` last.

A `vX.Y.Z` tag creates the GitHub release: its notes come from the package CHANGELOG sections of that version, and its assets are the showcase for Linux (`oito2_ui_example-X.Y.Z-linux-x64.tar.gz`, with the desktop entry and icons under `share/`), the showcase for Windows (`oito2_ui_example-X.Y.Z-windows-x64.zip`) and `SHA256SUMS`. Running the Release workflow by hand with an existing tag builds the Windows showcase of that tag and adds it to its release.

## Documentation

- [Showcase and documentation site](https://oito2.github.io/oito2_ui/): every component, live, with its API reference and guides.
- [Showcase app README](example/README.md): running and building the showcase.

## License

GPL-3.0 — see [LICENSE](LICENSE).
