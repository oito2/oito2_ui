// Copyright (C) 2026  OITO2
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import 'highlighter.dart';
import 'line_highlight.dart';

/// A read-only, selectable block of highlighted code on the theme's
/// container surface, with optional line numbers, highlighted lines and a
/// copy button.
///
/// The colors come from the theme's [Oito2SyntaxTheme], or from the oito2
/// base scheme of the current brightness when the theme has none. Long
/// lines scroll horizontally instead of wrapping.
///
/// Code up to [backgroundHighlightLength] is highlighted on the UI thread
/// as the block builds. Longer code, up to [maxHighlightLength], first
/// shows as plain text in the foreground color, with a small notice in the
/// top end corner, while another isolate highlights it; the colors then
/// replace the plain text with the same layout. Code longer than
/// [maxHighlightLength] stays plain text.
///
/// Creating the block throws an [AssertionError] when [maxHighlightLength]
/// or [backgroundHighlightLength] is negative.
class Oito2CodeBlock extends StatefulWidget {
  /// Creates a code block.
  ///
  /// Throws an [AssertionError] when [maxHighlightLength] or
  /// [backgroundHighlightLength] is negative.
  const Oito2CodeBlock({
    super.key,
    required this.code,
    this.language,
    this.highlighter,
    this.showLineNumbers = false,
    this.highlightedLines = const {},
    this.showCopyButton = true,
    this.textStyle,
    this.padding,
    this.maxHighlightLength = defaultMaxHighlightLength,
    this.backgroundHighlightLength = defaultBackgroundHighlightLength,
    this.borderRadius,
  }) : assert(maxHighlightLength >= 0),
       assert(backgroundHighlightLength >= 0);

  /// The source code.
  final String code;

  /// The language name or alias, such as `dart`; null or an unregistered
  /// name shows plain text.
  final String? language;

  /// The highlighter; defaults to [Oito2Highlighter.instance].
  final Oito2Highlighter? highlighter;

  /// Whether line numbers are shown.
  final bool showLineNumbers;

  /// The lines drawn on a tint of the primary color with a bar along
  /// their leading edge, counted from 1; numbers outside the code are
  /// ignored.
  ///
  /// The tint is drawn behind the text only, so the semantics of the
  /// block don't change.
  final Set<int> highlightedLines;

  /// Whether the copy button is shown; with it, the block is at least
  /// as tall as the button's tap target plus the gap around it, so a
  /// one-line block doesn't cut the 48-pixel tap target on touch
  /// platforms.
  final bool showCopyButton;

  /// The code text style; defaults to [Oito2CodeBlock.defaultTextStyle].
  final TextStyle? textStyle;

  /// Space around the code; the `lg` step of [Oito2SpacingTheme] on every
  /// side when null.
  final EdgeInsetsGeometry? padding;

  /// The corners of the block; defaults to the `m` radius of
  /// [Oito2ShapeTheme]. A block placed at the bottom of a bordered panel
  /// can round only its bottom corners.
  final BorderRadius? borderRadius;

  /// The longest code, in UTF-16 code units, that is highlighted; longer
  /// code shows as plain text in the foreground color.
  ///
  /// Defaults to [defaultMaxHighlightLength]. Highlighting takes time in
  /// proportion to the length of the code and blocks the UI meanwhile, so
  /// raise it only for code known to be short enough on the slowest
  /// target device.
  final int maxHighlightLength;

  /// The default [maxHighlightLength]: 20 000 code units, which
  /// highlight in about 50 milliseconds on a desktop computer.
  static const int defaultMaxHighlightLength = 20000;

  /// The longest code, in UTF-16 code units, that is highlighted on the UI
  /// thread; longer code, up to [maxHighlightLength], is highlighted in
  /// another isolate.
  ///
  /// Defaults to [defaultBackgroundHighlightLength]. While the other
  /// isolate works, the code shows as plain text in the foreground color
  /// with a notice that highlighting is being applied, announced once to
  /// assistive technologies. A value of [maxHighlightLength] or more
  /// highlights everything on the UI thread.
  ///
  /// On the web there are no other isolates, so the highlighting runs on
  /// the UI thread after the plain text shows, and blocks the UI
  /// meanwhile.
  final int backgroundHighlightLength;

  /// The default [backgroundHighlightLength]: 5 000 code units, which
  /// highlight in under 10 milliseconds on a desktop computer.
  static const int defaultBackgroundHighlightLength = 5000;

  /// Replaces the isolate that highlights long code, for tests; null runs
  /// [Oito2Highlighter.tokenize] with `compute`.
  ///
  /// The function receives the block's highlighter, code and language and
  /// returns the tokens, or null to keep the plain text.
  @visibleForTesting
  static Future<Oito2HighlightTokens?> Function(
    Oito2Highlighter highlighter,
    String code,
    String language,
  )?
  debugBackgroundTokenizer;

  /// The family name of JetBrains Mono as bundled by this package,
  /// including the package prefix.
  static const String fontFamily = 'packages/oito2_ui_syntax/JetBrains Mono';

  /// System monospace families used for glyphs the bundled font lacks, in
  /// order.
  static const List<String> monospaceFallback = [
    'Cascadia Code',
    'Fira Code',
    'Ubuntu Mono',
    'DejaVu Sans Mono',
    'Noto Sans Mono',
    'Liberation Mono',
    'Consolas',
    'Menlo',
    'monospace',
  ];

  /// The default code text style: [Oito2Typography.monoSize] (12) bundled JetBrains Mono with
  /// 1.5 line height.
  static const TextStyle defaultTextStyle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: monospaceFallback,
    fontSize: Oito2Typography.monoSize,
    height: 1.5,
  );

  @override
  State<Oito2CodeBlock> createState() => _Oito2CodeBlockState();
}

class _Oito2CodeBlockState extends State<Oito2CodeBlock> {
  @override
  void initState() {
    super.initState();
    _registerFontLicense();
    _startBackgroundHighlight();
  }

  @override
  void didUpdateWidget(Oito2CodeBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _startBackgroundHighlight();
  }

  Object? _key;
  TextSpan? _span;

  /// The inputs of the background tokens: code, language and highlighter.
  Object? _tokensKey;

  /// The background tokens of [_tokensKey]; null while they are pending
  /// or when they failed.
  Oito2HighlightTokens? _tokens;

  /// Whether the background tokens of [_tokensKey] are pending.
  bool _pending = false;

  /// Counts background requests, so a result that arrives after a newer
  /// request is discarded.
  int _generation = 0;

  Oito2Highlighter get _highlighter =>
      widget.highlighter ?? Oito2Highlighter.instance;

  /// Whether the code is longer than the UI thread highlights, short
  /// enough to be highlighted at all, and in a registered language.
  bool get _inBackground {
    final length = widget.code.length;
    final language = widget.language;
    return length > widget.backgroundHighlightLength &&
        length <= widget.maxHighlightLength &&
        language != null &&
        _highlighter.supports(language);
  }

  /// Asks another isolate for the tokens of the code when it is highlighted
  /// in the background and its tokens aren't known or pending yet.
  void _startBackgroundHighlight() {
    if (!_inBackground) {
      _generation++;
      _tokensKey = null;
      _tokens = null;
      _pending = false;
      return;
    }
    final highlighter = _highlighter;
    final code = widget.code;
    final language = widget.language!;
    final key = (code, language, highlighter);
    if (key == _tokensKey) return;
    final generation = ++_generation;
    _tokensKey = key;
    _tokens = null;
    _pending = true;
    final tokenizer =
        Oito2CodeBlock.debugBackgroundTokenizer ?? _tokenizeInBackground;
    Future<Oito2HighlightTokens?>.sync(
      () => tokenizer(highlighter, code, language),
    ).then(
      (tokens) => _finishBackgroundHighlight(generation, tokens),
      onError: (Object error, StackTrace stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'oito2_ui_syntax',
            context: ErrorDescription(
              'while highlighting code in the background',
            ),
          ),
        );
        _finishBackgroundHighlight(generation, null);
      },
    );
  }

  /// Shows [tokens], or keeps the plain text without the notice when they
  /// are null, unless the block was disposed or a newer request than
  /// [generation] was made meanwhile.
  void _finishBackgroundHighlight(
    int generation,
    Oito2HighlightTokens? tokens,
  ) {
    if (!mounted || generation != _generation) return;
    setState(() {
      _tokens = tokens;
      _pending = false;
    });
  }

  /// The highlighted code, or the plain code when it is longer than
  /// [Oito2CodeBlock.maxHighlightLength] or its background tokens are
  /// pending or failed, computed again only when an input changes.
  TextSpan _highlighted(Oito2SyntaxPalette palette, TextStyle style) {
    final highlighter = _highlighter;
    final code = widget.code;
    final background = _inBackground;
    final tokens = background ? _tokens : null;
    final plain =
        code.length > widget.maxHighlightLength ||
        (background && tokens == null);
    final key = (
      code,
      widget.language,
      palette,
      style,
      highlighter,
      plain,
      tokens,
    );
    if (key != _key || _span == null) {
      _key = key;
      _span = plain
          ? TextSpan(
              text: code,
              style: style.copyWith(color: palette.foreground),
            )
          : tokens != null
          ? tokens.toSpan(palette: palette, style: style)
          : highlighter.highlight(
              code,
              language: widget.language,
              palette: palette,
              style: style,
            );
    }
    return _span!;
  }

  /// Returns the height of one line of code in [style] at [scaler].
  static double _lineHeight(TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final height = painter.preferredLineHeight;
    painter.dispose();
    return height;
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.code;
    final textStyle = widget.textStyle;
    final showLineNumbers = widget.showLineNumbers;
    final showCopyButton = widget.showCopyButton;
    final padding =
        widget.padding ?? EdgeInsets.all(Oito2SpacingTheme.of(context).lg);
    final theme = Theme.of(context);
    final palette = Oito2SyntaxTheme.of(context);
    final style = Oito2CodeBlock.defaultTextStyle.merge(textStyle);
    final span = _highlighted(palette, style);
    final lineCount = '\n'.allMatches(code).length + 1;
    final highlightedLines = {
      for (final line in widget.highlightedLines)
        if (line >= 1 && line <= lineCount) line,
    };
    final direction = Directionality.of(context);

    final gap = Oito2SpacingTheme.of(context).xs;
    // The copy button's tap target, 48 pixels where the theme pads tap
    // targets, fits inside the block, whose border clips it.
    final copyTarget =
        theme.materialTapTargetSize == MaterialTapTargetSize.padded
        ? Oito2Sizes.minTouchTarget
        : Oito2Sizes.buttonHeight;
    return Oito2BorderContainer(
      color: theme.colorScheme.surfaceContainer,
      borderRadius: widget.borderRadius ?? Oito2ShapeTheme.of(context).mAll,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: showCopyButton ? copyTarget + gap * 2 : 0,
        ),
        child: Stack(
          children: [
            if (highlightedLines.isNotEmpty)
              Positioned.fill(
                child: CustomPaint(
                  painter: FixedLineHighlightPainter(
                    lines: highlightedLines,
                    top: padding.resolve(direction).top,
                    lineHeight: _lineHeight(
                      style,
                      MediaQuery.textScalerOf(context),
                    ),
                    colors: Oito2LineHighlight.of(context),
                    direction: direction,
                  ),
                ),
              ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: padding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showLineNumbers) ...[
                    ExcludeSemantics(
                      child: Text(
                        [for (var i = 1; i <= lineCount; i++) '$i'].join('\n'),
                        textAlign: TextAlign.end,
                        style: style.copyWith(color: palette.comment),
                      ),
                    ),
                    SizedBox(width: Oito2SpacingTheme.of(context).lg),
                  ],
                  SelectableText.rich(span),
                  if (showCopyButton)
                    const SizedBox(width: Oito2Sizes.buttonHeight),
                ],
              ),
            ),
            if (showCopyButton)
              PositionedDirectional(
                top: Oito2SpacingTheme.of(context).xs,
                end: Oito2SpacingTheme.of(context).xs,
                child: Oito2CopyButton(text: code),
              ),
            if (_pending && _inBackground)
              PositionedDirectional(
                top: Oito2SpacingTheme.of(context).xs,
                end: showCopyButton
                    ? Oito2SpacingTheme.of(context).xs * 2 +
                          Oito2Sizes.buttonHeight
                    : Oito2SpacingTheme.of(context).xs,
                height: Oito2Sizes.buttonHeight,
                child: const Center(child: _HighlightingNotice()),
              ),
          ],
        ),
      ),
    );
  }
}

/// A compact pill with a small progress indicator and the text that
/// highlighting is being applied, announced once as a polite status.
///
/// It ignores pointers, so the code under it stays selectable, and it
/// takes no focus. The indicator stays still when animations are
/// disabled.
class _HighlightingNotice extends StatelessWidget {
  const _HighlightingNotice();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Oito2Localizations.of(context).applyingSyntaxHighlighting;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerHighest,
          shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Oito2SpacingTheme.of(context).sm,
            vertical: Oito2SpacingTheme.of(context).xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Oito2SpacingTheme.of(context).xs,
            children: [
              const ExcludeSemantics(
                child: Oito2CircularProgressIndicator(size: 12, strokeWidth: 2),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Returns the tokens of `message.$2` as language `message.$3` with the
/// highlighter `message.$1`; runs in another isolate through `compute`.
Oito2HighlightTokens? _tokenize((Oito2Highlighter, String, String) message) =>
    message.$1.tokenize(message.$2, language: message.$3);

/// Tokenizes [code] as [language] with [highlighter] in another isolate,
/// or on the UI thread after the current frame on the web.
Future<Oito2HighlightTokens?> _tokenizeInBackground(
  Oito2Highlighter highlighter,
  String code,
  String language,
) => compute(_tokenize, (
  highlighter,
  code,
  language,
), debugLabel: 'Oito2CodeBlock highlight');

bool _fontLicenseRegistered = false;

/// Lists the license of the bundled JetBrains Mono font, the SIL Open Font
/// License, in the app's license page, once.
void _registerFontLicense() {
  if (_fontLicenseRegistered) return;
  _fontLicenseRegistered = true;
  LicenseRegistry.addLicense(() async* {
    // An app bundles the file under the package prefix; the package's own
    // tests bundle it without.
    for (final key in const [
      'packages/oito2_ui_syntax/assets/fonts/jetbrains_mono/OFL.txt',
      'assets/fonts/jetbrains_mono/OFL.txt',
    ]) {
      try {
        final text = await rootBundle.loadString(key);
        yield LicenseEntryWithLineBreaks(const ['JetBrains Mono'], text);
        return;
      } on Object {
        continue;
      }
    }
  });
}
