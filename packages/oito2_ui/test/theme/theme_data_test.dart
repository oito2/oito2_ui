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

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui/src/theme/components/inputs.dart'
    show HaloOutlineInputBorder;

import '../support/sample_roles.dart';

const _linux = Oito2Platform(
  targetPlatform: TargetPlatform.linux,
  isWeb: false,
);
const _windows = Oito2Platform(
  targetPlatform: TargetPlatform.windows,
  isWeb: false,
);
const _android = Oito2Platform(
  targetPlatform: TargetPlatform.android,
  isWeb: false,
);
const _web = Oito2Platform(targetPlatform: TargetPlatform.linux, isWeb: true);

const _focused = {WidgetState.focused};
const _none = <WidgetState>{};

/// The base light, dark and high-contrast schemes plus one scheme per
/// sample role set, keyed by a readable name.
Map<String, Oito2ColorTheme> _schemes() => {
  'base light': Oito2ColorTheme.light(),
  'base dark': Oito2ColorTheme.dark(),
  'base light HC': Oito2ColorTheme.light(highContrast: true),
  for (final MapEntry(key: name, value: roles) in sampleRoles.entries)
    name: Oito2ColorTheme.fromRoles(roles),
};

void main() {
  _schemes().forEach((name, colors) {
    group(name, () {
      final theme = Oito2Theme.fromColors(colors, platform: _linux);
      final s = colors.colorScheme;
      final semantic = colors.semantic;

      test('carries the scheme, background and extensions', () {
        expect(theme.useMaterial3, isTrue);
        expect(theme.colorScheme, s);
        expect(theme.brightness, colors.brightness);
        expect(theme.scaffoldBackgroundColor, colors.background);
        expect(theme.extension<Oito2SemanticColors>(), semantic);
        expect(theme.extension<Oito2ChromeColors>(), colors.chrome);
        expect(theme.extension<Oito2SyntaxTheme>()?.palette, colors.syntax);
      });

      test('text uses Inter in onSurface', () {
        final body = theme.textTheme.bodyMedium!;
        expect(body.fontFamily, Oito2Typography.fontFamily);
        expect(body.color, s.onSurface);
      });

      test('body text has no extra letter spacing', () {
        final text = theme.textTheme;
        for (final style in [text.bodyLarge, text.bodyMedium, text.bodySmall]) {
          expect(style!.letterSpacing, 0);
        }
      });

      test('text buttons and outlined buttons use the text-safe tone', () {
        expect(
          theme.textButtonTheme.style!.foregroundColor!.resolve(_none),
          semantic.primaryText,
        );
        expect(
          theme.outlinedButtonTheme.style!.foregroundColor!.resolve(_none),
          semantic.primaryText,
        );
        expect(
          theme.outlinedButtonTheme.style!.side!.resolve(_none)!.color,
          s.outline,
        );
      });

      test('filled buttons keep the primary fill', () {
        final style = theme.filledButtonTheme.style!;
        expect(style.backgroundColor!.resolve(_none), s.primary);
        expect(style.foregroundColor!.resolve(_none), s.onPrimary);
      });

      test('every button shows a 2-pixel focus ring', () {
        for (final style in [
          theme.filledButtonTheme.style!,
          theme.elevatedButtonTheme.style!,
          theme.outlinedButtonTheme.style!,
          theme.textButtonTheme.style!,
          theme.iconButtonTheme.style!,
          theme.segmentedButtonTheme.style!,
        ]) {
          final ring = style.side!.resolve(_focused)!;
          expect(ring.width, Oito2Sizes.focusBorderWidth);
          expect(ring.color, semantic.primaryText);
        }
      });

      test('selected toggles reach 3:1 on every surface', () {
        const selected = {WidgetState.selected};
        final fills = [
          theme.checkboxTheme.fillColor!.resolve(selected)!,
          theme.radioTheme.fillColor!.resolve(selected)!,
          theme.switchTheme.trackColor!.resolve(selected)!,
          theme.progressIndicatorTheme.color!,
          theme.sliderTheme.activeTrackColor!,
        ];
        for (final fill in fills) {
          expect(
            Oito2Contrast.minRatio(fill, colors.surfaces),
            greaterThanOrEqualTo(Oito2Contrast.nonTextAA),
          );
        }
        expect(
          Oito2Contrast.ratio(
            theme.checkboxTheme.fillColor!.resolve(selected)!,
            theme.checkboxTheme.checkColor!.resolve(selected)!,
          ),
          greaterThanOrEqualTo(Oito2Contrast.nonTextAA),
        );
      });

      test('input fields use outline, focus and error tones', () {
        final input = theme.inputDecorationTheme;
        expect(input.filled, isTrue);
        expect(input.fillColor, s.surfaceContainerHigh);
        HaloOutlineInputBorder border(Set<WidgetState> states) =>
            WidgetStateProperty.resolveAs(input.border, states)!
                as HaloOutlineInputBorder;
        expect(border({}).borderSide.color, s.outline);
        expect(border({}).halo, BorderSide.none);
        final focused = border({WidgetState.focused});
        expect(focused.borderSide.color, semantic.primaryText);
        expect(focused.borderSide.width, Oito2Sizes.focusBorderWidth);
        expect(
          border({WidgetState.error}).borderSide.color,
          semantic.errorText,
        );
        expect(input.errorStyle!.color, semantic.errorText);
        // Hovering adds a translucent halo of the focus or error tone.
        final hovered = border({WidgetState.hovered});
        expect(hovered.borderSide.color, s.outline);
        expect(hovered.halo.width, HaloOutlineInputBorder.haloWidth);
        expect(
          hovered.halo.color,
          semantic.primaryText.withValues(alpha: 0.16),
        );
        expect(
          border({WidgetState.hovered, WidgetState.error}).halo.color,
          semantic.errorText.withValues(alpha: 0.16),
        );
        expect(
          border({WidgetState.hovered, WidgetState.focused}).halo,
          BorderSide.none,
        );
        expect(
          border({WidgetState.hovered, WidgetState.disabled}).halo,
          BorderSide.none,
        );
        // The per-state fields stay null, so the resolved border applies.
        expect(input.enabledBorder, isNull);
        expect(input.focusedBorder, isNull);
      });

      test('text selection uses the primary at 35% alpha', () {
        expect(
          theme.textSelectionTheme.selectionColor,
          s.primary.withValues(alpha: 0.35),
        );
        expect(theme.textSelectionTheme.cursorColor, semantic.primaryText);
      });

      test('cards are flat with an outlineVariant border', () {
        final card = theme.cardTheme;
        expect(card.elevation, 0);
        final shape = card.shape! as RoundedRectangleBorder;
        expect(shape.side.color, s.outlineVariant);
        expect(shape.borderRadius, Oito2ShapeTheme.round.mAll);
      });

      test('modals use the chrome dialog tone with the card radius', () {
        expect(theme.dialogTheme.backgroundColor, colors.chrome.dialog);
        expect(
          (theme.dialogTheme.shape! as RoundedRectangleBorder).borderRadius,
          Oito2ShapeTheme.round.mAll,
        );
        // Dialogs stand out by their shadow, with no border line.
        expect(
          (theme.dialogTheme.shape! as RoundedRectangleBorder).side,
          BorderSide.none,
        );
        expect(theme.bottomSheetTheme.backgroundColor, colors.chrome.dialog);
        expect(
          theme.bottomSheetTheme.modalBackgroundColor,
          colors.chrome.dialog,
        );
      });

      test('chrome components use the chrome tones', () {
        expect(theme.appBarTheme.backgroundColor, colors.chrome.titleBar);
        expect(
          theme.navigationRailTheme.backgroundColor,
          colors.chrome.sidebar,
        );
      });
    });
  });

  testWidgets('the Inter license shows in the license page', (tester) async {
    Oito2Theme.light(platform: _linux);
    final packages = await tester.runAsync(() async {
      final names = <String>{};
      await for (final entry in LicenseRegistry.licenses) {
        names.addAll(entry.packages);
      }
      return names;
    });
    expect(packages, contains('Inter'));
  });

  group('caching', () {
    test('the same inputs return the same scheme and theme', () {
      expect(Oito2ColorTheme.light(), same(Oito2ColorTheme.light()));
      final roles = sampleRoles['roles light dim']!;
      expect(
        Oito2ColorTheme.fromRoles(roles),
        same(Oito2ColorTheme.fromRoles(roles)),
      );
      expect(
        Oito2Theme.light(platform: _linux),
        same(Oito2Theme.light(platform: _linux)),
      );
    });

    test('another font family reaches the text and the components', () {
      final theme = Oito2Theme.light(platform: _linux, fontFamily: 'Noto Sans');
      expect(theme.textTheme.bodyMedium!.fontFamily, 'Noto Sans');
      expect(theme.textTheme.titleLarge!.fontFamily, 'Noto Sans');
      expect(
        theme.filledButtonTheme.style!.textStyle!.resolve(_none)!.fontFamily,
        'Noto Sans',
      );
      expect(
        theme.textTheme.bodyMedium!.fontFamilyFallback,
        Oito2Typography.fontFamilyFallback,
      );
      expect(
        Oito2Theme.light(platform: _linux, fontFamily: 'Noto Sans'),
        same(theme),
      );
      expect(Oito2Theme.light(platform: _linux), isNot(same(theme)));
    });

    test('fromRoles honors high contrast', () {
      final roles = sampleRoles['roles light dim']!;
      final normal = Oito2ColorTheme.fromRoles(roles);
      final high = Oito2ColorTheme.fromRoles(roles, highContrast: true);
      expect(high.highContrast, isTrue);
      expect(
        Oito2Contrast.ratio(
          high.colorScheme.onSurfaceVariant,
          high.colorScheme.surface,
        ),
        greaterThanOrEqualTo(Oito2Contrast.textAAA),
      );
      expect(normal.highContrast, isFalse);
    });
  });

  group('platform adaptation', () {
    test('pointer platforms use compact controls without splashes', () {
      for (final platform in [_linux, _windows, _web]) {
        final theme = Oito2Theme.light(platform: platform);
        expect(theme.visualDensity, VisualDensity.comfortable);
        expect(theme.materialTapTargetSize, MaterialTapTargetSize.shrinkWrap);
        expect(theme.splashFactory, NoSplash.splashFactory);
        expect(
          theme.filledButtonTheme.style!.minimumSize!.resolve(_none)!.height,
          Oito2Sizes.buttonHeight - theme.visualDensity.baseSizeAdjustment.dy,
        );
        expect(theme.appBarTheme.toolbarHeight, Oito2Sizes.titleBarHeight);
      }
    });

    test('touch platforms use standard density and padded targets', () {
      final theme = Oito2Theme.light(platform: _android);
      expect(theme.visualDensity, VisualDensity.standard);
      expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
      expect(theme.splashFactory, isNot(NoSplash.splashFactory));
      expect(
        theme.filledButtonTheme.style!.minimumSize!.resolve(_none)!.height,
        Oito2Sizes.touchButtonHeight,
      );
      expect(theme.appBarTheme.toolbarHeight, isNull);
    });

    test('native Linux centers the app bar title', () {
      expect(Oito2Theme.light(platform: _linux).appBarTheme.centerTitle, true);
      expect(
        Oito2Theme.light(platform: _windows).appBarTheme.centerTitle,
        isNull,
      );
      expect(Oito2Theme.light(platform: _web).appBarTheme.centerTitle, isNull);
    });

    test('the theme platform follows the given platform', () {
      expect(
        Oito2Theme.light(platform: _windows).platform,
        TargetPlatform.windows,
      );
    });

    test('page transitions use the desktop builder on Linux and Windows', () {
      final builders = Oito2Theme.light(platform: _linux)
          .pageTransitionsTheme
          .builders;
      expect(
        builders[TargetPlatform.linux],
        isA<Oito2DesktopPageTransitionsBuilder>(),
      );
      expect(
        builders[TargetPlatform.windows],
        isA<Oito2DesktopPageTransitionsBuilder>(),
      );
      final defaults = const PageTransitionsTheme().builders;
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ]) {
        expect(builders[platform], defaults[platform]);
      }
    });
  });

  group('builders', () {
    test('light, dark and fromColors wrap Oito2ColorTheme', () {
      const accent = Color(0xFF3A944A);
      expect(
        Oito2Theme.light(accent: accent, platform: _linux).colorScheme,
        Oito2ColorScheme.light(accent: accent),
      );
      expect(
        Oito2Theme.dark(highContrast: true, platform: _linux).colorScheme,
        Oito2ColorScheme.dark(highContrast: true),
      );
      final colors = Oito2ColorTheme.fromRoles(
        sampleRoles['roles dark lifted']!,
      );
      expect(
        Oito2Theme.fromColors(colors, platform: _linux).colorScheme,
        colors.colorScheme,
      );
    });

    test('fromSystem uses the brand accent and the system contrast', () {
      final settings = Oito2SystemSettings.fallback(_windows).copyWith(
        accentColor: Oito2AccentColor.orange.color,
        highContrast: true,
      );
      final theme = Oito2Theme.fromSystem(
        settings,
        brightness: Brightness.dark,
      );
      expect(
        theme.colorScheme,
        Oito2ColorScheme.dark(
          accent: Oito2AccentColor.fallback.color,
          highContrast: true,
        ),
      );
      expect(theme.platform, TargetPlatform.windows);
    });

    test('fromSystem uses an explicit accent over the system one', () {
      final settings = Oito2SystemSettings.fallback(_linux)
          .copyWith(accentColor: Oito2AccentColor.orange.color);
      expect(
        Oito2Theme.fromSystem(
          settings,
          brightness: Brightness.light,
          accent: Oito2AccentColor.cyan.color,
        ).colorScheme,
        Oito2ColorScheme.light(accent: Oito2AccentColor.cyan.color),
      );
    });

    test('fromSystem with followSystemAccent uses the system accent', () {
      final settings = Oito2SystemSettings.fallback(_linux)
          .copyWith(accentColor: Oito2AccentColor.orange.color);
      expect(
        Oito2Theme.fromSystem(
          settings,
          brightness: Brightness.light,
          accent: Oito2AccentColor.cyan.color,
          followSystemAccent: true,
        ).colorScheme,
        Oito2ColorScheme.light(accent: Oito2AccentColor.orange.color),
      );
    });

    test('roundness shapes the components by role', () {
      for (final roundness in Oito2Roundness.values) {
        final shape = Oito2ShapeTheme.forRoundness(roundness);
        final theme = Oito2Theme.light(platform: _linux, roundness: roundness);
        // A stadium is the full radius of the round level.
        BorderRadiusGeometry? radiusOf(ShapeBorder? border) =>
            border is StadiumBorder
            ? Oito2ShapeTheme.round.fullAll
            : (border! as RoundedRectangleBorder).borderRadius;
        expect(theme.extension<Oito2ShapeTheme>(), shape);
        expect(
          radiusOf(theme.filledButtonTheme.style!.shape!.resolve({})),
          shape.fullAll,
          reason: '$roundness button',
        );
        expect(
          radiusOf(theme.iconButtonTheme.style!.shape!.resolve({})),
          shape.fullAll,
        );
        expect(
          (WidgetStateProperty.resolveAs(
                    theme.inputDecorationTheme.border,
                    <WidgetState>{},
                  )!
                  as OutlineInputBorder)
              .borderRadius,
          shape.sAll,
        );
        expect(radiusOf(theme.chipTheme.shape), shape.sAll);
        expect(
          radiusOf(theme.listTileTheme.shape as OutlinedBorder?),
          shape.sAll,
        );
        expect(radiusOf(theme.cardTheme.shape), shape.mAll);
        expect(
          radiusOf(theme.menuTheme.style!.shape!.resolve({})),
          shape.xsAll,
        );
        expect(radiusOf(theme.popupMenuTheme.shape), shape.xsAll);
        expect(
          radiusOf(theme.menuButtonTheme.style!.shape!.resolve({})),
          shape.xsAll,
        );
        expect(radiusOf(theme.dialogTheme.shape), shape.mAll);
        expect(radiusOf(theme.checkboxTheme.shape), shape.xsAll);
      }
    });

    test('badges show their count in the caption with tabular figures', () {
      final theme = Oito2Theme.light();
      final style = theme.badgeTheme.textStyle!;
      expect(style.fontSize, Oito2Typography.captionSize);
      expect(style.fontFeatures, Oito2Typography.tabularFigures);
    });

    test('fromSystem takes the roundness the system reports', () {
      final settings = Oito2SystemSettings.fallback(_linux)
          .copyWith(roundness: Oito2Roundness.square);
      expect(
        Oito2Theme.fromSystem(
          settings,
          brightness: Brightness.light,
        ).extension<Oito2ShapeTheme>(),
        Oito2ShapeTheme.square,
      );
      expect(
        Oito2Theme.fromSystem(
          settings,
          brightness: Brightness.light,
          roundness: Oito2Roundness.slightlyRound,
        ).extension<Oito2ShapeTheme>(),
        Oito2ShapeTheme.slightlyRound,
      );
      expect(
        Oito2Theme.fromSystem(
          Oito2SystemSettings.fallback(_linux),
          brightness: Brightness.dark,
        ).extension<Oito2ShapeTheme>(),
        Oito2ShapeTheme.round,
      );
    });

    test('the theme carries the spacing of its density on pointer '
        'platforms, and the standard spacing on touch', () {
      for (final density in Oito2Density.values) {
        expect(
          Oito2Theme.light(
            platform: _linux,
            density: density,
          ).extension<Oito2SpacingTheme>(),
          Oito2SpacingTheme.forDensity(density),
        );
        expect(
          Oito2Theme.dark(
            platform: const Oito2Platform(
              targetPlatform: TargetPlatform.android,
              isWeb: false,
            ),
            density: density,
          ).extension<Oito2SpacingTheme>(),
          Oito2SpacingTheme.standard,
        );
      }
    });

    test('fromSystem takes the density the system reports', () {
      final settings = Oito2SystemSettings.fallback(_linux)
          .copyWith(density: Oito2Density.compact);
      expect(
        Oito2Theme.fromSystem(
          settings,
          brightness: Brightness.light,
        ).extension<Oito2SpacingTheme>(),
        Oito2SpacingTheme.compact,
      );
      expect(
        Oito2Theme.fromSystem(
          settings,
          brightness: Brightness.light,
          density: Oito2Density.spacious,
        ).extension<Oito2SpacingTheme>(),
        Oito2SpacingTheme.spacious,
      );
      expect(
        Oito2Theme.fromSystem(
          Oito2SystemSettings.fallback(_linux),
          brightness: Brightness.dark,
        ).extension<Oito2SpacingTheme>(),
        Oito2SpacingTheme.standard,
      );
    });

    test('themes with another density are cached apart', () {
      final standard = Oito2Theme.light(platform: _linux);
      final compact = Oito2Theme.light(
        platform: _linux,
        density: Oito2Density.compact,
      );
      expect(identical(standard, compact), isFalse);
      expect(identical(standard, Oito2Theme.light(platform: _linux)), isTrue);
    });

    test('themes with another roundness are cached apart', () {
      final round = Oito2Theme.light(platform: _linux);
      final square = Oito2Theme.light(
        platform: _linux,
        roundness: Oito2Roundness.square,
      );
      expect(identical(round, square), isFalse);
      expect(identical(round, Oito2Theme.light(platform: _linux)), isTrue);
    });

    test('fromSystem with followSystemAccent falls back without one', () {
      final settings = Oito2SystemSettings.fallback(_linux);
      expect(settings.accentColor, isNull);
      expect(
        Oito2Theme.fromSystem(
          settings,
          brightness: Brightness.dark,
          accent: Oito2AccentColor.cyan.color,
          followSystemAccent: true,
        ).colorScheme,
        Oito2ColorScheme.dark(accent: Oito2AccentColor.cyan.color),
      );
      expect(
        Oito2Theme.fromSystem(
          settings,
          brightness: Brightness.dark,
          followSystemAccent: true,
        ).colorScheme,
        Oito2ColorScheme.dark(),
      );
    });
  });

  group('rendered components', () {
    Future<void> pump(
      WidgetTester tester,
      Oito2Platform platform,
      Widget child,
    ) {
      return tester.pumpWidget(
        MaterialApp(
          theme: Oito2Theme.light(platform: platform),
          home: Scaffold(body: Center(child: child)),
        ),
      );
    }

    testWidgets('clickable controls show the click cursor on Linux', (
      tester,
    ) async {
      await pump(
        tester,
        _linux,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(onPressed: () {}, child: const Text('Filled')),
            TextButton(onPressed: () {}, child: const Text('Text')),
            IconButton(
              onPressed: () {},
              tooltip: 'Icon',
              icon: const Icon(Icons.add),
            ),
            Checkbox(value: false, onChanged: (_) {}),
            Switch(value: false, onChanged: (_) {}),
            Oito2Expandable(
              header: const Text('Header'),
              child: const SizedBox(),
            ),
            TextButton(onPressed: null, child: const Text('Disabled')),
          ],
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      Future<MouseCursor?> cursorOver(Finder finder) async {
        await mouse.moveTo(tester.getCenter(finder));
        await tester.pump();
        return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
      }

      for (final finder in [
        find.byType(FilledButton),
        find.text('Text'),
        find.byType(IconButton),
        find.byType(Checkbox),
        find.byType(Switch),
        find.text('Header'),
      ]) {
        expect(await cursorOver(finder), SystemMouseCursors.click);
      }
      expect(await cursorOver(find.text('Disabled')), SystemMouseCursors.basic);
    });

    testWidgets('dials, rail labels, recorders and sheet handles show the '
        'click cursor', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: Oito2Theme.light(platform: _linux),
          localizationsDelegates: const [Oito2Localizations.delegate],
          home: Scaffold(
            body: Builder(
              builder: (context) => Row(
                children: [
                  SizedBox(
                    height: 300,
                    child: Oito2NavigationRail(
                      style: Oito2NavigationRailStyle.labelled,
                      items: const [
                        Oito2NavigationItem(
                          icon: Icon(Icons.home),
                          label: 'Home',
                        ),
                        Oito2NavigationItem(
                          icon: Icon(Icons.star),
                          label: 'Starred',
                        ),
                      ],
                      selectedIndex: 0,
                      onDestinationSelected: (_) {},
                    ),
                  ),
                  Oito2AngleSlider(value: 90, onChanged: (_) {}, size: 80),
                  Oito2ShortcutRecorder(value: null, onChanged: (_) {}),
                  TextButton(
                    onPressed: () => showOito2Sheet<void>(
                      context,
                      side: Oito2SheetSide.bottom,
                      snapPoints: const [0.3, 0.8],
                      builder: (context) => const Oito2Sheet(
                        title: Text('Sheet'),
                        child: SizedBox(),
                      ),
                    ),
                    child: const Text('Open'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      Future<MouseCursor?> cursorAt(Offset position) async {
        await mouse.moveTo(position);
        await tester.pump();
        return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
      }

      expect(
        await cursorAt(tester.getCenter(find.text('Starred'))),
        SystemMouseCursors.click,
      );
      expect(
        await cursorAt(tester.getCenter(find.byType(Oito2AngleSlider))),
        SystemMouseCursors.click,
      );
      expect(
        await cursorAt(tester.getCenter(find.byType(Oito2ShortcutRecorder))),
        SystemMouseCursors.click,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      // The handle sits right above the sheet content.
      final sheet = tester.getRect(find.byType(Oito2Sheet));
      expect(
        await cursorAt(Offset(sheet.center.dx, sheet.top - 12)),
        SystemMouseCursors.click,
      );
    });

    testWidgets('buttons are 32 tall on pointer platforms', (tester) async {
      await pump(
        tester,
        _linux,
        FilledButton(onPressed: () {}, child: const Text('Save')),
      );
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        Oito2Sizes.buttonHeight,
      );
    });

    testWidgets('buttons grow with a large text scale', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: Oito2Theme.light(platform: _linux),
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: 3,
            maxScaleFactor: 3,
            child: Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FilledButton(onPressed: () {}, child: const Text('Save')),
                    MenuItemButton(onPressed: () {}, child: const Text('Open')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      for (final type in [FilledButton, MenuItemButton]) {
        final button = tester.getRect(find.byType(type));
        final label = tester.getRect(
          find.descendant(of: find.byType(type), matching: find.byType(Text)),
        );
        expect(button.height, greaterThan(Oito2Sizes.buttonHeight));
        expect(label.top, greaterThanOrEqualTo(button.top));
        expect(label.bottom, lessThanOrEqualTo(button.bottom));
      }
    });

    testWidgets('buttons keep a 48 tap target on touch platforms', (
      tester,
    ) async {
      await pump(
        tester,
        _android,
        FilledButton(onPressed: () {}, child: const Text('Save')),
      );
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        Oito2Sizes.minTouchTarget,
      );
    });

    testWidgets('icon buttons are square on pointer platforms', (tester) async {
      await pump(
        tester,
        _linux,
        IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
      );
      expect(
        tester.getSize(find.byType(IconButton)),
        const Size.square(Oito2Sizes.buttonHeight),
      );
    });

    testWidgets('a text field shows its error in the error text tone', (
      tester,
    ) async {
      await pump(
        tester,
        _linux,
        const SizedBox(
          width: 240,
          child: TextField(decoration: InputDecoration(errorText: 'Required')),
        ),
      );
      final text = tester.widget<Text>(find.text('Required'));
      final style = DefaultTextStyle.of(tester.element(find.text('Required')))
          .style
          .merge(text.style);
      expect(style.color, Oito2ColorTheme.light().semantic.errorText);
    });

    testWidgets('the desktop page transition runs to completion', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          theme: Oito2Theme.light(platform: _linux),
          home: const Text('first'),
        ),
      );
      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Text('second')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('second'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('first'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
