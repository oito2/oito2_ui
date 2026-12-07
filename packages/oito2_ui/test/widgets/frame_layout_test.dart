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

const _android = Oito2Platform(
  targetPlatform: TargetPlatform.android,
  isWeb: false,
);

/// A sidebar with an untitled section, a collapsible "Folders" section with
/// a "+" button and a footer, whose selection follows the taps.
class _SidebarHost extends StatefulWidget {
  const _SidebarHost({this.collapsed = false, this.onAdd});

  final bool collapsed;
  final VoidCallback? onAdd;

  @override
  State<_SidebarHost> createState() => _SidebarHostState();
}

class _SidebarHostState extends State<_SidebarHost> {
  Object? selected = 'inbox';

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      height: 600,
      child: Oito2Sidebar(
        collapsed: widget.collapsed,
        selected: selected,
        onSelected: (id) => setState(() => selected = id),
        header: const Text('Brand'),
        collapsedHeader: const Text('B'),
        sections: [
          const Oito2SidebarSection(
            items: [
              Oito2SidebarItem(
                id: 'inbox',
                icon: Icon(LucideIcons.inbox),
                label: 'Inbox',
                count: 3,
              ),
              Oito2SidebarItem(
                id: 'today',
                icon: Icon(LucideIcons.sun),
                label: 'Today',
              ),
            ],
          ),
          Oito2SidebarSection(
            title: 'Folders',
            collapsible: true,
            onAdd: widget.onAdd,
            items: const [
              Oito2SidebarItem(
                id: 'work',
                icon: Icon(LucideIcons.folder),
                label: 'Work',
              ),
            ],
          ),
        ],
        footer: const Oito2SidebarSection(
          items: [
            Oito2SidebarItem(
              id: 'settings',
              icon: Icon(LucideIcons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  group('Oito2ChromeColors frame and island', () {
    test('the frame is darker than the islands in both schemes', () {
      for (final colors in [Oito2ColorTheme.light(), Oito2ColorTheme.dark()]) {
        final chrome = Oito2Theme.fromColors(colors)
            .extension<Oito2ChromeColors>()!;
        expect(
          chrome.frame.computeLuminance(),
          lessThan(chrome.island.computeLuminance()),
          reason: colors.brightness.name,
        );
        expect(
          {chrome.frame, chrome.island},
          {chrome.background, chrome.mainbar},
        );
      }
    });
  });

  group('Oito2Sidebar', () {
    testWidgets('selects entries with an accent pill', (tester) async {
      await pumpOito2(tester, const _SidebarHost());
      expect(find.text('Brand'), findsOneWidget);
      expect(tester.getSize(find.byType(Oito2Sidebar)).width, 220);
      // The count shows at the end with tabular figures.
      final count = tester
          .widget<RichText>(
            find.descendant(
              of: find.text('3'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(count.fontFeatures, Oito2Typography.tabularFigures);

      Material pillOf(String label) => tester.widget<Material>(
        find
            .ancestor(of: find.text(label), matching: find.byType(Material))
            .first,
      );
      final context = tester.element(find.text('Inbox'));
      final theme = Theme.of(context);
      final pill = Color.alphaBlend(
        theme.extension<Oito2SemanticColors>()!.primaryText.withValues(
          alpha: 0.12,
        ),
        theme.extension<Oito2ChromeColors>()!.frame,
      );
      expect(pillOf('Inbox').color, pill);
      expect(pillOf('Today').color, Colors.transparent);
      expect(
        pillOf('Inbox').shape,
        RoundedRectangleBorder(borderRadius: Oito2ShapeTheme.of(context).sAll),
      );

      await tester.tap(find.text('Today'));
      await tester.pump();
      expect(pillOf('Today').color, pill);
      expect(pillOf('Inbox').color, Colors.transparent);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Today')),
        isSemantics(isSelected: true, isButton: true),
      );
      // The accent text reads over the selection pill.
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });

    testWidgets('a collapsible section hides its entries; + adds', (
      tester,
    ) async {
      var added = 0;
      await pumpOito2(tester, _SidebarHost(onAdd: () => added++));
      expect(find.text('Work'), findsOneWidget);
      await tester.tap(find.text('Folders'));
      await tester.pump();
      expect(find.text('Work'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Folders')),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
      );
      await tester.tap(find.byTooltip('Add to Folders'));
      expect(added, 1);
      await tester.tap(find.text('Folders'));
      await tester.pump();
      expect(find.text('Work'), findsOneWidget);
    });

    testWidgets('entries and the + button reach 48 pixels on touch', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        _SidebarHost(onAdd: () {}),
        theme: Oito2Theme.light(platform: _android),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });

    testWidgets('the footer stays below the scrolling sections', (
      tester,
    ) async {
      await pumpOito2(tester, const _SidebarHost());
      expect(tester.getBottomLeft(find.text('Settings')).dy, greaterThan(560));
      expect(
        find.ancestor(
          of: find.text('Settings'),
          matching: find.byType(Scrollable),
        ),
        findsNothing,
      );
    });

    testWidgets('collapsed shows icons with tooltips and count badges', (
      tester,
    ) async {
      await pumpOito2(tester, const _SidebarHost(collapsed: true));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(Oito2Sidebar)).width, 56);
      expect(find.text('Inbox'), findsNothing);
      expect(find.text('Folders'), findsNothing);
      expect(find.text('Brand'), findsNothing);
      expect(find.text('B'), findsOneWidget);
      expect(find.byTooltip('Inbox'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('3')),
        findsOneWidget,
      );
      await tester.tap(find.byIcon(LucideIcons.sun));
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Today')),
        isSemantics(isSelected: true, isButton: true),
      );
    });

    testWidgets('the toggle says what it does', (tester) async {
      var presses = 0;
      await pumpOito2(
        tester,
        Row(
          children: [
            Oito2SidebarToggleButton(collapsed: false, onPressed: () {}),
            Oito2SidebarToggleButton(
              collapsed: true,
              onPressed: () => presses++,
            ),
          ],
        ),
      );
      expect(find.byTooltip('Hide sidebar'), findsOneWidget);
      await tester.tap(find.byTooltip('Show sidebar'));
      expect(presses, 1);
    });
  });

  group('Oito2MenuBar', () {
    final menus = [
      SubmenuButton(
        menuChildren: [
          MenuItemButton(onPressed: () {}, child: const Text('Open')),
        ],
        child: const Text('File'),
      ),
      SubmenuButton(
        menuChildren: [
          MenuItemButton(onPressed: () {}, child: const Text('Copy')),
        ],
        child: const Text('Edit'),
      ),
    ];

    testWidgets('shows the menus as text on a wide window', (tester) async {
      await pumpOito2(tester, Oito2MenuBar(children: menus));
      expect(find.byType(MenuBar), findsOneWidget);
      expect(find.text('File'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('moves the menus into a button on a narrow window', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Oito2MenuBar(children: menus),
        size: const Size(500, 600),
      );
      expect(find.byType(MenuBar), findsNothing);
      expect(find.text('File'), findsNothing);
      await tester.tap(find.byTooltip('Main menu'));
      await tester.pumpAndSettle();
      expect(find.text('File'), findsOneWidget);
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('touch platforms get the button', (tester) async {
      await pumpOito2(
        tester,
        Oito2MenuBar(children: menus),
        theme: Oito2Theme.light(platform: _android),
      );
      expect(find.byType(MenuBar), findsNothing);
      expect(find.byTooltip('Main menu'), findsOneWidget);
    });
  });

  group('Oito2CommandSearchButton', () {
    testWidgets('opens the command palette and shows its shortcut', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Oito2Commands(
          commands: [
            Oito2Command(id: 'new', label: 'New note', onInvoke: () {}),
          ],
          child: const Center(child: Oito2CommandSearchButton()),
        ),
      );
      expect(find.text('Search or run a command'), findsOneWidget);
      expect(find.byType(Oito2ShortcutLabel), findsOneWidget);
      expect(find.text('K'), findsOneWidget);
      expect(
        tester.getSize(find.byType(Oito2CommandSearchButton)).height,
        Oito2Sizes.buttonHeight,
      );
      await tester.tap(find.byType(Oito2CommandSearchButton));
      await tester.pumpAndSettle();
      expect(find.text('New note'), findsOneWidget);
    });

    testWidgets('onPressed replaces the palette', (tester) async {
      var presses = 0;
      await pumpOito2(
        tester,
        Center(child: Oito2CommandSearchButton(onPressed: () => presses++)),
      );
      await tester.tap(find.byType(Oito2CommandSearchButton));
      await tester.pumpAndSettle();
      expect(presses, 1);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('is a search icon button on touch platforms', (tester) async {
      await pumpOito2(
        tester,
        const Center(child: Oito2CommandSearchButton()),
        theme: Oito2Theme.light(platform: _android),
      );
      expect(find.byType(IconButton), findsOneWidget);
      expect(find.byTooltip('Search or run a command'), findsOneWidget);
      expect(find.byType(Oito2ShortcutLabel), findsNothing);
    });

    testWidgets('is a search icon button when the room is too narrow', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        const Center(
          child: SizedBox(width: 120, child: Oito2CommandSearchButton()),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(IconButton), findsOneWidget);
      expect(find.byType(Oito2ShortcutLabel), findsNothing);
    });
  });

  group('Oito2Island and Oito2PageHeader', () {
    testWidgets('the island takes the island color and the s radius', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        const Oito2Island(
          padding: EdgeInsets.all(8),
          child: Oito2PageHeader(
            title: Text('Today'),
            subtitle: Text('2026, October 29'),
            actions: [Text('Filter')],
          ),
        ),
      );
      final context = tester.element(find.text('Today'));
      final island = tester.widget<Material>(
        find
            .ancestor(of: find.text('Today'), matching: find.byType(Material))
            .first,
      );
      expect(
        island.color,
        Theme.of(context).extension<Oito2ChromeColors>()!.island,
      );
      expect(
        (island.shape! as RoundedRectangleBorder).borderRadius,
        Oito2ShapeTheme.of(context).sAll,
      );
      final title = tester
          .widget<RichText>(
            find.descendant(
              of: find.text('Today'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(title.fontSize, Oito2Typography.pageTitleSize);
      expect(
        tester.getSemantics(find.text('Today')),
        isSemantics(isHeader: true),
      );
      expect(
        tester.getTopLeft(find.text('Filter')).dx,
        greaterThan(tester.getTopRight(find.text('2026, October 29')).dx),
      );
    });
  });

  group('Oito2StatusBar', () {
    Widget bar() => const Align(
      alignment: Alignment.bottomCenter,
      child: Oito2StatusBar(
        start: [
          Icon(LucideIcons.circle_check),
          Text('Saved to the documents folder of this computer, a long way'),
        ],
        end: [Text('Ln 12, Col 4'), Text('UTF-8')],
      ),
    );

    testWidgets('is a thin bar with the items at both ends', (tester) async {
      await pumpOito2(tester, bar(), size: const Size(400, 300));
      expect(tester.takeException(), isNull);
      final rect = tester.getRect(find.byType(Oito2StatusBar));
      expect(rect.height, Oito2Sizes.statusBarHeight);
      expect(rect.width, 400);
      expect(tester.getTopRight(find.text('UTF-8')).dx, lessThan(400));
      expect(
        tester.getTopLeft(find.text('UTF-8')).dx,
        greaterThan(tester.getTopRight(find.text('Ln 12, Col 4')).dx),
      );
      // The long start text gives way to the end items.
      expect(
        tester.getTopRight(find.textContaining('Saved')).dx,
        lessThan(tester.getTopLeft(find.text('Ln 12, Col 4')).dx),
      );
      final context = tester.element(find.text('UTF-8'));
      final style = tester
          .widget<RichText>(
            find.descendant(
              of: find.text('UTF-8'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(style.fontSize, Oito2Typography.captionSize);
      expect(style.color, Theme.of(context).colorScheme.onSurfaceVariant);
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(Oito2StatusBar),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = box.decoration as BoxDecoration;
      expect(
        decoration.color,
        Theme.of(context).extension<Oito2ChromeColors>()!.frame,
      );
      expect((decoration.border! as Border).top.width, 1);
    });

    testWidgets('shows nothing on touch platforms', (tester) async {
      await pumpOito2(
        tester,
        bar(),
        theme: Oito2Theme.light(platform: _android),
      );
      expect(find.text('UTF-8'), findsNothing);
      expect(tester.getSize(find.byType(Oito2StatusBar)), Size.zero);
    });
  });
}
