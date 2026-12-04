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

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

void main() {
  test('each roundness level has the COSMIC radius scale', () {
    List<double> scale(Oito2ShapeTheme t) => [t.xs, t.s, t.m, t.l, t.full];
    expect(scale(Oito2ShapeTheme.round), [4, 8, 16, 32, 9999]);
    expect(scale(Oito2ShapeTheme.slightlyRound), [2, 8, 8, 8, 8]);
    expect(scale(Oito2ShapeTheme.square), [2, 2, 2, 2, 2]);
    for (final roundness in Oito2Roundness.values) {
      final shape = Oito2ShapeTheme.forRoundness(roundness);
      expect(shape.roundness, roundness);
      final steps = scale(shape);
      for (var i = 1; i < steps.length; i++) {
        expect(steps[i], greaterThanOrEqualTo(steps[i - 1]));
      }
    }
  });

  test('border radius getters match their radius values', () {
    const shape = Oito2ShapeTheme.round;
    expect(shape.xsAll, BorderRadius.circular(shape.xs));
    expect(shape.sAll, BorderRadius.circular(shape.s));
    expect(shape.mAll, BorderRadius.circular(shape.m));
    expect(shape.lAll, BorderRadius.circular(shape.l));
    expect(shape.fullAll, BorderRadius.circular(shape.full));
  });

  test('the full shape is a stadium at the round level only', () {
    const side = BorderSide(width: 2);
    expect(
      Oito2ShapeTheme.round.fullShape(side: side),
      const StadiumBorder(side: side),
    );
    for (final roundness in [
      Oito2Roundness.slightlyRound,
      Oito2Roundness.square,
    ]) {
      final shape = Oito2ShapeTheme.forRoundness(roundness);
      expect(
        shape.fullShape(side: side),
        RoundedRectangleBorder(borderRadius: shape.fullAll, side: side),
      );
    }
  });

  test('the shape theme copies, compares and interpolates', () {
    const round = Oito2ShapeTheme.round;
    const square = Oito2ShapeTheme.square;
    expect(round.copyWith(), round);
    expect(round.copyWith(m: 2).m, 2);
    expect(round.lerp(square, 0), round);
    expect(round.lerp(square, 1), square);
    expect(round.lerp(square, 0.5).s, 5);
    expect(round.lerp(null, 0.5), round);
    expect(round.hashCode, Oito2ShapeTheme.round.copyWith().hashCode);
  });

  test('each density has the COSMIC spacing scale', () {
    List<double> scale(Oito2SpacingTheme t) => [
      t.xs,
      t.sm,
      t.md,
      t.lg,
      t.xl,
      t.xxl,
      t.xxxl,
    ];
    expect(scale(Oito2SpacingTheme.compact), [4, 4, 8, 8, 16, 24, 32]);
    expect(scale(Oito2SpacingTheme.standard), [4, 8, 12, 16, 24, 32, 48]);
    expect(scale(Oito2SpacingTheme.spacious), [8, 12, 16, 24, 32, 48, 64]);
    expect(scale(Oito2SpacingTheme.standard), [
      Oito2Spacing.xs,
      Oito2Spacing.sm,
      Oito2Spacing.md,
      Oito2Spacing.lg,
      Oito2Spacing.xl,
      Oito2Spacing.xxl,
      Oito2Spacing.xxxl,
    ]);
    for (final density in Oito2Density.values) {
      expect(Oito2SpacingTheme.forDensity(density).density, density);
    }
  });

  test('the spacing theme copies, compares and interpolates', () {
    const compact = Oito2SpacingTheme.compact;
    const spacious = Oito2SpacingTheme.spacious;
    expect(compact.copyWith(), compact);
    expect(compact.copyWith(md: 2).md, 2);
    expect(compact.lerp(spacious, 0), compact);
    expect(compact.lerp(spacious, 1), spacious);
    expect(compact.lerp(spacious, 0.5).lg, 16);
    expect(compact.lerp(null, 0.5), compact);
    expect(compact.hashCode, Oito2SpacingTheme.compact.copyWith().hashCode);
  });

  test('spacing follows the 4-point scale above xxs', () {
    const spacing = [
      Oito2Spacing.xs,
      Oito2Spacing.sm,
      Oito2Spacing.md,
      Oito2Spacing.lg,
      Oito2Spacing.page,
      Oito2Spacing.xl,
      Oito2Spacing.xxl,
      Oito2Spacing.xxxl,
    ];
    for (final value in spacing) {
      expect(value % 4, 0, reason: '$value');
    }
    for (var i = 1; i < spacing.length; i++) {
      expect(spacing[i], greaterThan(spacing[i - 1]));
    }
  });

  test('controls meet the minimum pointer target size', () {
    expect(
      Oito2Sizes.buttonHeight,
      greaterThanOrEqualTo(Oito2Sizes.minPointerTarget),
    );
    expect(
      Oito2Sizes.windowControlSize,
      greaterThanOrEqualTo(Oito2Sizes.minPointerTarget),
    );
    expect(
      Oito2Sizes.titleBarItemHeight,
      lessThanOrEqualTo(Oito2Sizes.titleBarHeight),
    );
  });
}
