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

import 'package:material_ui/material_ui.dart';

/// Typography tokens: the bundled Inter font and the oito2 [TextTheme].
abstract final class Oito2Typography {
  /// The font family name of Inter, as bundled by this package.
  ///
  /// Use it directly as `TextStyle.fontFamily`; it already carries the
  /// package prefix, so don't pass `package: 'oito2_ui'` along with it.
  static const String fontFamily = 'packages/oito2_ui/Inter';

  /// System font families used for glyphs Inter lacks, in order.
  static const List<String> fontFamilyFallback = [
    'Ubuntu',
    'Cantarell',
    'Roboto',
    'Segoe UI',
    'SF Pro Text',
    'Noto Sans',
  ];

  /// Font size of [TextTheme.titleLarge], the page title: 22.
  static const double pageTitleSize = 22;

  /// Font size of [TextTheme.titleMedium], the section title: 15.
  static const double sectionTitleSize = 15;

  /// Font size of [TextTheme.bodyLarge]: 16.
  static const double bodyLargeSize = 16;

  /// Font size of [TextTheme.bodyMedium], the body text: 14.
  static const double bodyMediumSize = 14;

  /// Font size of [TextTheme.bodySmall], the small body text: 13.
  static const double bodySmallSize = 13;

  /// Font size of [TextTheme.labelSmall], the caption: 12.
  static const double captionSize = 12;

  /// Font size of monospace text, such as code: 12.
  static const double monoSize = 12;

  /// Weight applied to headlines, titles and [TextTheme.labelLarge].
  static const FontWeight emphasisWeight = FontWeight.w600;

  /// Font features that give every digit the same width, so numbers in
  /// columns and counters line up and don't shift as they change.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  /// Returns the oito2 text theme for [brightness], in [family].
  ///
  /// Starts from the Material 2021 typography (white glyphs for dark,
  /// black glyphs for light), sets [family], the bundled Inter by default,
  /// and [fontFamilyFallback] on every style, sets [TextTheme.titleLarge]
  /// to [pageTitleSize], [TextTheme.titleMedium] to [sectionTitleSize]
  /// with a 22-pixel line, the body sizes to 16, 14 and 13 (an 18-pixel
  /// line for the small one) with no extra letter spacing and
  /// [TextTheme.labelSmall] to [captionSize] with a 16-pixel line, and
  /// applies [emphasisWeight] to every headline and title style and to
  /// [TextTheme.labelLarge].
  static TextTheme textTheme(
    Brightness brightness, {
    String family = fontFamily,
  }) {
    final typography = Typography.material2021();
    final base = brightness == Brightness.dark
        ? typography.white
        : typography.black;
    final themed = base.apply(
      fontFamily: family,
      fontFamilyFallback: fontFamilyFallback,
    );
    TextStyle? emphasized(TextStyle? style) =>
        style?.copyWith(fontWeight: emphasisWeight);
    return themed.copyWith(
      bodyLarge: themed.bodyLarge?.copyWith(
        fontSize: bodyLargeSize,
        letterSpacing: 0,
      ),
      bodyMedium: themed.bodyMedium?.copyWith(
        fontSize: bodyMediumSize,
        letterSpacing: 0,
      ),
      bodySmall: themed.bodySmall?.copyWith(
        fontSize: bodySmallSize,
        height: 18 / bodySmallSize,
        letterSpacing: 0,
      ),
      labelSmall: themed.labelSmall?.copyWith(
        fontSize: captionSize,
        height: 16 / captionSize,
      ),
      headlineLarge: emphasized(themed.headlineLarge),
      headlineMedium: emphasized(themed.headlineMedium),
      headlineSmall: emphasized(themed.headlineSmall),
      titleLarge: emphasized(themed.titleLarge)
          ?.copyWith(fontSize: pageTitleSize),
      titleMedium: emphasized(themed.titleMedium)
          ?.copyWith(fontSize: sectionTitleSize, height: 22 / sectionTitleSize),
      titleSmall: emphasized(themed.titleSmall),
      labelLarge: emphasized(themed.labelLarge),
    );
  }
}
