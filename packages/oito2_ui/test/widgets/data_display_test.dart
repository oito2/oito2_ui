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

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui/src/widgets/resize_handle.dart';
import 'package:oito2_ui_test_utils/oito2_ui_test_utils.dart';

/// Hosts a value and rebuilds [builder] when it changes, so controlled
/// widgets behave as in an app.
class _Host<T> extends StatefulWidget {
  const _Host({required this.initial, required this.builder});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Host<T>> createState() => _HostState<T>();
}

class _HostState<T> extends State<_Host<T>> {
  late T value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (v) => setState(() => value = v));
}

/// The value currently held by the [_Host] of type [T].
T _hostValue<T>(WidgetTester tester) =>
    tester.state<_HostState<T>>(find.byType(_Host<T>)).value;

/// Presses and releases [key], holding Shift when [shift] is true and
/// Control when [control] is true, then pumps a frame.
Future<void> _key(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool shift = false,
  bool control = false,
}) async {
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

final _files = Oito2TreeCollection<void>([
  const Oito2TreeNode(
    value: 'src',
    children: [
      Oito2TreeNode(value: 'src/main.dart', label: 'main.dart'),
      Oito2TreeNode(
        value: 'src/widgets',
        label: 'widgets',
        children: [
          Oito2TreeNode(value: 'src/widgets/a.dart', label: 'a.dart'),
          Oito2TreeNode(value: 'src/widgets/b.dart', label: 'b.dart'),
        ],
      ),
    ],
  ),
  const Oito2TreeNode(value: 'README.md'),
  const Oito2TreeNode(value: 'LICENSE', disabled: true),
]);

void main() {
  group('Oito2Pagination', () {
    test('page items keep their count and use ellipses', () {
      expect(oito2PaginationItems(1, 5), [1, 2, 3, 4, 5]);
      expect(oito2PaginationItems(1, 10), [1, 2, 3, 4, 5, null, 10]);
      expect(oito2PaginationItems(5, 10), [1, null, 4, 5, 6, null, 10]);
      expect(oito2PaginationItems(10, 10), [1, null, 6, 7, 8, 9, 10]);
      expect(oito2PaginationItems(4, 10), [1, 2, 3, 4, 5, null, 10]);
      expect(oito2PaginationItems(1, 1), [1]);
      expect(oito2PaginationItems(1, 0), isEmpty);
    });

    Future<void> pumpPager(WidgetTester tester, {double width = 600}) =>
        pumpOito2(
          tester,
          Center(
            child: SizedBox(
              width: width,
              child: _Host<int>(
                initial: 5,
                builder: (page, set) =>
                    Oito2Pagination(page: page, pageCount: 10, onChanged: set),
              ),
            ),
          ),
        );

    testWidgets('page buttons and arrows change the page', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPager(tester);
      await tester.tap(find.text('10'));
      await tester.pump();
      expect(_hostValue<int>(tester), 10);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Page 10')),
        isSemantics(isSelected: true),
      );
      await tester.tap(find.byTooltip('Previous page'));
      await tester.pump();
      expect(_hostValue<int>(tester), 9);
      handle.dispose();
    });

    test('item counts below zero are rejected', () {
      expect(
        () => oito2PaginationItems(5, 10, siblingCount: -1),
        throwsAssertionError,
      );
    });

    testWidgets('the compact form keeps the page size selector', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: Oito2Pagination(
              page: 1,
              pageCount: 4,
              onChanged: (_) {},
              pageSize: 20,
              pageSizes: const [10, 20],
              onPageSizeChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('Page 1 of 4'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
    });

    testWidgets('page buttons are as tall as a button', (tester) async {
      await pumpPager(tester);
      final button = find.ancestor(
        of: find.text('10'),
        matching: find.byType(TextButton),
      );
      expect(tester.getSize(button).height, Oito2Sizes.buttonHeight);
    });

    testWidgets('narrow widths show the compact form', (tester) async {
      await pumpPager(tester, width: 300);
      expect(find.text('Page 5 of 10'), findsOneWidget);
      await tester.tap(find.byTooltip('Next page'));
      await tester.pump();
      expect(find.text('Page 6 of 10'), findsOneWidget);
    });

    testWidgets('page numbers use tabular figures', (tester) async {
      await pumpOito2(
        tester,
        Oito2Pagination(page: 5, pageCount: 10, onChanged: (_) {}),
      );
      final style = tester
          .widget<RichText>(
            find.descendant(
              of: find.text('10'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(style.fontFeatures, Oito2Typography.tabularFigures);
    });

    testWidgets('arrows point the reading direction in RTL', (tester) async {
      await pumpOito2(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: Oito2Pagination(page: 5, pageCount: 10, onChanged: (_) {}),
        ),
      );
      Finder icon(String tooltip, IconData data) => find.descendant(
        of: find.byTooltip(tooltip),
        matching: find.byIcon(data),
      );
      expect(icon('Previous page', LucideIcons.chevron_right), findsOneWidget);
      expect(icon('Next page', LucideIcons.chevron_left), findsOneWidget);
    });
  });

  group('Oito2Steps', () {
    const steps = [
      Oito2Step(title: 'Account', content: Text('Account form')),
      Oito2Step(title: 'Profile', content: Text('Profile form')),
      Oito2Step(title: 'Done'),
    ];

    Future<void> pumpSteps(
      WidgetTester tester, {
      bool linear = true,
      Axis axis = Axis.horizontal,
    }) => pumpOito2(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: _Host<int>(
          initial: 1,
          builder: (current, set) => Oito2Steps(
            steps: steps,
            current: current,
            linear: linear,
            axis: axis,
            onStepTapped: set,
          ),
        ),
      ),
    );

    testWidgets('linear steps reach only done and current ones', (
      tester,
    ) async {
      await pumpSteps(tester);
      expect(find.text('Profile form'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(_hostValue<int>(tester), 1);
      await tester.tap(find.text('Account'));
      await tester.pump();
      expect(_hostValue<int>(tester), 0);
      expect(find.text('Account form'), findsOneWidget);
    });

    testWidgets('free steps reach any step, also vertically', (tester) async {
      await pumpSteps(tester, linear: false, axis: Axis.vertical);
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(_hostValue<int>(tester), 2);
    });

    testWidgets('steps describe their position and state', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSteps(tester);
      expect(
        find.bySemanticsLabel('Account, Step 1 of 3, Completed'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Profile, Step 2 of 3, Current'),
        findsOneWidget,
      );
      handle.dispose();
    });
    testWidgets('vertical steps hold content built by a LayoutBuilder', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Oito2Steps(
          axis: Axis.vertical,
          current: 0,
          steps: [
            const Oito2Step(
              title: 'Upload',
              content: Oito2LinearProgressIndicator(value: 0.5),
            ),
            const Oito2Step(title: 'Done'),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(Oito2LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('a step description reaches assistive technologies', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpOito2(
        tester,
        const Oito2Steps(
          current: 0,
          steps: [
            Oito2Step(title: 'Account', description: 'Name and e-mail'),
            Oito2Step(title: 'Done'),
          ],
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Account'))).hint,
        'Name and e-mail',
      );
      handle.dispose();
    });

    testWidgets('long horizontal titles do not overflow', (tester) async {
      await pumpOito2(
        tester,
        SizedBox(
          width: 320,
          child: Oito2Steps(
            current: 0,
            steps: [
              for (var i = 0; i < 4; i++)
                Oito2Step(title: 'A rather long step title number $i'),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Oito2Splitter', () {
    testWidgets('collapses after the number of panes changes', (tester) async {
      Widget build(int count) => SizedBox(
        width: 600,
        height: 200,
        child: Oito2Splitter(
          panes: [
            for (var i = 0; i < count; i++)
              Oito2SplitterPane(
                collapsible: i == count - 1,
                minSize: 60,
                child: Text('P$i'),
              ),
          ],
        ),
      );
      Future<void> doubleTap(int divider) async {
        final handle = find.bySemanticsLabel('Resize pane').at(divider);
        await tester.tap(handle);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(handle);
        await tester.pumpAndSettle();
      }

      final semantics = tester.ensureSemantics();
      await pumpOito2(tester, build(2));
      await doubleTap(0);
      expect(find.text('P1'), findsNothing);
      await pumpOito2(tester, build(3));
      await doubleTap(1);
      expect(tester.takeException(), isNull);
      expect(find.text('P2'), findsNothing);
      await doubleTap(1);
      expect(tester.takeException(), isNull);
      semantics.dispose();
      expect(find.text('P2'), findsOneWidget);
    });

    final sizes = <List<double>>[];

    Future<void> pumpSplitter(WidgetTester tester) {
      sizes.clear();
      return pumpOito2(
        tester,
        SizedBox(
          width: 602,
          height: 300,
          child: Oito2Splitter(
            onSizesChanged: sizes.add,
            panes: const [
              Oito2SplitterPane(
                initialFraction: 0.25,
                minSize: 100,
                collapsible: true,
                child: Text('A'),
              ),
              Oito2SplitterPane(
                child: Oito2Splitter(
                  axis: Axis.vertical,
                  resizeLabel: 'Resize rows',
                  panes: [
                    Oito2SplitterPane(child: Text('B1')),
                    Oito2SplitterPane(child: Text('B2')),
                  ],
                ),
              ),
              Oito2SplitterPane(minSize: 100, child: Text('C')),
            ],
          ),
        ),
      );
    }

    double width(WidgetTester tester, String text) => tester
        .getSize(
          find
              .ancestor(of: find.text(text), matching: find.byType(SizedBox))
              .first,
        )
        .width;

    testWidgets('lays out the initial fractions and drags a divider', (
      tester,
    ) async {
      await pumpSplitter(tester);
      expect(width(tester, 'A'), 150);
      expect(width(tester, 'C'), closeTo(225, 0.01));
      final divider = find.bySemanticsLabel('Resize pane').first;
      await tester.drag(divider, const Offset(30, 0));
      await tester.pump();
      expect(width(tester, 'A'), 180);
      await tester.drag(divider, const Offset(-200, 0));
      await tester.pump();
      expect(width(tester, 'A'), 100);
      expect(sizes, isNotEmpty);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a pane collapsed to nothing keeps its state', (tester) async {
      await pumpOito2(
        tester,
        const SizedBox(
          width: 602,
          height: 300,
          child: Oito2Splitter(
            panes: [
              Oito2SplitterPane(
                collapsible: true,
                child: Material(child: TextField()),
              ),
              Oito2SplitterPane(child: Text('C')),
            ],
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'typed');
      await _key(tester, LogicalKeyboardKey.tab);
      final divider = find.bySemanticsLabel('Resize pane');
      await tester.tap(divider);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(divider);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      await tester.tap(divider);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(divider);
      await tester.pumpAndSettle();
      expect(find.text('typed'), findsOneWidget);
    });

    testWidgets('an unbounded width asserts with a clear message', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        const SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            height: 100,
            child: Oito2Splitter(
              panes: [
                Oito2SplitterPane(child: Text('A')),
                Oito2SplitterPane(child: Text('B')),
              ],
            ),
          ),
        ),
      );
      final error = tester.takeException();
      expect(error, isA<AssertionError>());
      expect('$error', contains('unbounded width'));
    });

    testWidgets('keys resize and Enter collapses and restores', (tester) async {
      await pumpSplitter(tester);
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(width(tester, 'A'), 166);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.text('A'), findsNothing);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(width(tester, 'A'), 166);
    });
  });

  group('Oito2TableOfContents', () {
    testWidgets('follows the scroll and scrolls to a section', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final keys = [for (var i = 0; i < 3; i++) GlobalKey()];
      await pumpOito2(
        tester,
        Row(
          children: [
            SizedBox(
              width: 200,
              child: Oito2TableOfContents(
                controller: controller,
                entries: [
                  for (var i = 0; i < 3; i++)
                    Oito2TocEntry(title: 'Section $i', target: keys[i]),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                children: [
                  for (var i = 0; i < 3; i++)
                    SizedBox(key: keys[i], height: 600, child: Text('Body $i')),
                  const SizedBox(height: 900),
                ],
              ),
            ),
          ],
        ),
      );
      await tester.pump();
      bool selected(int i) =>
          tester
              .widget<Semantics>(
                find
                    .ancestor(
                      of: find.text('Section $i'),
                      matching: find.byWidgetPredicate(
                        (w) => w is Semantics && w.properties.selected != null,
                      ),
                    )
                    .first,
              )
              .properties
              .selected ??
          false;
      expect(selected(0), isTrue);
      controller.jumpTo(650);
      await tester.pump();
      expect(selected(1), isTrue);
      await tester.tap(find.text('Section 2'));
      await tester.pumpAndSettle();
      expect(controller.offset, 1200);
      expect(selected(2), isTrue);
    });

    testWidgets('keeps the section while no heading is built', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final keys = [for (var i = 0; i < 3; i++) GlobalKey()];
      await pumpOito2(
        tester,
        Row(
          children: [
            SizedBox(
              width: 200,
              child: Oito2TableOfContents(
                controller: controller,
                entries: [
                  for (var i = 0; i < 3; i++)
                    Oito2TocEntry(title: 'Section $i', target: keys[i]),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    SizedBox(key: keys[i], height: 40, child: Text('Head $i')),
                    const SizedBox(height: 4000),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
      bool selected(int i) =>
          tester
              .widget<Semantics>(
                find
                    .ancestor(
                      of: find.text('Section $i'),
                      matching: find.byWidgetPredicate(
                        (w) => w is Semantics && w.properties.selected != null,
                      ),
                    )
                    .first,
              )
              .properties
              .selected ??
          false;
      controller.jumpTo(4100);
      await tester.pump();
      await tester.pump();
      expect(selected(1), isTrue);
      controller.jumpTo(6000);
      await tester.pump();
      await tester.pump();
      expect(find.text('Head 1'), findsNothing);
      expect(selected(1), isTrue);
    });
  });

  group('Oito2FloatingPanel', () {
    testWidgets('the title bar shows the open hand, and the closed hand '
        'while it moves the panel', (tester) async {
      await pumpOito2(
        tester,
        const Stack(
          children: [
            Oito2FloatingPanel(
              title: 'Notes',
              initialRect: Rect.fromLTWH(50, 50, 300, 200),
              child: SizedBox.expand(),
            ),
          ],
        ),
      );
      MouseCursor? cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
      final title = tester.getCenter(find.text('Notes'));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: title);
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grab);
      await mouse.down(title);
      await mouse.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grabbing);
      await mouse.up();
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grab);
      await mouse.moveTo(tester.getCenter(find.bySemanticsLabel('Minimize')));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.click);
      // Lets the tooltip of the button finish.
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('minimizing keeps the content state', (tester) async {
      await pumpOito2(
        tester,
        const Stack(
          children: [
            Oito2FloatingPanel(
              title: 'Notes',
              initialRect: Rect.fromLTWH(50, 50, 300, 200),
              child: TextField(),
            ),
          ],
        ),
      );
      await tester.enterText(find.byType(TextField), 'draft');
      await tester.tap(find.bySemanticsLabel('Minimize'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Minimize'));
      await tester.pumpAndSettle();
      expect(find.text('draft'), findsOneWidget);
    });

    testWidgets('has no close button without onClose', (tester) async {
      await pumpOito2(
        tester,
        const Stack(
          children: [
            Oito2FloatingPanel(
              title: 'Notes',
              initialRect: Rect.fromLTWH(50, 50, 300, 200),
              child: SizedBox(),
            ),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Minimize'), findsOneWidget);
      expect(find.bySemanticsLabel('Close'), findsNothing);
    });

    Future<List<String>> pumpPanel(WidgetTester tester) async {
      final events = <String>[];
      await pumpOito2(
        tester,
        Stack(
          children: [
            Oito2FloatingPanel(
              title: 'Inspector',
              initialRect: const Rect.fromLTWH(50, 50, 300, 200),
              onClose: () => events.add('close'),
              child: const Text('Panel body'),
            ),
          ],
        ),
      );
      return events;
    }

    Rect panelRect(WidgetTester tester) => tester.getRect(
      find
          .ancestor(
            of: find.text('Inspector'),
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.label == 'Inspector',
            ),
          )
          .first,
    );

    testWidgets('moves by dragging the title and resizes by the corner', (
      tester,
    ) async {
      await pumpPanel(tester);
      expect(panelRect(tester).topLeft, const Offset(50, 50));
      await tester.dragFrom(const Offset(70, 70), const Offset(100, 40));
      await tester.pump();
      expect(panelRect(tester).topLeft, const Offset(150, 90));
      final corner = panelRect(tester).bottomRight - const Offset(3, 3);
      await tester.dragFrom(corner, const Offset(50, 30));
      await tester.pump();
      expect(panelRect(tester).size, const Size(350, 230));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('growing past the right edge keeps the left edge', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        const Stack(
          children: [
            Oito2FloatingPanel(
              title: 'Inspector',
              initialRect: Rect.fromLTWH(700, 50, 280, 200),
              child: SizedBox(),
            ),
          ],
        ),
      );
      final corner = panelRect(tester).bottomRight - const Offset(3, 3);
      await tester.dragFrom(corner, const Offset(100, 0));
      await tester.pump();
      final rect = panelRect(tester);
      expect(rect.left, 700);
      expect(rect.right, 1000);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('minimizing a maximized panel leaves only the title bar', (
      tester,
    ) async {
      await pumpPanel(tester);
      await tester.tap(find.bySemanticsLabel('Maximize'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Minimize'));
      await tester.pump();
      final rect = panelRect(tester);
      expect(rect.height, lessThan(60));
      expect(rect.width, 300);
      expect(find.bySemanticsLabel('Maximize'), findsOneWidget);
    });

    testWidgets('maximizes, minimizes and closes', (tester) async {
      final events = await pumpPanel(tester);
      await tester.tap(find.bySemanticsLabel('Maximize'));
      await tester.pump();
      expect(panelRect(tester), Offset.zero & const Size(1000, 800));
      await tester.tap(find.bySemanticsLabel('Restore'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Minimize'));
      await tester.pump();
      expect(find.text('Panel body'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Close'));
      expect(events, ['close']);
    });

    testWidgets('the arrow keys move it from the title bar', (tester) async {
      await pumpPanel(tester);
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowDown, shift: true);
      final rect = panelRect(tester);
      expect(rect.left, 66);
      expect(rect.height, 216);
    });
  });

  group('Oito2Avatar', () {
    test('initials', () {
      expect(oito2Initials('Ana Maria Souza'), 'AS');
      expect(oito2Initials('  joão '), 'J');
      expect(oito2Initials(''), '');
      // Decomposed accents and emoji sequences stay whole.
      expect(oito2Initials('e\u0301lise'), 'E\u0301');
      expect(
        oito2Initials('\u{1F469}\u200D\u{1F4BB} dev'),
        '\u{1F469}\u200D\u{1F4BB}D',
      );
    });

    testWidgets('a group can be square and labelled as a whole', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpOito2(
        tester,
        const Center(
          child: Oito2AvatarGroup(
            shape: Oito2AvatarShape.square,
            semanticLabel: 'Project members',
            avatars: [
              Oito2Avatar(name: 'Ana', shape: Oito2AvatarShape.square),
              Oito2Avatar(name: 'Bia', shape: Oito2AvatarShape.square),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Project members'), findsOneWidget);
      final ring = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(Oito2AvatarGroup),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((ring.decoration! as BoxDecoration).shape, BoxShape.rectangle);
      handle.dispose();
    });

    testWidgets('shows initials and reads name and status', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpOito2(
        tester,
        const Center(
          child: Oito2Avatar(name: 'Ana Souza', status: Oito2AvatarStatus.busy),
        ),
      );
      expect(find.text('AS'), findsOneWidget);
      expect(find.bySemanticsLabel('Ana Souza, Busy'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a group shows the extra count', (tester) async {
      await pumpOito2(
        tester,
        Center(
          child: Oito2AvatarGroup(
            max: 2,
            avatars: [
              for (final n in ['A B', 'C D', 'E F', 'G H'])
                Oito2Avatar(name: n, size: 32),
            ],
          ),
        ),
      );
      expect(find.byType(Oito2Avatar), findsNWidgets(2));
      expect(find.text('+2'), findsOneWidget);
    });
  });

  group('Oito2CopyButton', () {
    testWidgets('a refused copy shows the failure and reports it', (
      tester,
    ) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            throw PlatformException(code: 'denied');
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final errors = <Object>[];
      var copies = 0;
      await pumpOito2(
        tester,
        Center(
          child: Oito2CopyButton(
            text: 'secret',
            onCopied: () => copies++,
            onError: errors.add,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Copy'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(copies, 0);
      expect(errors.single, isA<PlatformException>());
      expect(find.byTooltip("Couldn't copy"), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Copy'), findsOneWidget);
    });

    testWidgets('copies and shows the copied state for a while', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpOito2(
        tester,
        const Center(
          child: SizedBox(
            width: 300,
            child: Oito2CopyField(value: 'https://oito2.dev'),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Copy'));
      await tester.pump();
      expect(copied, 'https://oito2.dev');
      expect(find.byTooltip('Copied'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Copy'), findsOneWidget);
    });
  });

  group('Oito2Marquee', () {
    Widget marquee({double width = 200, String text = 'A long headline'}) =>
        Center(
          child: SizedBox(
            width: width,
            child: Oito2Marquee(speed: 100, child: Text(text)),
          ),
        );

    testWidgets('scrolls content that overflows', (tester) async {
      await pumpOito2(tester, marquee(width: 60));
      await tester.pump();
      expect(find.text('A long headline'), findsNWidgets(2));
      final start = tester.getTopLeft(find.text('A long headline').first).dx;
      await tester.pump(const Duration(milliseconds: 200));
      final later = tester.getTopLeft(find.text('A long headline').first).dx;
      expect(later, lessThan(start));
    });

    testWidgets('content that fits stays still', (tester) async {
      await pumpOito2(tester, marquee(width: 500));
      await tester.pump();
      expect(find.text('A long headline'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('stops under reduced motion and on hover', (tester) async {
      await pumpOito2(
        tester,
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: marquee(width: 60),
        ),
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);

      await pumpOito2(tester, marquee(width: 60));
      await tester.pump();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(Oito2Marquee)),
      );
      await tester.pump();
      final x = tester.getTopLeft(find.text('A long headline').first).dx;
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getTopLeft(find.text('A long headline').first).dx, x);
    });

    double left(WidgetTester tester) =>
        tester.getTopLeft(find.text('A long headline').first).dx;

    testWidgets('a tap pauses and resumes the scroll', (tester) async {
      await pumpOito2(tester, marquee(width: 60));
      await tester.pump();
      await tester.tap(find.byType(Oito2Marquee));
      await tester.pump();
      final paused = left(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(left(tester), paused);
      await tester.tap(find.byType(Oito2Marquee));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(left(tester), isNot(paused));
    });

    testWidgets('takes the focus, which pauses it, and Space toggles it', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Center(
          child: SizedBox(
            width: 60,
            child: Oito2Marquee(
              speed: 100,
              pauseOnHover: false,
              child: const Text('A long headline'),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      // Without pauseOnHover the focus alone doesn't stop it.
      var start = left(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(left(tester), isNot(start));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      start = left(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(left(tester), start);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(left(tester), isNot(start));
    });

    testWidgets('the keyboard focus stops it with pauseOnHover', (
      tester,
    ) async {
      await pumpOito2(tester, marquee(width: 60));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final start = left(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(left(tester), start);
    });

    testWidgets('turning pauseOnHover off while hovered resumes it', (
      tester,
    ) async {
      Widget build(bool pause) => Center(
        child: SizedBox(
          width: 60,
          child: Oito2Marquee(
            speed: 100,
            pauseOnHover: pause,
            child: const Text('A long headline'),
          ),
        ),
      );
      await pumpOito2(tester, build(true));
      await tester.pump();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(Oito2Marquee)),
      );
      await tester.pump();
      await pumpOito2(tester, build(false));
      await tester.pump();
      final start = left(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(left(tester), isNot(start));
    });

    testWidgets('shows the click cursor while it scrolls', (tester) async {
      await pumpOito2(tester, marquee(width: 60));
      await tester.pump();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(Oito2Marquee)),
      );
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
    });
  });

  group('Oito2TimerController', () {
    test('formats durations', () {
      expect(oito2FormatDuration(const Duration(seconds: 5)), '0:05');
      expect(
        oito2FormatDuration(const Duration(minutes: 61, seconds: 2)),
        '1:01:02',
      );
      expect(
        oito2FormatDuration(const Duration(milliseconds: 1250), tenths: true),
        '0:01.2',
      );
    });

    testWidgets('counts down, pauses and completes', (tester) async {
      var completed = 0;
      final timer = Oito2TimerController(
        countdown: const Duration(seconds: 5),
        now: () => tester.binding.clock.now(),
        onComplete: () => completed++,
      );
      addTearDown(timer.dispose);
      await pumpOito2(tester, Center(child: Oito2TimerText(controller: timer)));
      expect(find.text('0:05'), findsOneWidget);
      timer.start();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('0:03'), findsOneWidget);
      timer.pause();
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('0:03'), findsOneWidget);
      timer.start();
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('0:00'), findsOneWidget);
      expect(timer.isCompleted, isTrue);
      expect(timer.isRunning, isFalse);
      expect(completed, 1);
      timer.reset();
      await tester.pump();
      expect(find.text('0:05'), findsOneWidget);
    });

    testWidgets('a stopwatch counts up', (tester) async {
      final timer = Oito2TimerController(now: () => tester.binding.clock.now());
      addTearDown(timer.dispose);
      await pumpOito2(tester, Center(child: Oito2TimerText(controller: timer)));
      timer.start();
      await tester.pump(const Duration(seconds: 65));
      expect(find.text('1:05'), findsOneWidget);
      timer.pause();
    });

    testWidgets('a countdown completes on time between ticks', (tester) async {
      var completed = 0;
      final timer = Oito2TimerController(
        countdown: const Duration(milliseconds: 1500),
        now: () => tester.binding.clock.now(),
        onComplete: () => completed++,
      );
      addTearDown(timer.dispose);
      timer.start();
      await tester.pump(const Duration(milliseconds: 1500));
      expect(completed, 1);
      expect(timer.remaining, Duration.zero);
    });

    testWidgets('pause and reset do nothing once disposed', (tester) async {
      final timer = Oito2TimerController(now: () => tester.binding.clock.now());
      timer.start();
      timer.dispose();
      timer.pause();
      timer.reset();
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not start once disposed', (tester) async {
      final timer = Oito2TimerController(now: () => tester.binding.clock.now());
      timer.dispose();
      timer.start();
      expect(timer.isRunning, isFalse);
    });
  });

  group('Oito2TreeView', () {
    Future<Oito2TreeController> pumpTree(
      WidgetTester tester, {
      Oito2SelectionMode mode = Oito2SelectionMode.single,
      bool checkable = false,
      String query = '',
      ValueChanged<Oito2TreeNode<void>>? onActivate,
      void Function(Oito2TreeNode<void>, String)? onRename,
    }) async {
      final controller = Oito2TreeController(selectionMode: mode);
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          width: 300,
          height: 400,
          child: Oito2TreeView(
            collection: _files,
            controller: controller,
            checkable: checkable,
            query: query,
            onActivate: onActivate,
            onRename: onRename,
            semanticLabel: 'Files',
          ),
        ),
      );
      return controller;
    }

    testWidgets('rows and disclosure arrows show the click cursor', (
      tester,
    ) async {
      await pumpTree(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      for (final finder in [
        find.text('README.md'),
        find.byIcon(LucideIcons.chevron_right).first,
      ]) {
        await mouse.moveTo(tester.getCenter(finder));
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.click,
        );
      }
    });

    testWidgets('assistive technologies open and close branches', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final controller = await pumpTree(tester);
      SemanticsData data() =>
          tester.getSemantics(find.text('src')).getSemanticsData();
      void perform(SemanticsAction action) {
        final node = tester.getSemantics(find.text('src'));
        node.owner!.performAction(node.id, action);
      }

      expect(data().hasAction(SemanticsAction.expand), isTrue);
      expect(data().hasAction(SemanticsAction.collapse), isFalse);
      perform(SemanticsAction.expand);
      await tester.pump();
      expect(controller.isExpanded('src'), isTrue);
      expect(data().hasAction(SemanticsAction.expand), isFalse);
      expect(data().hasAction(SemanticsAction.collapse), isTrue);
      perform(SemanticsAction.collapse);
      await tester.pump();
      expect(controller.isExpanded('src'), isFalse);
      final leaf = tester
          .getSemantics(find.text('README.md'))
          .getSemanticsData();
      expect(leaf.hasAction(SemanticsAction.expand), isFalse);
      expect(leaf.hasAction(SemanticsAction.collapse), isFalse);
      semantics.dispose();
    });

    testWidgets('assistive technologies activate enabled rows', (tester) async {
      final semantics = tester.ensureSemantics();
      final activated = <String>[];
      await pumpTree(tester, onActivate: (node) => activated.add(node.value));
      final open = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Open'),
      );
      List<int> actionsOf(String label) =>
          tester
              .getSemantics(find.text(label))
              .getSemanticsData()
              .customSemanticsActionIds ??
          const [];
      expect(actionsOf('README.md'), contains(open));
      expect(actionsOf('LICENSE'), isNot(contains(open)));
      final node = tester.getSemantics(find.text('README.md'));
      node.owner!.performAction(node.id, SemanticsAction.customAction, open);
      expect(activated, ['README.md']);
      semantics.dispose();
    });

    testWidgets('the arrow keys move, open and close branches', (tester) async {
      final controller = await pumpTree(tester);
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.home);
      expect(controller.selected, {'src'});
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(controller.isExpanded('src'), isTrue);
      expect(find.text('main.dart'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(controller.selected, {'src/main.dart'});
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(controller.selected, {'src'});
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(controller.isExpanded('src'), isFalse);
      await _key(tester, LogicalKeyboardKey.end);
      expect(controller.selected, {'README.md'});
      await _key(tester, LogicalKeyboardKey.keyS);
      expect(controller.selected, {'src'});
    });

    testWidgets('Enter activates; a double click on a branch toggles it', (
      tester,
    ) async {
      final activated = <String>[];
      await pumpTree(tester, onActivate: (n) => activated.add(n.value));
      await tester.tap(find.text('README.md'));
      await _key(tester, LogicalKeyboardKey.enter);
      expect(activated, ['README.md']);

      final controller = await pumpTree(tester);
      await tester.tap(find.text('src'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('src'));
      await tester.pumpAndSettle();
      expect(controller.isExpanded('src'), isTrue);
    });

    testWidgets('two slow clicks are not a double click', (tester) async {
      final activated = <String>[];
      await pumpTree(tester, onActivate: (n) => activated.add(n.value));
      await tester.tap(find.text('README.md'));
      await tester.pump(const Duration(seconds: 3));
      await tester.tap(find.text('README.md'));
      await tester.pump();
      expect(activated, isEmpty);
      await tester.tap(find.text('README.md'));
      await tester.pump(const Duration(milliseconds: 80));
      expect(activated, ['README.md']);
    });

    testWidgets('Shift+click works after the anchor branch closes', (
      tester,
    ) async {
      final controller = await pumpTree(
        tester,
        mode: Oito2SelectionMode.multiple,
      );
      controller.expandAll(_files);
      await tester.pump();
      await tester.tap(find.text('a.dart'));
      await tester.pump(const Duration(seconds: 1));
      controller.setExpanded('src/widgets', false);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.tap(find.text('README.md'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(controller.selected, {'README.md'});
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('check boxes cascade and show the mixed state', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = await pumpTree(tester, checkable: true);
      controller.expandAll(_files);
      await tester.pump();
      await tester.tap(find.text('widgets'));
      await _key(tester, LogicalKeyboardKey.space);
      expect(controller.checked, {'src/widgets/a.dart', 'src/widgets/b.dart'});
      expect(controller.checkStateOf(_files, 'src'), isNull);
      expect(controller.checkStateOf(_files, 'src/widgets'), isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel('src')),
        isSemantics(isCheckStateMixed: true),
      );
      handle.dispose();
    });

    testWidgets('multiple selection with Shift, Control and Control+A', (
      tester,
    ) async {
      final controller = await pumpTree(
        tester,
        mode: Oito2SelectionMode.multiple,
      );
      await tester.tap(find.text('src'));
      await _key(tester, LogicalKeyboardKey.arrowDown, shift: true);
      expect(controller.selected, {'src', 'README.md'});
      // Control+click toggles one node without touching the others.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.text('src'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(controller.selected, {'README.md'});
      // Control+A selects every enabled visible node, the opened branch's
      // children included.
      controller.setExpanded('src', true);
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.keyA, control: true);
      expect(controller.selected, {
        'src',
        'src/main.dart',
        'src/widgets',
        'README.md',
      });
    });

    testWidgets('a query shows matches with their ancestors', (tester) async {
      await pumpTree(tester, query: 'b.da');
      expect(find.byType(Oito2HighlightedText), findsNWidgets(3));
      expect(find.text('README.md'), findsNothing);
    });

    testWidgets('F2 renames the active node', (tester) async {
      final renamed = <String>[];
      await pumpTree(tester, onRename: (n, label) => renamed.add(label));
      await tester.tap(find.text('README.md'));
      await _key(tester, LogicalKeyboardKey.f2);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'READ.md');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(renamed, ['READ.md']);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('Escape cancels a rename', (tester) async {
      final renamed = <String>[];
      await pumpTree(tester, onRename: (n, label) => renamed.add(label));
      await tester.tap(find.text('README.md'));
      await _key(tester, LogicalKeyboardKey.f2);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'READ.md');
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(renamed, isEmpty);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('README.md'), findsOneWidget);
    });

    testWidgets('a rename ends when its row goes away', (tester) async {
      final controller = Oito2TreeController();
      addTearDown(controller.dispose);
      var query = '';
      late StateSetter setQuery;
      await pumpOito2(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            setQuery = setState;
            return SizedBox(
              width: 300,
              height: 400,
              child: Oito2TreeView(
                collection: _files,
                controller: controller,
                query: query,
                onRename: (_, _) {},
              ),
            );
          },
        ),
      );
      await tester.tap(find.text('README.md'));
      await _key(tester, LogicalKeyboardKey.f2);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      setQuery(() => query = 'main');
      await tester.pumpAndSettle();
      setQuery(() => query = '');
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('README.md'));
      await _key(tester, LogicalKeyboardKey.home);
      expect(controller.selected, {'src'});
    });

    Future<Oito2TreeController> pumpFocusedTree(
      WidgetTester tester,
      Oito2TreeCollection<void> collection, {
      TextDirection textDirection = TextDirection.ltr,
    }) async {
      final controller = Oito2TreeController();
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          width: 300,
          height: 300,
          child: Oito2TreeView(
            autofocus: true,
            collection: collection,
            controller: controller,
          ),
        ),
        textDirection: textDirection,
      );
      await tester.pump();
      return controller;
    }

    testWidgets('the arrows follow the reading direction in RTL', (
      tester,
    ) async {
      final controller = await pumpFocusedTree(
        tester,
        _files,
        textDirection: TextDirection.rtl,
      );
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(controller.isExpanded('src'), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(controller.isExpanded('src'), isFalse);
    });

    testWidgets('typing the same letter cycles through its matches', (
      tester,
    ) async {
      final controller = await pumpFocusedTree(
        tester,
        Oito2TreeCollection<void>([
          const Oito2TreeNode(value: 'alpha'),
          const Oito2TreeNode(value: 'apple'),
          const Oito2TreeNode(value: 'beta'),
        ]),
      );
      final seen = <String>[];
      for (var i = 0; i < 3; i++) {
        await _key(tester, LogicalKeyboardKey.keyA);
        seen.add(controller.selected.single);
      }
      expect(seen, ['apple', 'alpha', 'apple']);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('an empty branch loads its children once', (tester) async {
      var loads = 0;
      final controller = Oito2TreeController();
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          width: 300,
          height: 300,
          child: _Host<Oito2TreeCollection<void>>(
            initial: Oito2TreeCollection([
              const Oito2TreeNode(value: 'remote', children: []),
            ]),
            builder: (tree, set) => Oito2TreeView(
              collection: tree,
              controller: controller,
              onLoadChildren: (node) async {
                loads++;
                await Future<void>.delayed(const Duration(seconds: 1));
                set(
                  tree.insert('remote', [
                    const Oito2TreeNode(value: 'remote/file.txt'),
                  ]),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(LucideIcons.chevron_right));
      await tester.pump();
      expect(find.byType(Oito2CircularProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('remote/file.txt'), findsOneWidget);
      expect(loads, 1);
    });
    testWidgets('the keyboard keeps the active row fully in view', (
      tester,
    ) async {
      final controller = Oito2TreeController();
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            height: 200,
            child: Oito2TreeView(
              autofocus: true,
              controller: controller,
              collection: Oito2TreeCollection<void>([
                for (var i = 0; i < 30; i++) Oito2TreeNode(value: 'n$i'),
              ]),
            ),
          ),
        ),
      );
      await tester.pump();
      final view = tester.getRect(find.byType(Oito2TreeView<void>));
      for (var i = 0; i < 12; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
      }
      // Rows are a fixed height apart; the last one shown and the list
      // padding below it fit in the view.
      final height =
          tester.getCenter(find.text('n12')).dy -
          tester.getCenter(find.text('n11')).dy;
      final rowBottom = tester.getCenter(find.text('n12')).dy + height / 2;
      expect(rowBottom + Oito2Spacing.xs, lessThanOrEqualTo(view.bottom));
      for (var i = 0; i < 12; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
      }
      expect(tester.getRect(find.text('n0')).top, greaterThan(view.top));
    });

    testWidgets('branches opened from code load their children once', (
      tester,
    ) async {
      final loads = <String>[];
      final controller = Oito2TreeController(expanded: const ['first']);
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          width: 300,
          height: 300,
          child: _Host<Oito2TreeCollection<void>>(
            initial: Oito2TreeCollection([
              const Oito2TreeNode(value: 'first', children: []),
              const Oito2TreeNode(value: 'second', children: []),
            ]),
            builder: (tree, set) => Oito2TreeView(
              collection: tree,
              controller: controller,
              onLoadChildren: (node) async {
                loads.add(node.value);
                await Future<void>.delayed(const Duration(seconds: 1));
                set(
                  _hostValue<Oito2TreeCollection<void>>(tester).insert(
                    node.value,
                    [Oito2TreeNode(value: '${node.value}/file.txt')],
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();
      controller.setExpanded('second', true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('first/file.txt'), findsOneWidget);
      expect(find.text('second/file.txt'), findsOneWidget);
      expect(loads, ['first', 'second']);
    });

    testWidgets('a failed load is reported and retried on reopening', (
      tester,
    ) async {
      var loads = 0;
      final controller = Oito2TreeController();
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          width: 300,
          height: 300,
          child: _Host<Oito2TreeCollection<void>>(
            initial: Oito2TreeCollection([
              const Oito2TreeNode(value: 'remote', children: []),
            ]),
            builder: (tree, set) => Oito2TreeView(
              collection: tree,
              controller: controller,
              onLoadChildren: (node) async {
                if (++loads == 1) throw StateError('offline');
                set(
                  tree.insert('remote', [
                    const Oito2TreeNode(value: 'remote/file.txt'),
                  ]),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(LucideIcons.chevron_right));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isStateError);
      expect(controller.isExpanded('remote'), isFalse);
      await tester.tap(find.byIcon(LucideIcons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.text('remote/file.txt'), findsOneWidget);
      expect(loads, 2);
    });

    testWidgets('controlled checks show the given states and only report', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final changes = <(String, bool)>[];
      final controller = Oito2TreeController();
      addTearDown(controller.dispose);
      final collection = Oito2TreeCollection<void>([
        const Oito2TreeNode(value: 'remote', children: []),
        const Oito2TreeNode(value: 'partial', children: []),
        const Oito2TreeNode(value: 'README.md'),
      ]);
      final states = <String, bool?>{
        'remote': true,
        'partial': null,
        'README.md': false,
      };
      await pumpOito2(
        tester,
        SizedBox(
          width: 300,
          height: 300,
          child: Oito2TreeView(
            collection: collection,
            controller: controller,
            checkable: true,
            checkState: (node) => states[node.value],
            onCheckChanged: (node, checked) =>
                changes.add((node.value, checked)),
          ),
        ),
      );
      // A branch without loaded children shows the state it is given.
      expect(
        tester.getSemantics(find.bySemanticsLabel('remote')),
        isSemantics(isChecked: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('partial')),
        isSemantics(isCheckStateMixed: true),
      );
      await tester.tap(find.byType(Oito2Checkbox).at(1));
      await tester.pump();
      await tester.tap(find.text('README.md'));
      await _key(tester, LogicalKeyboardKey.space);
      await tester.tap(find.text('remote'));
      await _key(tester, LogicalKeyboardKey.space);
      expect(changes, [
        ('partial', true),
        ('README.md', true),
        ('remote', false),
      ]);
      expect(controller.checked, isEmpty);
      // Nothing propagates: the shown states stay what the app returns.
      expect(
        tester.getSemantics(find.bySemanticsLabel('partial')),
        isSemantics(isCheckStateMixed: true),
      );
      handle.dispose();
    });

    testWidgets('pending rows show a mark and a hint', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = Oito2TreeController();
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          width: 300,
          height: 300,
          child: Oito2TreeView(
            collection: _files,
            controller: controller,
            isPending: (node) => node.value == 'README.md',
          ),
        ),
      );
      expect(find.byKey(const ValueKey('oito2-tree-pending')), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('README.md')),
        isSemantics(hint: 'Pending change'),
      );
      handle.dispose();
    });

    Future<(Oito2TreeController, List<(String, Offset, bool)>)> pumpMenuTree(
      WidgetTester tester, {
      Oito2SelectionMode mode = Oito2SelectionMode.single,
    }) async {
      final calls = <(String, Offset, bool)>[];
      final controller = Oito2TreeController(selectionMode: mode);
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            height: 300,
            child: Oito2TreeView(
              collection: _files,
              controller: controller,
              onContextMenu: (node, position, byKeyboard) =>
                  calls.add((node.value, position, byKeyboard)),
            ),
          ),
        ),
      );
      return (controller, calls);
    }

    testWidgets('a secondary click selects the row and calls onContextMenu', (
      tester,
    ) async {
      final (controller, calls) = await pumpMenuTree(tester);
      final at = tester.getCenter(find.text('README.md'));
      await tester.tapAt(at, buttons: kSecondaryButton);
      await tester.pump();
      expect(calls, [('README.md', at, false)]);
      expect(controller.selected, {'README.md'});
      await tester.tap(find.text('LICENSE'), buttons: kSecondaryButton);
      await tester.pump();
      expect(calls, hasLength(1));
    });

    testWidgets('a secondary click keeps a multiple selection holding it', (
      tester,
    ) async {
      final (controller, calls) = await pumpMenuTree(
        tester,
        mode: Oito2SelectionMode.multiple,
      );
      controller.setSelected(['src', 'README.md']);
      await tester.pump();
      await tester.tap(find.text('README.md'), buttons: kSecondaryButton);
      await tester.pump();
      expect(controller.selected, {'src', 'README.md'});
      controller.setSelected(['src']);
      await tester.tap(find.text('README.md'), buttons: kSecondaryButton);
      await tester.pump();
      expect(controller.selected, {'README.md'});
      expect(calls.map((c) => c.$1), ['README.md', 'README.md']);
    });

    testWidgets('the Menu key and Shift+F10 open the active row menu', (
      tester,
    ) async {
      final (controller, calls) = await pumpMenuTree(tester);
      await tester.tap(find.text('README.md'));
      await tester.pump(const Duration(seconds: 1));
      await _key(tester, LogicalKeyboardKey.contextMenu);
      await _key(tester, LogicalKeyboardKey.home);
      await _key(tester, LogicalKeyboardKey.f10, shift: true);
      expect(calls.map((c) => c.$1), ['README.md', 'src']);
      expect(controller.selected, {'src'});
      // The position is the bottom-start corner of the row.
      final view = tester.getRect(find.byType(Oito2TreeView<void>));
      final row = tester.getRect(find.text('README.md'));
      final (_, position, byKeyboard) = calls.first;
      expect(byKeyboard, isTrue);
      expect(calls.last.$3, isTrue);
      expect(position.dx, view.left + Oito2Spacing.xs);
      expect(position.dy, greaterThan(row.bottom));
      expect(position.dy, lessThan(row.bottom + row.height * 2));
    });

    Future<List<(String, double)>> pumpColumnTree(WidgetTester tester) async {
      final resized = <(String, double)>[];
      final controller = Oito2TreeController(expanded: _files.branchValues);
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          width: 400,
          height: 400,
          child: Oito2TreeView(
            collection: _files,
            controller: controller,
            onColumnResized: (id, width) => resized.add((id, width)),
            columns: [
              const Oito2TableColumn(id: 'name', label: 'Name'),
              Oito2TableColumn(
                id: 'size',
                label: 'Size',
                width: const Oito2ColumnWidth.fixed(80),
                alignment: AlignmentDirectional.centerEnd,
                resizable: true,
                cellBuilder: (context, node) => Text('${node.value}#'),
              ),
            ],
          ),
        ),
      );
      return resized;
    }

    testWidgets('columns show a header and align across depths', (
      tester,
    ) async {
      await pumpColumnTree(tester);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Size'), findsOneWidget);
      final ends = {
        for (final v in ['src#', 'src/widgets#', 'src/widgets/a.dart#'])
          tester.getRect(find.text(v)).right,
      };
      expect(ends, hasLength(1));
      // The header label ends where the cells end.
      expect(
        tester.getRect(find.text('Size')).right,
        moreOrLessEquals(ends.single, epsilon: 0.01),
      );
    });

    testWidgets('the focus border of the active row keeps the cells aligned', (
      tester,
    ) async {
      await pumpColumnTree(tester);
      final before = tester.getRect(find.text('src/widgets#')).right;
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text('src/widgets#')).right, before);
    });

    testWidgets('dragging a header handle resizes the column', (tester) async {
      final resized = await pumpColumnTree(tester);
      double sizeWidth() => tester
          .getSize(
            find
                .ancestor(
                  of: find.text('Size'),
                  matching: find.byType(SizedBox),
                )
                .first,
          )
          .width;
      expect(sizeWidth(), 80);
      final handle = find.byType(ResizeHandle);
      expect(handle, findsOneWidget);
      await tester.drag(handle, const Offset(30, 0));
      await tester.pump();
      expect(resized, hasLength(1));
      expect(resized.single.$1, 'size');
      expect(resized.single.$2, moreOrLessEquals(110, epsilon: 1));
      expect(sizeWidth(), moreOrLessEquals(110, epsilon: 1));
    });

    testWidgets('a controlled tree of 50,000 nodes builds only shown rows', (
      tester,
    ) async {
      final collection = Oito2TreeCollection<void>([
        for (var b = 0; b < 500; b++)
          Oito2TreeNode(
            value: 'b$b',
            children: [
              for (var l = 0; l < 99; l++) Oito2TreeNode(value: 'b$b/l$l'),
            ],
          ),
      ]);
      final controller = Oito2TreeController(expanded: collection.branchValues);
      addTearDown(controller.dispose);
      var checks = 0;
      var pendings = 0;
      await pumpOito2(
        tester,
        SizedBox(
          width: 300,
          height: 400,
          child: Oito2TreeView(
            collection: collection,
            controller: controller,
            checkable: true,
            checkState: (node) {
              checks++;
              return node.value.hashCode.isEven;
            },
            onCheckChanged: (_, _) {},
            isPending: (node) {
              pendings++;
              return false;
            },
          ),
        ),
      );
      expect(checks, lessThan(100));
      expect(pendings, lessThan(100));
      checks = 0;
      final list = find.byType(ListView);
      for (var i = 0; i < 10; i++) {
        await tester.drag(list, const Offset(0, -3000));
        await tester.pump();
      }
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(40000 * 34.0);
      await tester.pump();
      expect(checks, lessThan(1000));
      expect(find.textContaining('/l'), findsWidgets);
    });
  });

  group('Oito2JsonTreeView', () {
    test('paths for keys and indexes', () {
      final tree = oito2JsonTree({
        'name': 'oito2',
        'tags': ['ui', 'flutter'],
        'a b': null,
      });
      expect(tree.values, [
        r'$',
        r'$.name',
        r'$.tags',
        r'$.tags[0]',
        r'$.tags[1]',
        r'$["a b"]',
      ]);
    });

    testWidgets('new data opens to the expand depth again', (tester) async {
      Widget build(Object data) => SizedBox(
        width: 400,
        height: 300,
        child: Oito2JsonTreeView(data: data, expandDepth: 2),
      );
      await pumpOito2(
        tester,
        build({
          'a': {'b': 1},
        }),
      );
      expect(find.textContaining('b', findRichText: true), findsWidgets);
      await pumpOito2(
        tester,
        build({
          'z': {'w': 1},
        }),
      );
      await tester.pump();
      expect(find.textContaining('w', findRichText: true), findsOneWidget);
    });

    testWidgets('shows values JSON cannot encode', (tester) async {
      await pumpOito2(
        tester,
        SizedBox(
          width: 400,
          height: 300,
          child: Oito2JsonTreeView(
            data: {'ratio': double.nan, 'when': DateTime.utc(2026)},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('NaN', findRichText: true), findsOneWidget);
      expect(find.textContaining('2026', findRichText: true), findsOneWidget);
    });

    testWidgets('shows keys, values and sizes', (tester) async {
      await pumpOito2(
        tester,
        const SizedBox(
          width: 400,
          height: 300,
          child: Oito2JsonTreeView(
            data: {
              'name': 'oito2',
              'stars': 42,
              'tags': ['ui'],
            },
          ),
        ),
      );
      expect(
        find.textContaining('"oito2"', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('42', findRichText: true), findsOneWidget);
      expect(find.textContaining('[1]', findRichText: true), findsOneWidget);
    });
  });
}
