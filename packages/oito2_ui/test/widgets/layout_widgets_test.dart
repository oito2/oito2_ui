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

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui_test_utils/oito2_ui_test_utils.dart';

const _paneKey = ValueKey('pane');
const _pageKey = ValueKey('page');

/// A paned view with a 300 px pane on [side], limited to a 200 px pane and
/// a 400 px page, whose pane and page carry [_paneKey] and [_pageKey].
Widget _paned({
  Oito2PaneSide side = Oito2PaneSide.start,
  bool resizable = true,
  ValueChanged<double>? onChanged,
}) => Oito2PanedView(
  paneSide: side,
  initialPaneSize: 300,
  minPaneSize: 200,
  minPageSize: 400,
  resizable: resizable,
  onPaneSizeChanged: onChanged,
  pane: const SizedBox.expand(key: _paneKey),
  page: const SizedBox.expand(key: _pageKey),
);

/// A [_paned] view on [side] that collapses: it keeps its own collapsed
/// state, starting from [collapsed], and records each request in
/// [requests].
Widget _collapsible({
  Oito2PaneSide side = Oito2PaneSide.start,
  bool collapsed = false,
  List<bool>? requests,
}) {
  var isCollapsed = collapsed;
  return StatefulBuilder(
    builder: (context, setState) => Oito2PanedView(
      paneSide: side,
      initialPaneSize: 300,
      minPaneSize: 200,
      minPageSize: 400,
      collapsed: isCollapsed,
      onCollapsedChanged: (value) {
        requests?.add(value);
        setState(() => isCollapsed = value);
      },
      pane: const SizedBox.expand(key: _paneKey),
      page: const SizedBox.expand(key: _pageKey),
    ),
  );
}

void main() {
  group('Oito2PageController', () {
    test('selects, clears and clamps on length changes', () {
      final controller = Oito2PageController(length: 3);
      var notifications = 0;
      controller.addListener(() => notifications++);
      expect(controller.index, -1);
      expect(controller.hasSelection, isFalse);

      controller.index = 2;
      expect(controller.hasSelection, isTrue);
      controller.index = 2;
      expect(notifications, 1);

      controller.length = 2;
      expect(controller.index, -1);
      expect(notifications, 2);
      expect(() => controller.index = 5, throwsAssertionError);
    });
  });

  group('Oito2PanedView', () {
    testWidgets('starts at the initial size on the start side', (tester) async {
      await pumpOito2(tester, _paned());
      expect(tester.getSize(find.byKey(_paneKey)).width, 300);
      expect(tester.getTopLeft(find.byKey(_paneKey)).dx, 0);
      expect(tester.getTopLeft(find.byKey(_pageKey)).dx, 301);
    });

    testWidgets('dragging resizes within the limits', (tester) async {
      final sizes = <double>[];
      await pumpOito2(tester, _paned(onChanged: sizes.add));
      final handle = find.bySemanticsLabel('Resize pane');
      await tester.drag(handle, const Offset(100, 0));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_paneKey)).width, 400);

      await tester.drag(handle, const Offset(-1000, 0));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_paneKey)).width, 200);

      await tester.drag(handle, const Offset(2000, 0));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_paneKey)).width, 1000 - 400);
      expect(sizes, isNotEmpty);
    });

    testWidgets('arrow keys resize the focused handle', (tester) async {
      await pumpOito2(tester, _paned());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(tester.getSize(find.byKey(_paneKey)).width, 316);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(tester.getSize(find.byKey(_paneKey)).width, 284);
    });

    testWidgets('a pane larger than the limit moves on the first key', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        const Oito2PanedView(
          initialPaneSize: 900,
          minPaneSize: 200,
          minPageSize: 400,
          pane: SizedBox.expand(key: _paneKey),
          page: SizedBox.expand(key: _pageKey),
        ),
      );
      expect(tester.getSize(find.byKey(_paneKey)).width, 600);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(tester.getSize(find.byKey(_paneKey)).width, 584);
    });

    testWidgets('an end pane wider than the space keeps its handle in view', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 150,
            height: 300,
            child: _paned(side: Oito2PaneSide.end),
          ),
        ),
      );
      final view = tester.getRect(find.byType(Oito2PanedView));
      final handle = tester.getCenter(find.bySemanticsLabel('Resize pane'));
      expect(handle.dx, inInclusiveRange(view.left, view.right));
      await tester.drag(
        find.bySemanticsLabel('Resize pane'),
        const Offset(20, 0),
        warnIfMissed: true,
      );
      await tester.pump();
    });

    testWidgets('an unbounded width asserts with a clear message', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(height: 100, child: _paned()),
        ),
      );
      final error = tester.takeException();
      expect(error, isA<AssertionError>());
      expect('$error', contains('unbounded width'));
    });

    testWidgets('assistive technologies can adjust it', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpOito2(tester, _paned());
      final node = tester.getSemantics(find.bySemanticsLabel('Resize pane'));
      expect(node, isSemantics(isSlider: true));
      expect(node.value, '300');
      expect(node.increasedValue, '316');
      tester.semantics.increase(find.semantics.byLabel('Resize pane'));
      await tester.pump();
      expect(tester.getSize(find.byKey(_paneKey)).width, 316);
      handle.dispose();
    });

    testWidgets('the end side places the pane after the page', (tester) async {
      await pumpOito2(tester, _paned(side: Oito2PaneSide.end));
      expect(tester.getTopLeft(find.byKey(_paneKey)).dx, 1000 - 300);
      await tester.drag(
        find.bySemanticsLabel('Resize pane'),
        const Offset(-50, 0),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_paneKey)).width, 350);
    });

    testWidgets('start follows right-to-left text', (tester) async {
      await pumpOito2(tester, _paned(), textDirection: TextDirection.rtl);
      expect(tester.getTopRight(find.byKey(_paneKey)).dx, 1000);
      await tester.drag(
        find.bySemanticsLabel('Resize pane'),
        const Offset(-50, 0),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_paneKey)).width, 350);
    });

    testWidgets('top and bottom stack vertically', (tester) async {
      await pumpOito2(tester, _paned(side: Oito2PaneSide.top));
      expect(tester.getSize(find.byKey(_paneKey)).height, 300);
      await tester.drag(
        find.bySemanticsLabel('Resize pane'),
        const Offset(0, 40),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_paneKey)).height, 340);
    });

    testWidgets('panes larger than the space are clipped, not overflowed', (
      tester,
    ) async {
      await pumpOito2(tester, SizedBox(width: 150, child: _paned()));
      expect(tester.takeException(), isNull);
      await pumpOito2(
        tester,
        const SizedBox(
          width: 300,
          child: Oito2Splitter(
            panes: [
              Oito2SplitterPane(minSize: 250, child: SizedBox.expand()),
              Oito2SplitterPane(minSize: 250, child: SizedBox.expand()),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a fixed pane has no handle', (tester) async {
      await pumpOito2(tester, _paned(resizable: false));
      expect(find.bySemanticsLabel('Resize pane'), findsNothing);
    });

    testWidgets('a collapsed pane hides and keeps its state', (tester) async {
      Widget view(bool collapsed) => Oito2PanedView(
        initialPaneSize: 300,
        minPaneSize: 200,
        minPageSize: 400,
        collapsed: collapsed,
        pane: const SizedBox.expand(key: _paneKey),
        page: const SizedBox.expand(key: _pageKey),
      );
      await pumpOito2(tester, view(false));
      final pane = tester.element(find.byKey(_paneKey));
      await pumpOito2(tester, view(true));
      await tester.pump(const Duration(milliseconds: 100));
      final left = tester.getTopLeft(find.byKey(_pageKey)).dx;
      expect(left, inExclusiveRange(0, 301));
      await tester.pumpAndSettle();
      expect(find.byKey(_paneKey), findsNothing);
      expect(
        find.byKey(_paneKey, skipOffstage: false).evaluate().single,
        same(pane),
      );
      expect(tester.getTopLeft(find.byKey(_pageKey)).dx, 0);
      expect(tester.getSize(find.byKey(_pageKey)).width, 1000);
      // Without onCollapsedChanged the divider can't expand the pane.
      expect(find.bySemanticsLabel('Resize pane'), findsNothing);

      await pumpOito2(tester, view(false));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_paneKey)).width, 300);
    });

    testWidgets('dragging past half the minimum collapses and drags back out', (
      tester,
    ) async {
      final requests = <bool>[];
      await pumpOito2(tester, _collapsible(requests: requests));
      final handle = find.bySemanticsLabel('Resize pane');
      // Down to 120 px: past the minimum, not past half of it.
      await tester.drag(handle, const Offset(-180, 0));
      await tester.pumpAndSettle();
      expect(requests, isEmpty);
      expect(tester.getSize(find.byKey(_paneKey)).width, 200);

      await tester.drag(handle, const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(requests, [true]);
      expect(find.byKey(_paneKey), findsNothing);
      expect(tester.getTopLeft(find.byKey(_pageKey)).dx, 0);

      // From the edge, dragging out past half the minimum expands it.
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(requests, [true]);
      await gesture.moveBy(const Offset(200, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(requests, [true, false]);
      expect(
        tester.getSize(find.byKey(_paneKey)).width,
        inInclusiveRange(200, 300),
      );
    });

    testWidgets('an end pane collapses toward its edge', (tester) async {
      final requests = <bool>[];
      await pumpOito2(
        tester,
        _collapsible(side: Oito2PaneSide.end, requests: requests),
      );
      await tester.drag(
        find.bySemanticsLabel('Resize pane'),
        const Offset(250, 0),
      );
      await tester.pumpAndSettle();
      expect(requests, [true]);
      expect(tester.getSize(find.byKey(_pageKey)).width, 1000);
    });

    testWidgets('the keyboard collapses at the minimum and expands', (
      tester,
    ) async {
      final requests = <bool>[];
      await pumpOito2(tester, _collapsible(requests: requests));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (var i = 0; i < 7; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      }
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(_paneKey)).width, 200);
      expect(requests, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(requests, [true]);
      expect(find.byKey(_paneKey), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(requests, [true, false]);
      expect(tester.getSize(find.byKey(_paneKey)).width, 200);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(requests, [true, false, true, false]);
    });

    testWidgets('a double click on the divider toggles the pane', (
      tester,
    ) async {
      final requests = <bool>[];
      await pumpOito2(tester, _collapsible(requests: requests));
      final handle = find.bySemanticsLabel('Resize pane');
      await tester.tap(handle);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(handle);
      await tester.pumpAndSettle();
      expect(requests, [true]);
    });

    testWidgets('assistive technologies collapse and expand it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final requests = <bool>[];
      await pumpOito2(
        tester,
        _collapsible(collapsed: true, requests: requests),
      );
      final handle = find.semantics.byLabel('Resize pane');
      var node = tester.getSemantics(find.bySemanticsLabel('Resize pane'));
      expect(node.value, '0');
      expect(node.increasedValue, '300');
      tester.semantics.increase(handle);
      await tester.pumpAndSettle();
      expect(requests, [false]);
      expect(tester.getSize(find.byKey(_paneKey)).width, 300);
      for (var i = 0; i < 7; i++) {
        tester.semantics.decrease(handle);
        await tester.pump();
      }
      node = tester.getSemantics(find.bySemanticsLabel('Resize pane'));
      expect(node.value, '200');
      expect(node.decreasedValue, '0');
      tester.semantics.decrease(handle);
      await tester.pumpAndSettle();
      expect(requests, [false, true]);
      semantics.dispose();
    });

    testWidgets('a collapsed pane leaves the page alone in reduced motion', (
      tester,
    ) async {
      Widget view(bool collapsed) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Oito2PanedView(
          initialPaneSize: 300,
          minPaneSize: 200,
          minPageSize: 400,
          collapsed: collapsed,
          pane: const SizedBox.expand(key: _paneKey),
          page: const SizedBox.expand(key: _pageKey),
        ),
      );
      await pumpOito2(tester, view(false));
      await pumpOito2(tester, view(true));
      await tester.pump();
      expect(tester.getTopLeft(find.byKey(_pageKey)).dx, 0);
    });
  });

  group('Oito2MasterDetailPage', () {
    testWidgets('opens on an item far down a long list', (tester) async {
      final controller = Oito2PageController(length: 120, initialIndex: 110);
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        Oito2MasterDetailPage(
          controller: controller,
          tileBuilder: (context, index, selected, width) =>
              Oito2MasterTile(title: Text('Item $index')),
          pageBuilder: (context, index) => Text('Detail $index'),
        ),
        size: const Size(1280, 900),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      expect(find.text('Item 110'), findsOneWidget);
    });

    testWidgets('an empty list keeps the bar and the footer', (tester) async {
      await pumpOito2(
        tester,
        Oito2MasterDetailPage(
          length: 0,
          masterBar: const PreferredSize(
            preferredSize: Size.fromHeight(40),
            child: TextField(),
          ),
          masterFooter: const Text('Footer'),
          emptyBuilder: (_) => const Text('Nothing here'),
          tileBuilder: (context, index, selected, width) =>
              Oito2MasterTile(title: Text('Item $index')),
          pageBuilder: (context, index) => Text('Detail $index'),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Footer'), findsOneWidget);
    });

    Widget page({Oito2PageController? controller, int? length}) =>
        Oito2MasterDetailPage(
          length: controller == null ? (length ?? 3) : null,
          controller: controller,
          tileBuilder: (context, index, selected, width) =>
              Oito2MasterTile(title: Text('Item $index')),
          pageBuilder: (context, index) => Oito2DetailPage(
            title: Text('Detail $index'),
            body: Text('Body $index'),
          ),
          emptyBuilder: (_) => const Text('empty'),
        );

    testWidgets('wide layouts show the list and the first page', (
      tester,
    ) async {
      await pumpOito2(tester, page(), scaffold: false);
      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Body 0'), findsOneWidget);
      expect(find.byType(Oito2BackButton), findsNothing);

      await tester.tap(find.text('Item 2'));
      await tester.pumpAndSettle();
      expect(find.text('Body 2'), findsOneWidget);
      final tile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Item 2'),
      );
      expect(tile.selected, isTrue);
    });

    testWidgets('a wide layout on a pushed route shows no back button', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => page())),
            child: const Text('Open'),
          ),
        ),
        scaffold: false,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Body 0'), findsOneWidget);
      expect(find.byType(Oito2BackButton), findsNothing);
    });

    testWidgets('narrow layouts push the detail and pop back', (tester) async {
      final controller = Oito2PageController(length: 3);
      await pumpOito2(
        tester,
        page(controller: controller),
        size: const Size(400, 700),
        scaffold: false,
      );
      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Body 0'), findsNothing);

      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      expect(find.text('Body 1'), findsOneWidget);
      expect(find.byType(Oito2BackButton), findsOneWidget);
      expect(controller.index, 1);

      await tester.tap(find.byType(Oito2BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Body 1'), findsNothing);
      expect(find.text('Item 1'), findsOneWidget);
      expect(controller.index, -1);
    });

    testWidgets('a narrow layout inside the wide page of another keeps its '
        'back button', (tester) async {
      await pumpOito2(
        tester,
        Oito2MasterDetailPage(
          length: 1,
          tileBuilder: (context, index, selected, width) =>
              const Oito2MasterTile(title: Text('Outer')),
          // The outer layout is wide in an 800-pixel view, and its page,
          // beside the 280-pixel pane, is below the 620-pixel breakpoint.
          pageBuilder: (context, index) => Oito2DetailPage(body: page()),
        ),
        size: const Size(800, 700),
        scaffold: false,
      );
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      expect(find.text('Body 1'), findsOneWidget);
      expect(find.byType(Oito2BackButton), findsOneWidget);
      await tester.tap(find.byType(Oito2BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Item 1'), findsOneWidget);
    });

    testWidgets('the wide layout selects the page it shows', (tester) async {
      final controller = Oito2PageController(length: 3);
      await pumpOito2(tester, page(controller: controller), scaffold: false);
      await tester.pump();
      expect(controller.index, 0);
    });

    testWidgets('the system back button returns to the master', (tester) async {
      final controller = Oito2PageController(length: 3);
      await pumpOito2(
        tester,
        page(controller: controller),
        size: const Size(400, 700),
        scaffold: false,
      );
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      expect(find.text('Body 1'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Body 1'), findsNothing);
      expect(find.text('Item 1'), findsOneWidget);
      expect(controller.index, -1);
    });

    testWidgets('the selection survives a layout change', (tester) async {
      final controller = Oito2PageController(length: 3, initialIndex: 2);
      await pumpOito2(tester, page(controller: controller), scaffold: false);
      expect(find.text('Body 2'), findsOneWidget);
      await pumpOito2(
        tester,
        page(controller: controller),
        size: const Size(400, 700),
        scaffold: false,
      );
      await tester.pumpAndSettle();
      expect(find.text('Body 2'), findsOneWidget);
    });

    testWidgets('shows the empty builder without items', (tester) async {
      await pumpOito2(tester, page(length: 0), scaffold: false);
      expect(find.text('empty'), findsOneWidget);
    });
  });

  group('Oito2MasterListView', () {
    Widget page({int? initial, double? breakpoint}) => Oito2MasterDetailPage(
      length: 60,
      initialIndex: initial,
      breakpoint: breakpoint,
      tileBuilder: (context, index, selected, width) =>
          Oito2MasterTile(title: Text('Item $index')),
      pageBuilder: (context, index) => Text('Detail $index'),
    );

    testWidgets('shows a selected tile that starts far below', (tester) async {
      await pumpOito2(tester, page(initial: 45), size: const Size(900, 500));
      await tester.pumpAndSettle();
      final tile = tester.getRect(find.text('Item 45'));
      expect(tile.top, greaterThanOrEqualTo(0));
      expect(tile.bottom, lessThanOrEqualTo(500));
      expect(find.text('Detail 45'), findsOneWidget);
    });

    testWidgets('does not scroll when the selected tile is visible', (
      tester,
    ) async {
      await pumpOito2(tester, page(initial: 1), size: const Size(900, 500));
      await tester.pumpAndSettle();
      final before = tester.getTopLeft(find.text('Item 1'));
      await tester.tap(find.text('Item 3'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Item 1')), before);
    });

    testWidgets('a tile selected by keyboard keeps the focus', (tester) async {
      await pumpOito2(tester, page(initial: 0), size: const Size(900, 500));
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNot(isA<FocusScopeNode>()));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('the theme sets the breakpoint', (tester) async {
      final base = Oito2Theme.light(platform: testPlatform);
      tester.view.physicalSize = const Size(900, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: base.copyWith(
            extensions: [
              ...base.extensions.values,
              const Oito2MasterDetailThemeData(breakpoint: 1000),
            ],
          ),
          home: Scaffold(body: page()),
        ),
      );
      expect(find.byType(Oito2PanedView), findsNothing);
      await tester.pumpWidget(
        MaterialApp(
          theme: base,
          home: Scaffold(body: page(breakpoint: 1000)),
        ),
      );
      expect(find.byType(Oito2PanedView), findsNothing);
    });
  });

  group('Oito2NavigationPage', () {
    const items = [
      Oito2NavigationItem(icon: Icon(Icons.home_outlined), label: 'Home'),
      Oito2NavigationItem(icon: Icon(Icons.search), label: 'Search'),
      Oito2NavigationItem(
        icon: Icon(Icons.settings_outlined),
        label: 'Settings',
      ),
    ];
    Widget nav({double? extended, ValueChanged<int>? onSelected}) =>
        Oito2NavigationPage(
          items: items,
          extendedBreakpoint: extended,
          onSelected: onSelected,
          pageBuilder: (context, index) => Text('Page ${items[index].label}'),
        );

    testWidgets('wide layouts use a rail', (tester) async {
      final selected = <int>[];
      await pumpOito2(tester, nav(onSelected: selected.add));
      expect(find.byType(Oito2NavigationRail), findsOneWidget);
      expect(find.text('Page Home'), findsOneWidget);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Page Settings'), findsOneWidget);
      expect(selected, [2]);
    });

    testWidgets('a rail with more items than fit scrolls', (tester) async {
      final many = [
        for (var i = 0; i < 30; i++)
          Oito2NavigationItem(icon: const Icon(Icons.circle), label: 'Item $i'),
      ];
      await pumpOito2(
        tester,
        Oito2NavigationPage(
          items: many,
          pageBuilder: (context, index) => Text('Page $index'),
        ),
        size: const Size(800, 400),
      );
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text('Item 29'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(Oito2NavigationPage),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text('Item 29'));
      await tester.pumpAndSettle();
      expect(find.text('Page 29'), findsOneWidget);
    });

    testWidgets('the rail shows a selected destination far below', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Oito2NavigationPage(
          items: [
            for (var i = 0; i < 40; i++)
              Oito2NavigationItem(
                icon: const Icon(Icons.circle),
                label: 'Item $i',
              ),
          ],
          initialIndex: 35,
          pageBuilder: (context, index) => Text('Page $index'),
        ),
        size: const Size(800, 400),
      );
      await tester.pumpAndSettle();
      final item = tester.getRect(find.text('Item 35'));
      expect(item.top, greaterThanOrEqualTo(0));
      expect(item.bottom, lessThanOrEqualTo(400));
    });

    testWidgets('a single destination uses a rail also on narrow touch', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: Oito2Theme.light(
            platform: const Oito2Platform(
              targetPlatform: TargetPlatform.android,
              isWeb: false,
            ),
          ),
          home: Scaffold(
            body: Oito2NavigationPage(
              items: [items.first],
              pageBuilder: (context, index) => const Text('Only page'),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(Oito2NavigationRail), findsOneWidget);
      expect(find.text('Only page'), findsOneWidget);
    });

    test('asserts that there is at least one item', () {
      expect(
        () => Oito2NavigationPage(
          items: [
            for (final item in items)
              if (item.label == '') item,
          ],
          pageBuilder: (context, index) => const SizedBox(),
        ),
        throwsA(
          isA<AssertionError>().having(
            (e) => e.message,
            'message',
            contains('at least one item'),
          ),
        ),
      );
    });

    testWidgets('asserts that the controller length matches the items', (
      tester,
    ) async {
      final controller = Oito2PageController(length: 2);
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        Oito2NavigationPage(
          items: items,
          controller: controller,
          pageBuilder: (context, index) => const SizedBox(),
        ),
      );
      final error = tester.takeException();
      expect(error, isA<AssertionError>());
      expect(
        (error as AssertionError).message,
        contains('has length 2, but there are 3 items'),
      );
    });

    testWidgets('narrow touch layouts use a bottom bar', (tester) async {
      tester.view.physicalSize = const Size(400, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: Oito2Theme.light(
            platform: const Oito2Platform(
              targetPlatform: TargetPlatform.android,
              isWeb: false,
            ),
          ),
          home: Scaffold(body: nav()),
        ),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(Oito2NavigationRail), findsNothing);
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Page Search'), findsOneWidget);
    });

    testWidgets('with the bottom bar, leading and trailing join the page '
        'title bar', (tester) async {
      const android = Oito2Platform(
        targetPlatform: TargetPlatform.android,
        isWeb: false,
      );
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> pumpAt(double width) async {
        tester.view.physicalSize = Size(width, 700);
        await tester.pumpWidget(
          Oito2SystemScope(
            settings: Oito2SystemSettings.fallback(android),
            child: MaterialApp(
              theme: Oito2Theme.light(platform: android),
              home: Scaffold(
                body: Oito2NavigationPage(
                  items: items,
                  leading: const Icon(Icons.circle, semanticLabel: 'Logo'),
                  trailing: Oito2IconButton(
                    tooltip: 'Account',
                    icon: const Icon(Icons.person),
                    onPressed: () {},
                  ),
                  pageBuilder: (context, index) => const Scaffold(
                    appBar: Oito2WindowTitleBar(title: Text('Title')),
                    body: SizedBox(),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      await pumpAt(400);
      final appBar = find.byType(AppBar);
      expect(
        find.descendant(of: appBar, matching: find.byTooltip('Account')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: appBar, matching: find.bySemanticsLabel('Logo')),
        findsOneWidget,
      );
      await pumpAt(900);
      expect(
        find.descendant(of: appBar, matching: find.byTooltip('Account')),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(Oito2NavigationRail),
          matching: find.byTooltip('Account'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the page keeps its state between bar and rail', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> pumpAt(double width) async {
        tester.view.physicalSize = Size(width, 700);
        await tester.pumpWidget(
          MaterialApp(
            theme: Oito2Theme.light(
              platform: const Oito2Platform(
                targetPlatform: TargetPlatform.android,
                isWeb: false,
              ),
            ),
            home: Scaffold(
              body: Oito2NavigationPage(
                items: items,
                pageBuilder: (context, index) => const TextField(),
              ),
            ),
          ),
        );
      }

      await pumpAt(400);
      expect(find.byType(NavigationBar), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'draft');
      await pumpAt(900);
      expect(find.byType(Oito2NavigationRail), findsOneWidget);
      expect(find.text('draft'), findsOneWidget);
    });

    testWidgets('narrow pointer layouts use a compact rail with tooltips', (
      tester,
    ) async {
      await pumpOito2(tester, nav(), size: const Size(400, 700));
      final rail = tester.widget<Oito2NavigationRail>(
        find.byType(Oito2NavigationRail),
      );
      expect(rail.style, Oito2NavigationRailStyle.compact);
      expect(find.byTooltip('Search'), findsOneWidget);
      expect(find.text('Search'), findsNothing);
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Page Search'), findsOneWidget);
    });

    testWidgets('the rail extends past the extended breakpoint', (
      tester,
    ) async {
      Oito2NavigationRailStyle style() => tester
          .widget<Oito2NavigationRail>(find.byType(Oito2NavigationRail))
          .style;
      await pumpOito2(tester, nav(extended: 900));
      expect(style(), Oito2NavigationRailStyle.labelledExtended);
      await pumpOito2(tester, nav(extended: 1200));
      await tester.pumpAndSettle();
      expect(style(), Oito2NavigationRailStyle.labelled);
    });

    testWidgets('rail items read as selectable buttons', (tester) async {
      await pumpOito2(tester, nav());
      expect(
        tester.getSemantics(find.byType(Oito2NavigationRailItem).first),
        isSemantics(
          label: 'Home',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
        ),
      );
    });

    testWidgets('the theme sets the breakpoints', (tester) async {
      final base = Oito2Theme.light(platform: testPlatform);
      tester.view.physicalSize = const Size(1000, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: base.copyWith(
            extensions: [
              ...base.extensions.values,
              const Oito2NavigationPageThemeData(extendedBreakpoint: 800),
            ],
          ),
          home: Scaffold(body: nav()),
        ),
      );
      expect(
        tester
            .widget<Oito2NavigationRail>(find.byType(Oito2NavigationRail))
            .style,
        Oito2NavigationRailStyle.labelledExtended,
      );
    });
  });

  group('Oito2NavigationRail', () {
    testWidgets('the labelled selection surrounds the icon and the label', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Row(
          children: [
            Oito2NavigationRail(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              items: const [
                Oito2NavigationItem(
                  icon: Icon(LucideIcons.house),
                  label: 'Home',
                ),
                Oito2NavigationItem(
                  icon: Icon(LucideIcons.star),
                  label: 'Starred',
                ),
              ],
            ),
          ],
        ),
      );
      final scheme = Theme.of(tester.element(find.text('Home'))).colorScheme;
      final pill = find.byWidgetPredicate(
        (w) => w is Material && w.color == scheme.secondaryContainer,
      );
      expect(pill, findsOneWidget);
      expect(
        find.descendant(of: pill, matching: find.text('Home')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: pill, matching: find.byIcon(LucideIcons.house)),
        findsOneWidget,
      );
    });

    testWidgets('a destination selected by keyboard keeps the focus', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            var selected = 0;
            return StatefulBuilder(
              builder: (context, setInner) => Row(
                children: [
                  Oito2NavigationRail(
                    selectedIndex: selected,
                    onDestinationSelected: (i) => setInner(() => selected = i),
                    items: const [
                      Oito2NavigationItem(
                        icon: Icon(LucideIcons.house),
                        label: 'Home',
                      ),
                      Oito2NavigationItem(
                        icon: Icon(LucideIcons.star),
                        label: 'Starred',
                      ),
                      Oito2NavigationItem(
                        icon: Icon(LucideIcons.trash),
                        label: 'Trash',
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNot(isA<FocusScopeNode>()));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });
  });
}
