# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2Highlighter`: code highlighted into a `TextSpan` with the colors of an `Oito2SyntaxPalette`, in pure Dart through `re_highlight`, with 28 languages registered by default (`oito2DefaultLanguages`), aliases in any letter case and any other `re_highlight` grammar; `tokenize` gives tokens that can be colored in another isolate.
- `Oito2HighlighterTheme` and `Oito2SyntaxRole`: the highlight.js token scopes mapped to the 11 palette roles.
- `Oito2CodeBlock`: a selectable code block with optional line numbers, highlighted lines (`Oito2LineHighlight`) and a copy button; long code is highlighted in another isolate or shown as plain text.
- The `gitignore` language and `Oito2GitignoreMatcher`, which tells whether a path is ignored with git's rules.
- The bundled JetBrains Mono variable font (SIL Open Font License), so code stays monospaced on every platform, including the web.
