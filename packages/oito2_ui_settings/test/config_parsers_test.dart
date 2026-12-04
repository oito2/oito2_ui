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

import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:oito2_ui/oito2_ui.dart' show Oito2Density, Oito2Roundness;
import 'package:oito2_ui_settings/oito2_ui_settings.dart';

void main() {
  group('iniValue', () {
    const kwinrc = '''
# KWin settings
[Desktops]
Number=4

[org.kde.kdecoration2]
BorderSize=Normal
ButtonsOnLeft = XIA
ButtonsOnRight=M
library=org.kde.breeze

[Windows][Rules]
ButtonsOnLeft=ignored
''';

    test('reads a key in its group and trims spaces', () {
      expect(
        Oito2ConfigParsers.iniValue(
          kwinrc,
          'org.kde.kdecoration2',
          'ButtonsOnLeft',
        ),
        'XIA',
      );
      expect(
        Oito2ConfigParsers.iniValue(
          kwinrc,
          'org.kde.kdecoration2',
          'ButtonsOnRight',
        ),
        'M',
      );
    });

    test('keeps groups apart and supports nested KDE groups', () {
      expect(Oito2ConfigParsers.iniValue(kwinrc, 'Desktops', 'Number'), '4');
      expect(
        Oito2ConfigParsers.iniValue(kwinrc, 'Windows][Rules', 'ButtonsOnLeft'),
        'ignored',
      );
    });

    test('returns null for missing groups, keys and comments', () {
      expect(Oito2ConfigParsers.iniValue(kwinrc, 'Nope', 'Number'), isNull);
      expect(
        Oito2ConfigParsers.iniValue(kwinrc, 'Desktops', 'Missing'),
        isNull,
      );
      expect(Oito2ConfigParsers.iniValue('', 'Desktops', 'Number'), isNull);
    });
  });

  group('xfconfProperty', () {
    const xml = '''
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="box_move" type="bool" value="false"/>
    <property name="button_layout" type="string" value="CHM|O"/>
    <property name="title_font" type="string" value="Sans &amp; Serif Bold 9"/>
  </property>
</channel>
''';

    test('reads a property value', () {
      expect(Oito2ConfigParsers.xfconfProperty(xml, 'button_layout'), 'CHM|O');
    });

    test('unescapes XML entities', () {
      expect(
        Oito2ConfigParsers.xfconfProperty(xml, 'title_font'),
        'Sans & Serif Bold 9',
      );
    });

    test('returns null for a missing property', () {
      expect(Oito2ConfigParsers.xfconfProperty(xml, 'missing'), isNull);
    });
  });

  test('cosmicBool parses true and false only', () {
    expect(Oito2ConfigParsers.cosmicBool('true\n'), isTrue);
    expect(Oito2ConfigParsers.cosmicBool(' false '), isFalse);
    expect(Oito2ConfigParsers.cosmicBool('maybe'), isNull);
  });

  test('cosmicOptionalInt parses Some(n) and bare numbers', () {
    expect(Oito2ConfigParsers.cosmicOptionalInt('Some(48)\n'), 48);
    expect(Oito2ConfigParsers.cosmicOptionalInt('Some( 32 )'), 32);
    expect(Oito2ConfigParsers.cosmicOptionalInt(' 24 '), 24);
    expect(Oito2ConfigParsers.cosmicOptionalInt('None'), isNull);
    expect(Oito2ConfigParsers.cosmicOptionalInt('Some(big)'), isNull);
  });

  test('cosmicDensity reads the three densities and nothing else', () {
    expect(Oito2ConfigParsers.cosmicDensity('Compact'), Oito2Density.compact);
    expect(
      Oito2ConfigParsers.cosmicDensity(' Standard\n'),
      Oito2Density.standard,
    );
    expect(Oito2ConfigParsers.cosmicDensity('Spacious'), Oito2Density.spacious);
    expect(Oito2ConfigParsers.cosmicDensity('compact'), isNull);
    expect(Oito2ConfigParsers.cosmicDensity('Some(Compact)'), isNull);
    expect(Oito2ConfigParsers.cosmicDensity(''), isNull);
  });

  test('cosmicRoundness reads the level from radius_m', () {
    String radii(double m, {String open = '(', String close = ')'}) =>
        '(\n    radius_0: ${open}0.0, 0.0, 0.0, 0.0$close,\n'
        '    radius_xs: ${open}4.0, 4.0, 4.0, 4.0$close,\n'
        '    radius_s: ${open}8.0, 8.0, 8.0, 8.0$close,\n'
        '    radius_m: $open$m, $m, $m, $m$close,\n'
        '    radius_l: ${open}32.0, 32.0, 32.0, 32.0$close,\n'
        ')';
    expect(Oito2ConfigParsers.cosmicRoundness(radii(16)), Oito2Roundness.round);
    expect(
      Oito2ConfigParsers.cosmicRoundness(radii(8)),
      Oito2Roundness.slightlyRound,
    );
    expect(Oito2ConfigParsers.cosmicRoundness(radii(2)), Oito2Roundness.square);
    expect(
      Oito2ConfigParsers.cosmicRoundness(radii(16, open: '[', close: ']')),
      Oito2Roundness.round,
    );
    expect(Oito2ConfigParsers.cosmicRoundness('(radius_s: (8.0))'), isNull);
    expect(Oito2ConfigParsers.cosmicRoundness('garbage'), isNull);
  });

  test('kdeColor parses r,g,b triples', () {
    expect(Oito2ConfigParsers.kdeColor('61,174,233'), const Color(0xFF3DAEE9));
    expect(Oito2ConfigParsers.kdeColor(' 1, 2, 3 '), const Color(0xFF010203));
    expect(Oito2ConfigParsers.kdeColor('256,0,0'), isNull);
    expect(Oito2ConfigParsers.kdeColor('1,2'), isNull);
    expect(Oito2ConfigParsers.kdeColor('red'), isNull);
  });
}
