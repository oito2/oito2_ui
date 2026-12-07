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

import '../../tokens/geometry.dart';
import 'buttons.dart';
import 'component_context.dart';
import 'inputs.dart';

/// The themes of the controls inside a title bar on pointer platforms:
/// buttons, icon buttons, segmented buttons, search bars and fields built
/// with the compact [Oito2Sizes.titleBarItemHeight] instead of the
/// platform's control height.
@immutable
class BarControlsTheme extends ThemeExtension<BarControlsTheme> {
  /// Creates the bar control themes from those in [c], which sets the
  /// title bar item height.
  BarControlsTheme.of(ComponentThemeContext c)
    : iconButtonTheme = buildIconButtonTheme(c),
      filledButtonTheme = buildFilledButtonTheme(c),
      elevatedButtonTheme = buildElevatedButtonTheme(c),
      outlinedButtonTheme = buildOutlinedButtonTheme(c),
      textButtonTheme = buildTextButtonTheme(c),
      segmentedButtonTheme = buildSegmentedButtonTheme(c),
      searchBarTheme = buildSearchBarTheme(c),
      inputDecorationTheme = buildInputDecorationTheme(c);

  /// The icon button theme.
  final IconButtonThemeData iconButtonTheme;

  /// The filled button theme.
  final FilledButtonThemeData filledButtonTheme;

  /// The elevated button theme.
  final ElevatedButtonThemeData elevatedButtonTheme;

  /// The outlined button theme.
  final OutlinedButtonThemeData outlinedButtonTheme;

  /// The text button theme.
  final TextButtonThemeData textButtonTheme;

  /// The segmented button theme.
  final SegmentedButtonThemeData segmentedButtonTheme;

  /// The search bar theme.
  final SearchBarThemeData searchBarTheme;

  /// The input decoration theme of text fields.
  final InputDecorationThemeData inputDecorationTheme;

  @override
  BarControlsTheme copyWith() => this;

  @override
  BarControlsTheme lerp(BarControlsTheme? other, double t) =>
      t < 0.5 || other == null ? this : other;

  /// The themes with the bar controls of each theme, built once per theme.
  static final Expando<ThemeData> _applied = Expando('BarControlsTheme');

  /// Returns [theme] with the control themes of its [BarControlsTheme],
  /// or [theme] itself when it has none, as on touch platforms.
  static ThemeData apply(ThemeData theme) {
    final bar = theme.extension<BarControlsTheme>();
    if (bar == null) return theme;
    return _applied[theme] ??= theme.copyWith(
      iconButtonTheme: bar.iconButtonTheme,
      filledButtonTheme: bar.filledButtonTheme,
      elevatedButtonTheme: bar.elevatedButtonTheme,
      outlinedButtonTheme: bar.outlinedButtonTheme,
      textButtonTheme: bar.textButtonTheme,
      segmentedButtonTheme: bar.segmentedButtonTheme,
      searchBarTheme: bar.searchBarTheme,
      inputDecorationTheme: bar.inputDecorationTheme,
    );
  }
}
