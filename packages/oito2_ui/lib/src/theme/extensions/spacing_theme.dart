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

import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../tokens/geometry.dart';

/// The inner spacing of components for one [Oito2Density].
///
/// The steps have the names of [Oito2Spacing], whose values are the
/// [standard] scale: [xs] 4, [sm] 8, [md] 12, [lg] 16, [xl] 24, [xxl] 32
/// and [xxxl] 48. [compact] lowers each step and [spacious] raises it,
/// following the COSMIC spacing scale. The 2-pixel [Oito2Spacing.xxs] and
/// [Oito2Spacing.page] have no density steps.
///
/// The theme built by `Oito2Theme` carries it; read it with [of].
@immutable
class Oito2SpacingTheme extends ThemeExtension<Oito2SpacingTheme> {
  /// Creates a spacing theme from explicit steps.
  const Oito2SpacingTheme({
    required this.density,
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.xxxl,
  });

  /// The [Oito2Density.compact] scale: 4, 4, 8, 8, 16, 24 and 32.
  static const compact = Oito2SpacingTheme(
    density: Oito2Density.compact,
    xs: 4,
    sm: 4,
    md: 8,
    lg: 8,
    xl: 16,
    xxl: 24,
    xxxl: 32,
  );

  /// The [Oito2Density.standard] scale, the values of [Oito2Spacing]: 4,
  /// 8, 12, 16, 24, 32 and 48.
  static const standard = Oito2SpacingTheme(
    density: Oito2Density.standard,
    xs: Oito2Spacing.xs,
    sm: Oito2Spacing.sm,
    md: Oito2Spacing.md,
    lg: Oito2Spacing.lg,
    xl: Oito2Spacing.xl,
    xxl: Oito2Spacing.xxl,
    xxxl: Oito2Spacing.xxxl,
  );

  /// The [Oito2Density.spacious] scale: 8, 12, 16, 24, 32, 48 and 64.
  static const spacious = Oito2SpacingTheme(
    density: Oito2Density.spacious,
    xs: 8,
    sm: 12,
    md: 16,
    lg: 24,
    xl: 32,
    xxl: 48,
    xxxl: 64,
  );

  /// Returns the scale of [density].
  static Oito2SpacingTheme forDensity(Oito2Density density) =>
      switch (density) {
        Oito2Density.compact => compact,
        Oito2Density.standard => standard,
        Oito2Density.spacious => spacious,
      };

  /// Returns the spacing theme of the closest [Theme], or [standard] when
  /// it has none.
  static Oito2SpacingTheme of(BuildContext context) =>
      Theme.of(context).extension<Oito2SpacingTheme>() ?? standard;

  /// The density this scale belongs to.
  final Oito2Density density;

  /// Extra-small spacing: 4 in the standard density.
  final double xs;

  /// Small spacing: 8 in the standard density.
  final double sm;

  /// Medium spacing: 12 in the standard density.
  final double md;

  /// Large spacing: 16 in the standard density.
  final double lg;

  /// Extra-large spacing: 24 in the standard density.
  final double xl;

  /// Extra-extra-large spacing: 32 in the standard density.
  final double xxl;

  /// The largest spacing: 48 in the standard density.
  final double xxxl;

  @override
  Oito2SpacingTheme copyWith({
    Oito2Density? density,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? xxxl,
  }) {
    return Oito2SpacingTheme(
      density: density ?? this.density,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      xxxl: xxxl ?? this.xxxl,
    );
  }

  @override
  Oito2SpacingTheme lerp(Oito2SpacingTheme? other, double t) {
    if (other == null) return this;
    return Oito2SpacingTheme(
      density: t < 0.5 ? density : other.density,
      xs: lerpDouble(xs, other.xs, t)!,
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      xxl: lerpDouble(xxl, other.xxl, t)!,
      xxxl: lerpDouble(xxxl, other.xxxl, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Oito2SpacingTheme &&
      other.density == density &&
      other.xs == xs &&
      other.sm == sm &&
      other.md == md &&
      other.lg == lg &&
      other.xl == xl &&
      other.xxl == xxl &&
      other.xxxl == xxxl;

  @override
  int get hashCode => Object.hash(density, xs, sm, md, lg, xl, xxl, xxxl);
}
