# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `Oito2CodeBlock.borderRadius`: the corners of the block, the `m` radius by default; a block at the bottom of a panel can round only its bottom corners.
- Initial package skeleton.
- `Oito2Highlighter`: highlights code into a `TextSpan` colored with a `Oito2SyntaxPalette`, in pure Dart through `re_highlight`, with 28 languages registered by default (`oito2DefaultLanguages`) and support for any other `re_highlight` grammar.
- `Oito2HighlighterTheme` and `Oito2SyntaxRole`: map highlight.js token scopes to the 11 palette roles.
- `Oito2CodeBlock`: selectable code block on the scheme container surface, with optional line numbers and a copy button.
- `Oito2CodeBlock`'s copy button is the core `Oito2CopyButton`: a check mark and a "Copied" tooltip after copying, announced to assistive technologies.
- Bundled JetBrains Mono variable font (regular and italic, SIL Open Font License), used by `Oito2CodeBlock` so code stays monospaced on every platform, including the web.
- The bundled JetBrains Mono font's license shows in the app's license page.
- `gitignore` language (`langGitignore`, also `ignore` and `dockerignore`), registered by default: comments, negation, root anchors and directory slashes, wildcards, character classes, escapes and trailing spaces.
- `Oito2CodeBlock.highlightedLines`: tints the given lines with a bar along their leading edge, with or without line numbers.
- `Oito2LineHighlight`: the tint and leading-edge bar of `Oito2CodeBlock.highlightedLines`, with `paint` to draw a highlighted line the same way in other widgets.
- The code editor, `Oito2CodeEditor`, lives in the `oito2_ui_code_editor` package, so this package doesn't depend on `re_editor`.
- `Oito2Highlighter.modeOf`: the grammar registered for a language name or alias.
- `Oito2GitignoreMatcher`: parses gitignore rules (`Oito2GitignoreMatcher.parse`) and tells whether a relative path is ignored with git's semantics: comments, negation, escapes, trailing spaces, anchoring, directory-only rules, `*`, `?`, bracket classes with ranges, negation and POSIX classes, `**` forms, the last matching rule winning and no re-including inside an ignored directory. `match` returns the deciding `Oito2GitignoreRule` (1-based line, pattern, negation) with the path it matched, and `isIgnored` the verdict.
- `Oito2CodeBlock.maxHighlightLength` and `Oito2CodeBlock.defaultMaxHighlightLength` (20 000 UTF-16 code units): longer code shows as plain text in the foreground color instead of blocking the UI while it is highlighted.
- `Oito2CodeBlock.backgroundHighlightLength` and `Oito2CodeBlock.defaultBackgroundHighlightLength` (5 000 UTF-16 code units): longer code, up to `maxHighlightLength`, is highlighted in another isolate. Meanwhile it shows as plain text with the same layout and a small "Applying syntax highlighting…" notice in the top end corner, announced once to assistive technologies, that ignores pointers, takes no focus and stays still when animations are disabled; the colors then replace the plain text. A change of code, language or highlighter discards a pending result, and a theme change reuses the tokens. On the web the highlighting runs on the UI thread after the plain text shows.
- `Oito2Highlighter.tokenize` and `Oito2HighlightTokens`: the tokens of a piece of code, with no colors, that can be sent between isolates and are colored with any palette by `Oito2HighlightTokens.toSpan`.

### Changed

- **Breaking:** `Oito2CodeBlock.defaultTextStyle` is 12 pixels (`Oito2Typography.monoSize`) on an 18-pixel line instead of 13 on 1.45, the monospace size of the oito2 type scale.
- `Oito2CodeBlock.padding` is nullable and follows the density of the theme when null (the `lg` step of `Oito2SpacingTheme`), as do the spacing of the copy button and the line numbers.

### Fixed

- On touch platforms a one-line `Oito2CodeBlock` cut the 48-pixel tap target of its copy button: a block with the button is now at least as tall as the target plus the gap around it.
- The text of `Oito2CodeBlock.highlightedLines` keeps the text contrast target over the line tint: the themes now check the syntax colors against the tinted line. `Oito2LineHighlight.of` takes its opacity from `Oito2SyntaxPalette.highlightedLineOpacity`.
- `Oito2GitignoreMatcher` matches patterns with a token matcher whose time grows with the pattern length times the path length, instead of a backtracking regular expression: an untrusted gitignore with patterns such as `*a*a*a*a*a*b` or `**/a/**/a/**/b` no longer blocks the app for seconds on long paths. A line break in a path is now an ordinary character, as in git.
- `Oito2Highlighter` and `Oito2CodeBlock` accept language aliases and any letter case (`js`, `ts`, `sh`, `yml`, `py`, `Dart`); `Oito2Highlighter.supports` tells whether a name or alias is registered.
- `Oito2CodeBlock` highlights again only when its code, language, palette, style or highlighter change, and `Oito2Highlighter` reuses the token styles of recent palettes.
