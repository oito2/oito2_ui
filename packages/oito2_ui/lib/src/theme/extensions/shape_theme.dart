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

/// The corner radii of components for one [Oito2Roundness].
///
/// The scale has five steps, assigned by role:
///
/// - [xs]: check boxes and other very small marks, and menus and
///   dropdown lists with their items;
/// - [s]: text fields, navigation and sidebar items, chips, tooltips,
///   other small surfaces and the islands of the oito2 layout;
/// - [m]: cards, popovers, dialogs, sheets and the window of client-side
///   decorations;
/// - [l]: large surfaces of the app, unused by the built-in widgets;
/// - [full]: buttons, the search field and badges, a pill with [round].
///
/// The theme built by `Oito2Theme` carries it; read it with [of].
@immutable
class Oito2ShapeTheme extends ThemeExtension<Oito2ShapeTheme> {
  /// Creates a shape theme from explicit radii.
  const Oito2ShapeTheme({
    required this.roundness,
    required this.xs,
    required this.s,
    required this.m,
    required this.l,
    required this.full,
  });

  /// The [Oito2Roundness.round] scale: 4, 8, 16, 32 and a pill.
  static const round = Oito2ShapeTheme(
    roundness: Oito2Roundness.round,
    xs: 4,
    s: 8,
    m: 16,
    l: 32,
    full: pill,
  );

  /// The [Oito2Roundness.slightlyRound] scale: 2, then 8 for every other
  /// step.
  static const slightlyRound = Oito2ShapeTheme(
    roundness: Oito2Roundness.slightlyRound,
    xs: 2,
    s: 8,
    m: 8,
    l: 8,
    full: 8,
  );

  /// The [Oito2Roundness.square] scale: 2 for every step.
  static const square = Oito2ShapeTheme(
    roundness: Oito2Roundness.square,
    xs: 2,
    s: 2,
    m: 2,
    l: 2,
    full: 2,
  );

  /// A radius large enough to round any control into a pill: 9999.
  static const double pill = 9999;

  /// Returns the scale of [roundness].
  static Oito2ShapeTheme forRoundness(Oito2Roundness roundness) =>
      switch (roundness) {
        Oito2Roundness.round => round,
        Oito2Roundness.slightlyRound => slightlyRound,
        Oito2Roundness.square => square,
      };

  /// Returns the shape theme of the closest [Theme], or [round] when it
  /// has none.
  static Oito2ShapeTheme of(BuildContext context) =>
      Theme.of(context).extension<Oito2ShapeTheme>() ?? round;

  /// The roundness level this scale belongs to.
  final Oito2Roundness roundness;

  /// The radius of check boxes and other very small marks.
  final double xs;

  /// The radius of text fields, menu and navigation items, chips and
  /// other small surfaces.
  final double s;

  /// The radius of cards, popovers, menus, dialogs and sheets.
  final double m;

  /// The radius of large surfaces of the app, unused by the built-in
  /// widgets.
  final double l;

  /// The radius of buttons, the search field and badges.
  final double full;

  /// [xs] as a uniform [BorderRadius].
  BorderRadius get xsAll => BorderRadius.circular(xs);

  /// [s] as a uniform [BorderRadius].
  BorderRadius get sAll => BorderRadius.circular(s);

  /// [m] as a uniform [BorderRadius].
  BorderRadius get mAll => BorderRadius.circular(m);

  /// [l] as a uniform [BorderRadius].
  BorderRadius get lAll => BorderRadius.circular(l);

  /// [full] as a uniform [BorderRadius].
  BorderRadius get fullAll => BorderRadius.circular(full);

  /// Returns the outline of a control with the [full] radius, with [side]
  /// as its border: a [StadiumBorder] when [roundness] is
  /// [Oito2Roundness.round], whose ends are exact half circles, and a
  /// [RoundedRectangleBorder] with [fullAll] otherwise.
  OutlinedBorder fullShape({BorderSide side = BorderSide.none}) =>
      roundness == Oito2Roundness.round
      ? StadiumBorder(side: side)
      : RoundedRectangleBorder(borderRadius: fullAll, side: side);

  @override
  Oito2ShapeTheme copyWith({
    Oito2Roundness? roundness,
    double? xs,
    double? s,
    double? m,
    double? l,
    double? full,
  }) {
    return Oito2ShapeTheme(
      roundness: roundness ?? this.roundness,
      xs: xs ?? this.xs,
      s: s ?? this.s,
      m: m ?? this.m,
      l: l ?? this.l,
      full: full ?? this.full,
    );
  }

  @override
  Oito2ShapeTheme lerp(Oito2ShapeTheme? other, double t) {
    if (other == null) return this;
    return Oito2ShapeTheme(
      roundness: t < 0.5 ? roundness : other.roundness,
      xs: lerpDouble(xs, other.xs, t)!,
      s: lerpDouble(s, other.s, t)!,
      m: lerpDouble(m, other.m, t)!,
      l: lerpDouble(l, other.l, t)!,
      full: lerpDouble(full, other.full, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Oito2ShapeTheme &&
      other.roundness == roundness &&
      other.xs == xs &&
      other.s == s &&
      other.m == m &&
      other.l == l &&
      other.full == full;

  @override
  int get hashCode => Object.hash(roundness, xs, s, m, l, full);
}
