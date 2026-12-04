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
import 'package:oito2_ui_test_utils/oito2_ui_test_utils.dart';

void main() {
  testWidgets('inner spacing follows the density of the theme', (tester) async {
    Future<(double, double)> measure(Oito2Density density) async {
      await pumpOito2(
        tester,
        const Center(
          child: Oito2Tile(
            leading: Icon(LucideIcons.wifi),
            title: Text('Wi-Fi'),
          ),
        ),
        theme: Oito2Theme.light(platform: testPlatform, density: density),
      );
      // The app animates from the previous theme to the new one.
      await tester.pumpAndSettle();
      final tile = tester.getRect(find.byType(Oito2Tile));
      final title = tester.getRect(find.text('Wi-Fi'));
      return (tile.height, title.left - tile.left);
    }

    final (compactHeight, compactInset) = await measure(Oito2Density.compact);
    final (height, inset) = await measure(Oito2Density.standard);
    final (spaciousHeight, spaciousInset) = await measure(
      Oito2Density.spacious,
    );
    // The tile pads its content with the md step above and below (8, 12,
    // 16), and puts the lg step (8, 16, 24) and the md step around the
    // leading icon.
    expect(height - compactHeight, 2 * (12 - 8));
    expect(spaciousHeight - height, 2 * (16 - 12));
    expect(inset - compactInset, (16 - 8) + (12 - 8));
    expect(spaciousInset - inset, (24 - 16) + (16 - 12));
  });

  final colors = Oito2ColorTheme.light();

  testWidgets('Oito2BorderContainer draws the outline and surface', (
    tester,
  ) async {
    await pumpOito2(tester, const Oito2BorderContainer(child: Text('x')));
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(Oito2BorderContainer),
            matching: find.byType(Material),
          )
          .first,
    );
    final shape = material.shape! as RoundedRectangleBorder;
    expect(material.color, colors.colorScheme.surface);
    expect(shape.borderRadius, Oito2ShapeTheme.round.mAll);
    expect(shape.side.color, colors.colorScheme.outlineVariant);
  });

  testWidgets('Oito2BorderContainer.tinted fills and outlines in its tint', (
    tester,
  ) async {
    const tint = Color(0xFF2EC27E);
    await pumpOito2(
      tester,
      Oito2BorderContainer.tinted(tint: tint, child: const Text('x')),
    );
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(Oito2BorderContainer),
            matching: find.byType(Material),
          )
          .first,
    );
    final shape = material.shape! as RoundedRectangleBorder;
    expect(material.color, tint.withValues(alpha: 0.1));
    expect(shape.side.color, tint);
  });

  testWidgets('Oito2BorderContainer hosts ink effects of its children', (
    tester,
  ) async {
    // Without a Scaffold, the container is the only Material above the
    // tile, so the tap only splashes if the container hosts the ink.
    await pumpOito2(
      tester,
      Oito2BorderContainer(
        child: ListTile(title: const Text('Row'), onTap: () {}),
      ),
      scaffold: false,
    );
    await tester.tap(find.text('Row'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(
      find.ancestor(of: find.byType(ListTile), matching: find.byType(Material)),
      findsWidgets,
    );
  });

  testWidgets('Oito2Section shows a header and its actions', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOito2(
      tester,
      Oito2Section(
        headline: const Text('Appearance'),
        actions: [TextButton(onPressed: () {}, child: const Text('Reset'))],
        child: const Text('content'),
      ),
    );
    expect(find.text('Reset'), findsOneWidget);
    expect(find.byType(Oito2BorderContainer), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Appearance')),
      matchesSemantics(label: 'Appearance', isHeader: true),
    );
    handle.dispose();
  });

  group('Oito2Tile', () {
    testWidgets('renders its parts and reacts to taps', (tester) async {
      var taps = 0;
      await pumpOito2(
        tester,
        Oito2Tile(
          leading: const Icon(Icons.wifi),
          title: const Text('Wi-Fi'),
          subtitle: const Text('Connected'),
          trailing: const Text('On'),
          onTap: () => taps++,
        ),
      );
      await tester.tap(find.text('Wi-Fi'));
      expect(taps, 1);
      final subtitle = DefaultTextStyle.of(
        tester.element(find.text('Connected')),
      ).style;
      expect(subtitle.color, colors.colorScheme.onSurfaceVariant);
    });

    testWidgets('a tappable tile reads as a button', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpOito2(
        tester,
        Oito2Tile(title: const Text('Wi-Fi'), onTap: () {}),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('Wi-Fi'))),
        isSemantics(isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('disabled tiles are dimmed and ignore taps', (tester) async {
      var taps = 0;
      await pumpOito2(
        tester,
        Oito2Tile(
          title: const Text('Bluetooth'),
          enabled: false,
          onTap: () => taps++,
        ),
      );
      await tester.tap(find.text('Bluetooth'));
      expect(taps, 0);
      final title = DefaultTextStyle.of(tester.element(find.text('Bluetooth')))
          .style;
      expect(title.color!.a, closeTo(0.38, 0.01));
    });
  });

  testWidgets('Oito2TileList separates its tiles with dividers', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      const Oito2TileList(
        children: [
          Oito2Tile(title: Text('One')),
          Oito2Tile(title: Text('Two')),
          Oito2Tile(title: Text('Three')),
        ],
      ),
    );
    expect(find.byType(Divider), findsNWidgets(2));
    expect(find.byType(Oito2BorderContainer), findsOneWidget);
  });

  testWidgets('Oito2Watermark stays behind and out of semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpOito2(
      tester,
      Oito2Watermark(
        watermark: const Text('mark'),
        child: Center(
          child: TextButton(onPressed: () => taps++, child: const Text('go')),
        ),
      ),
    );
    expect(find.text('mark'), findsOneWidget);
    expect(find.bySemanticsLabel('mark'), findsNothing);
    await tester.tap(find.text('go'));
    expect(taps, 1);
    handle.dispose();
  });
}
