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

/// The neutral surface, text and border colors of the oito2 base scheme,
/// for one brightness: slate-tinted grays on white in light mode and on
/// graphite in dark mode.
///
/// Surfaces go from [surfaceContainerLowest] to [surfaceContainerHighest];
/// [onSurface] and [onSurfaceVariant] reach a 4.5:1 contrast ratio on all
/// of them, and [outline] reaches 3:1.
@immutable
class Oito2NeutralPalette {
  /// Creates a neutral palette from explicit colors.
  const Oito2NeutralPalette({
    required this.brightness,
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.titleBar,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
  });

  /// The light neutral palette.
  static const light = Oito2NeutralPalette(
    brightness: Brightness.light,
    surface: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFAFBFB),
    surfaceContainer: Color(0xFFF5F7F8),
    surfaceContainerHigh: Color(0xFFF1F3F4),
    surfaceContainerHighest: Color(0xFFEBEEF0),
    titleBar: Color(0xFFF5F7F8),
    onSurface: Color(0xFF0B1520),
    onSurfaceVariant: Color(0xFF3B5466),
    outline: Color(0xFF7A8B9A),
    outlineVariant: Color(0xFFE4E7EA),
  );

  /// The dark neutral palette.
  static const dark = Oito2NeutralPalette(
    brightness: Brightness.dark,
    surface: Color(0xFF202428),
    surfaceContainerLowest: Color(0xFF171D24),
    surfaceContainerLow: Color(0xFF22282D),
    surfaceContainer: Color(0xFF242C32),
    surfaceContainerHigh: Color(0xFF263037),
    surfaceContainerHighest: Color(0xFF29343D),
    titleBar: Color(0xFF22282D),
    onSurface: Color(0xFFF5F7F8),
    onSurfaceVariant: Color(0xFFB9C4CE),
    outline: Color(0xFF8796A4),
    outlineVariant: Color(0xFF2B3842),
  );

  /// Returns [light] or [dark] for [brightness].
  static Oito2NeutralPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// The brightness this palette is designed for.
  final Brightness brightness;

  /// The default surface for content.
  final Color surface;

  /// The lowest-emphasis container surface.
  final Color surfaceContainerLowest;

  /// A low-emphasis container surface.
  final Color surfaceContainerLow;

  /// The default container surface.
  final Color surfaceContainer;

  /// A high-emphasis container surface.
  final Color surfaceContainerHigh;

  /// The highest-emphasis container surface.
  final Color surfaceContainerHighest;

  /// The window title bar background.
  final Color titleBar;

  /// Primary text and icons on any surface.
  final Color onSurface;

  /// Secondary text and icons on any surface.
  final Color onSurfaceVariant;

  /// Borders of interactive components, such as input fields.
  final Color outline;

  /// Decorative borders and dividers.
  final Color outlineVariant;

  /// All surfaces of this palette: [surface], the containers from
  /// [surfaceContainerLowest] to [surfaceContainerHighest], and [titleBar].
  List<Color> get surfaces => [
    surface,
    surfaceContainerLowest,
    surfaceContainerLow,
    surfaceContainer,
    surfaceContainerHigh,
    surfaceContainerHighest,
    titleBar,
  ];
}

/// The named accent colors available to the oito2 base scheme, taken from
/// the oito2 brand colors.
///
/// [blue] is the brand action color, [cyan] the brand's secondary blue, and
/// [green], [orange], [purple] and [pink] the colors of the brand areas.
enum Oito2AccentColor {
  /// Blue, the brand action color and the default accent: #008CFF.
  blue(Color(0xFF008CFF)),

  /// Cyan: #12C6EE.
  cyan(Color(0xFF12C6EE)),

  /// Green: #0FA358.
  green(Color(0xFF0FA358)),

  /// Orange: #F2780F.
  orange(Color(0xFFF2780F)),

  /// Purple: #6A3DF0.
  purple(Color(0xFF6A3DF0)),

  /// Pink: #EC2777.
  pink(Color(0xFFEC2777));

  const Oito2AccentColor(this.color);

  /// The default accent color.
  static const Oito2AccentColor fallback = blue;

  /// The color value of this accent.
  final Color color;
}

/// Status colors for messages, badges and links, for one brightness.
///
/// The colors come from the oito2 status hues (success #18A267, warning
/// #E09A12, error #E5484D, info the brand action color #008CFF), with their
/// lightness adjusted so every color reaches a 4.5:1 contrast ratio,
/// readable as text, on all surfaces of the [Oito2NeutralPalette] with the
/// same brightness. [link] is the same color as [info].
@immutable
class Oito2StatusPalette {
  /// Creates a status palette from explicit colors.
  const Oito2StatusPalette({
    required this.brightness,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.link,
  });

  /// Status colors for light surfaces.
  static const light = Oito2StatusPalette(
    brightness: Brightness.light,
    success: Color(0xFF127A4E),
    warning: Color(0xFF90630C),
    error: Color(0xFFD21E24),
    info: Color(0xFF006CC4),
    link: Color(0xFF006CC4),
  );

  /// Status colors for dark surfaces.
  static const dark = Oito2StatusPalette(
    brightness: Brightness.dark,
    success: Color(0xFF1AB271),
    warning: Color(0xFFE09A12),
    error: Color(0xFFEC777B),
    info: Color(0xFF2BA0FF),
    link: Color(0xFF2BA0FF),
  );

  /// Returns [light] or [dark] for [brightness].
  static Oito2StatusPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// The brightness this palette is designed for.
  final Brightness brightness;

  /// Successful or positive outcomes.
  final Color success;

  /// Warnings that need attention.
  final Color warning;

  /// Errors and destructive actions.
  final Color error;

  /// Neutral information.
  final Color info;

  /// Hyperlinks.
  final Color link;

  /// All colors of this palette.
  List<Color> get colors => [success, warning, error, info, link];
}
