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

import '../window/fake_window_controller.dart';

const _linux = Oito2Platform(
  targetPlatform: TargetPlatform.linux,
  isWeb: false,
);
const _android = Oito2Platform(
  targetPlatform: TargetPlatform.android,
  isWeb: false,
);

/// Pumps an appearance panel that keeps its own preferences, starting
/// from [initial], in a [width]-pixel column on [platform], and returns a
/// getter of the current preferences.
Future<Oito2AppearancePreferences Function()> _pumpPanel(
  WidgetTester tester, {
  Oito2AppearancePreferences initial = const Oito2AppearancePreferences(),
  Oito2Platform platform = _linux,
  double width = 640,
  Locale locale = const Locale('en'),
  Oito2WindowController? controller,
  List<Widget> extraSections = const [],
}) async {
  tester.view.physicalSize = Size(width, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  var value = initial;
  await tester.pumpWidget(
    Oito2WindowScope(
      controller: controller,
      child: MaterialApp(
        theme: Oito2Theme.light(platform: platform),
        locale: locale,
        supportedLocales: Oito2Localizations.supportedLocales,
        localizationsDelegates: const [
          Oito2Localizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => Oito2AppearancePanel(
                value: value,
                onChanged: (next) => setState(() => value = next),
                extraSections: extraSections,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return () => value;
}

void main() {
  group('Oito2AppearancePreferences', () {
    test('round-trips through JSON', () {
      const prefs = Oito2AppearancePreferences(
        themeMode: ThemeMode.dark,
        highContrast: true,
        accent: Oito2AccentColor.green,
        followSystemAccent: true,
        roundness: Oito2Roundness.square,
        density: Oito2Density.compact,
        decoration: Oito2DecorationMode.serverSide,
      );
      expect(prefs.toJson(), {
        'themeMode': 'dark',
        'highContrast': true,
        'accent': 'green',
        'followSystemAccent': true,
        'roundness': 'square',
        'density': 'compact',
        'decoration': 'serverSide',
      });
      expect(Oito2AppearancePreferences.fromJson(prefs.toJson()), prefs);
      const defaults = Oito2AppearancePreferences();
      expect(Oito2AppearancePreferences.fromJson(defaults.toJson()), defaults);
    });

    test('missing keys and unknown values take the defaults', () {
      expect(
        Oito2AppearancePreferences.fromJson(const {
          'themeMode': 'sepia',
          'highContrast': 'yes',
          'accent': 'teal',
          'roundness': 7,
        }),
        const Oito2AppearancePreferences(),
      );
    });

    test('copyWith replaces and clears fields', () {
      const prefs = Oito2AppearancePreferences(
        roundness: Oito2Roundness.square,
        density: Oito2Density.spacious,
      );
      expect(
        prefs.copyWith(accent: Oito2AccentColor.pink).accent,
        Oito2AccentColor.pink,
      );
      expect(prefs.copyWith(clearRoundness: true).roundness, isNull);
      expect(prefs.copyWith(clearDensity: true).density, isNull);
      expect(prefs.copyWith().density, Oito2Density.spacious);
    });
  });

  group('Oito2Theme.fromPreferences', () {
    final purple = Oito2AccentColor.purple.color;
    final system = Oito2SystemSettings.fallback(_linux)
        .copyWith(accentColor: purple, roundness: Oito2Roundness.slightlyRound);

    test('follows the system where the preferences do', () {
      final theme = Oito2Theme.fromPreferences(
        const Oito2AppearancePreferences(),
        system,
        brightness: Brightness.light,
      );
      expect(
        theme,
        same(
          Oito2Theme.light(
            platform: _linux,
            roundness: Oito2Roundness.slightlyRound,
          ),
        ),
      );
    });

    test('takes the accent, contrast, radii and spacing it is given', () {
      const prefs = Oito2AppearancePreferences(
        accent: Oito2AccentColor.orange,
        highContrast: true,
        roundness: Oito2Roundness.square,
        density: Oito2Density.compact,
      );
      expect(
        Oito2Theme.fromPreferences(prefs, system, brightness: Brightness.dark),
        same(
          Oito2Theme.dark(
            platform: _linux,
            accent: Oito2AccentColor.orange.color,
            highContrast: true,
            roundness: Oito2Roundness.square,
            density: Oito2Density.compact,
          ),
        ),
      );
    });

    test('puts the system accent first when it follows it', () {
      const prefs = Oito2AppearancePreferences(followSystemAccent: true);
      expect(
        Oito2Theme.fromPreferences(prefs, system, brightness: Brightness.light),
        same(
          Oito2Theme.light(
            platform: _linux,
            accent: purple,
            roundness: Oito2Roundness.slightlyRound,
          ),
        ),
      );
      expect(
        Oito2Theme.fromPreferences(
          prefs,
          Oito2SystemSettings.fallback(_linux),
          brightness: Brightness.light,
        ),
        same(Oito2Theme.light(platform: _linux)),
      );
    });
  });

  group('Oito2WindowScope.decorationMode', () {
    testWidgets('switches a decorating controller to the mode', (tester) async {
      final window = FakeDecoratorWindowController();
      Widget scope(Oito2DecorationMode? mode) => Oito2WindowScope(
        controller: window,
        decorationMode: mode,
        child: const SizedBox(),
      );
      await tester.pumpWidget(scope(null));
      expect(window.modes, isEmpty);
      await tester.pumpWidget(scope(Oito2DecorationMode.auto));
      expect(window.modes, isEmpty);
      await tester.pumpWidget(scope(Oito2DecorationMode.serverSide));
      expect(window.modes, [Oito2DecorationMode.serverSide]);
      await tester.pumpWidget(scope(Oito2DecorationMode.serverSide));
      expect(window.modes, [Oito2DecorationMode.serverSide]);
    });
  });

  group('Oito2AppearancePanel', () {
    testWidgets('every control reports the changed preferences', (
      tester,
    ) async {
      final value = await _pumpPanel(tester);
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(value().themeMode, ThemeMode.dark);
      await tester.tap(find.text('High contrast'));
      await tester.pumpAndSettle();
      expect(value().highContrast, isTrue);
      await tester.tap(find.bySemanticsLabel('Green'));
      await tester.pumpAndSettle();
      expect(value().accent, Oito2AccentColor.green);
      await tester.tap(find.text('Use the system accent color'));
      await tester.pumpAndSettle();
      expect(value().followSystemAccent, isTrue);
      await tester.tap(find.text('Square'));
      await tester.pumpAndSettle();
      expect(value().roundness, Oito2Roundness.square);
      await tester.tap(find.text('Spacious'));
      await tester.pumpAndSettle();
      expect(value().density, Oito2Density.spacious);
      // "System" in the corners row follows the system again.
      await tester.tap(find.text('System').at(1));
      await tester.pumpAndSettle();
      expect(value().roundness, isNull);
      expect(value().density, Oito2Density.spacious);
    });

    testWidgets('the window group shows only for a decorating controller', (
      tester,
    ) async {
      await _pumpPanel(tester, controller: FakeWindowController());
      expect(find.text('Title bar and borders'), findsNothing);
      final window = FakeDecoratorWindowController();
      final value = await _pumpPanel(tester, controller: window);
      await tester.tap(find.text('App'));
      await tester.pumpAndSettle();
      expect(value().decoration, Oito2DecorationMode.clientSide);
    });

    testWidgets('touch platforms leave out the spacing row', (tester) async {
      await _pumpPanel(tester, platform: _android);
      expect(find.text('Corners'), findsOneWidget);
      expect(find.text('Spacing'), findsNothing);
    });

    testWidgets('extra sections come after the groups', (tester) async {
      await _pumpPanel(
        tester,
        extraSections: [
          Oito2PreferencesGroup(
            title: const Text('Language'),
            children: [
              Oito2PreferencesRow(
                title: const Text('Language'),
                control: const Text('English'),
              ),
            ],
          ),
        ],
      );
      expect(
        tester.getTopLeft(find.text('Language').first).dy,
        greaterThan(tester.getTopLeft(find.text('Shapes')).dy),
      );
    });

    testWidgets('fits a narrow touch window in Portuguese', (tester) async {
      await _pumpPanel(
        tester,
        platform: _android,
        width: 360,
        locale: const Locale('pt', 'BR'),
        controller: FakeDecoratorWindowController(),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Cor de destaque'), findsOneWidget);
      expect(find.text('Pouco arredondados'), findsOneWidget);
      // Narrow rows put the control below the title.
      expect(
        tester.getTopLeft(find.text('Pouco arredondados')).dy,
        greaterThan(tester.getBottomLeft(find.text('Cantos')).dy),
      );
    });
  });
}
