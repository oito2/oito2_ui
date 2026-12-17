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

import 'package:oito2_ui_tokens/oito2_ui_tokens.dart';
import 'package:test/test.dart';

import 'src/dtcg_reader.dart';
import 'src/manifest.g.dart';

void main() {
  final source = readSource();

  test('every source token has exactly one generated constant', () {
    expect(tokenManifest.keys.toList(), source.keys.toList());
  });

  group('generated constants equal the source values', () {
    for (final path in source.keys) {
      test(path, () {
        expect(tokenManifest[path], equals(expectedValue(source, path)));
      });
    }
  });

  test('references become the constant they point at', () {
    expect(Oito2ColorTokens.statusLightLink, Oito2ColorTokens.statusLightInfo);
    expect(Oito2ColorTokens.statusDarkLink, Oito2ColorTokens.statusDarkInfo);
  });

  test('known values', () {
    expect(Oito2ColorTokens.accentBlue, 0xFF008CFF);
    expect(Oito2RadiusTokens.roundFull, 9999);
    expect(Oito2DensityTokens.spaciousXxxl, 64);
    expect(Oito2SizeTokens.minTouchTarget, 48);
    expect(Oito2MotionTokens.durationNormal, const Duration(milliseconds: 160));
    expect(
      Oito2MotionTokens.easingStandard,
      const Oito2CubicBezier(0.2, 0, 0, 1),
    );
    expect(Oito2TypographyTokens.fontFamilyFallback.first, 'Ubuntu');
    final title = Oito2TypographyTokens.scaleTitleMedium;
    expect(title.fontFamily, 'Inter');
    expect(title.fontSize * title.lineHeight, 22);
  });
}
