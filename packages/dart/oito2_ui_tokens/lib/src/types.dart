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

/// The value types of tokens that Dart has no built-in type for.
library;

/// A cubic Bézier easing curve from (0, 0) to (1, 1), given by its two
/// control points ([x1], [y1]) and ([x2], [y2]).
final class Oito2CubicBezier {
  /// Creates a curve from its control points.
  const Oito2CubicBezier(this.x1, this.y1, this.x2, this.y2);

  /// The x coordinate of the first control point, from 0 to 1.
  final double x1;

  /// The y coordinate of the first control point.
  final double y1;

  /// The x coordinate of the second control point, from 0 to 1.
  final double x2;

  /// The y coordinate of the second control point.
  final double y2;

  @override
  bool operator ==(Object other) =>
      other is Oito2CubicBezier &&
      other.x1 == x1 &&
      other.y1 == y1 &&
      other.x2 == x2 &&
      other.y2 == y2;

  @override
  int get hashCode => Object.hash(x1, y1, x2, y2);

  @override
  String toString() => 'Oito2CubicBezier($x1, $y1, $x2, $y2)';
}

/// A text style token: the font and the metrics of one style of the type
/// scale.
final class Oito2TextStyleToken {
  /// Creates a text style token.
  const Oito2TextStyleToken({
    required this.fontFamily,
    required this.fontSize,
    required this.fontWeight,
    required this.letterSpacing,
    required this.lineHeight,
  });

  /// The font family name.
  final String fontFamily;

  /// The font size in logical pixels.
  final double fontSize;

  /// The font weight, from 1 to 1000 (400 is regular, 700 is bold).
  final int fontWeight;

  /// Extra space between letters in logical pixels.
  final double letterSpacing;

  /// The line height as a multiple of [fontSize].
  final double lineHeight;

  @override
  bool operator ==(Object other) =>
      other is Oito2TextStyleToken &&
      other.fontFamily == fontFamily &&
      other.fontSize == fontSize &&
      other.fontWeight == fontWeight &&
      other.letterSpacing == letterSpacing &&
      other.lineHeight == lineHeight;

  @override
  int get hashCode =>
      Object.hash(fontFamily, fontSize, fontWeight, letterSpacing, lineHeight);

  @override
  String toString() =>
      'Oito2TextStyleToken(fontFamily: $fontFamily, fontSize: $fontSize, '
      'fontWeight: $fontWeight, letterSpacing: $letterSpacing, '
      'lineHeight: $lineHeight)';
}
