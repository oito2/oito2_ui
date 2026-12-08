# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2CodeEditor`: an editable code field built on `re_editor`, colored with the theme's syntax palette, with line numbers, highlighted lines, line markers for errors, warnings and information (`Oito2LineMarker`) and a read-only mode.
- Known limit: `re_editor` imports Flutter's `material.dart`, so apps that use the editor pull in Material even though this package's own code uses `material_ui`.
