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
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import 'fake_window_controller.dart';

/// The window size the tests use.
const _size = Size(800, 600);

/// A point inside each edge and corner arm of an [_size] window.
const _points = <(Offset, Oito2WindowEdge, MouseCursor)>[
  (Offset(400, 2), Oito2WindowEdge.top, SystemMouseCursors.resizeUp),
  (Offset(400, 597), Oito2WindowEdge.bottom, SystemMouseCursors.resizeDown),
  (Offset(2, 300), Oito2WindowEdge.left, SystemMouseCursors.resizeLeft),
  (Offset(797, 300), Oito2WindowEdge.right, SystemMouseCursors.resizeRight),
  (Offset(2, 2), Oito2WindowEdge.topLeft, SystemMouseCursors.resizeUpLeft),
  (Offset(12, 2), Oito2WindowEdge.topLeft, SystemMouseCursors.resizeUpLeft),
  (Offset(2, 12), Oito2WindowEdge.topLeft, SystemMouseCursors.resizeUpLeft),
  (Offset(797, 2), Oito2WindowEdge.topRight, SystemMouseCursors.resizeUpRight),
  (Offset(788, 2), Oito2WindowEdge.topRight, SystemMouseCursors.resizeUpRight),
  (Offset(797, 12), Oito2WindowEdge.topRight, SystemMouseCursors.resizeUpRight),
  (
    Offset(2, 597),
    Oito2WindowEdge.bottomLeft,
    SystemMouseCursors.resizeDownLeft,
  ),
  (
    Offset(2, 588),
    Oito2WindowEdge.bottomLeft,
    SystemMouseCursors.resizeDownLeft,
  ),
  (
    Offset(797, 597),
    Oito2WindowEdge.bottomRight,
    SystemMouseCursors.resizeDownRight,
  ),
  (
    Offset(788, 597),
    Oito2WindowEdge.bottomRight,
    SystemMouseCursors.resizeDownRight,
  ),
];

/// Pumps an app under an [Oito2WindowScope] holding [controller], with a
/// counter button that fills the window.
Future<void> _pump(
  WidgetTester tester,
  Oito2WindowController? controller, {
  bool resizeEdges = true,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  tester.view.physicalSize = _size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Oito2WindowScope(
      controller: controller,
      resizeEdges: resizeEdges,
      child: MaterialApp(
        home: Directionality(
          textDirection: textDirection,
          child: const _Counter(),
        ),
      ),
    ),
  );
}

/// A button filling the window that counts its taps, so tests see whether
/// a press reaches the app and whether the app keeps its state.
class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _count++),
      child: SizedBox.expand(child: Center(child: Text('taps $_count'))),
    );
  }
}

/// Returns the cursor shown with the mouse at [position].
Future<MouseCursor?> _cursorAt(WidgetTester tester, Offset position) async {
  final gesture = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    pointer: 1,
  );
  await gesture.addPointer(location: position);
  await tester.pump();
  final cursor = RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(
    1,
  );
  await gesture.removePointer();
  return cursor;
}

/// Drags with the mouse from [position] and returns the edges the resizes
/// of [controller] started from.
Future<List<Oito2WindowEdge>> _dragFrom(
  WidgetTester tester,
  FakeResizableWindowController controller,
  Offset position,
) async {
  controller.resizes.clear();
  final gesture = await tester.startGesture(
    position,
    kind: PointerDeviceKind.mouse,
  );
  await gesture.moveBy(const Offset(30, 30));
  await gesture.up();
  await gesture.removePointer();
  await tester.pumpAndSettle();
  return List.of(controller.resizes);
}

void main() {
  group('Oito2WindowScope resize edges', () {
    testWidgets('each edge and corner starts its resize when dragged', (
      tester,
    ) async {
      final controller = FakeResizableWindowController();
      await _pump(tester, controller);
      for (final (position, edge, _) in _points) {
        expect(await _dragFrom(tester, controller, position), [
          edge,
        ], reason: '$position');
      }
      expect(find.text('taps 0'), findsOneWidget);
    });

    testWidgets('each edge and corner shows its resize cursor', (tester) async {
      await _pump(tester, FakeResizableWindowController());
      for (final (position, _, cursor) in _points) {
        expect(await _cursorAt(tester, position), cursor, reason: '$position');
      }
      expect(
        await _cursorAt(tester, const Offset(400, 300)),
        SystemMouseCursors.basic,
      );
    });

    testWidgets('the edges keep their physical sides right to left', (
      tester,
    ) async {
      final controller = FakeResizableWindowController();
      await _pump(tester, controller, textDirection: TextDirection.rtl);
      expect(await _dragFrom(tester, controller, const Offset(2, 300)), [
        Oito2WindowEdge.left,
      ]);
      expect(
        await _cursorAt(tester, const Offset(797, 2)),
        SystemMouseCursors.resizeUpRight,
      );
    });

    testWidgets('the app gets the presses inside the edges', (tester) async {
      final controller = FakeResizableWindowController();
      await _pump(tester, controller);
      await tester.tapAt(const Offset(400, 300));
      await tester.tapAt(const Offset(8, 300));
      await tester.pump();
      expect(find.text('taps 2'), findsOneWidget);
      expect(
        await _dragFrom(tester, controller, const Offset(8, 300)),
        isEmpty,
      );
    });

    testWidgets('maximized and full-screen windows have no edges', (
      tester,
    ) async {
      final controller = FakeResizableWindowController(
        initial: const Oito2WindowState(isMaximized: true),
      );
      await _pump(tester, controller);
      expect(
        await _dragFrom(tester, controller, const Offset(2, 300)),
        isEmpty,
      );
      expect(
        await _cursorAt(tester, const Offset(2, 300)),
        SystemMouseCursors.basic,
      );

      controller.value = const Oito2WindowState(isFullScreen: true);
      await tester.pump();
      expect(
        await _dragFrom(tester, controller, const Offset(2, 300)),
        isEmpty,
      );

      await tester.tapAt(const Offset(400, 300));
      await tester.pump();
      controller.value = const Oito2WindowState();
      await tester.pump();
      expect(await _dragFrom(tester, controller, const Offset(2, 300)), [
        Oito2WindowEdge.left,
      ]);
      // The app keeps its state while the edges come and go.
      expect(find.text('taps 1'), findsOneWidget);
    });

    testWidgets('no edges while the system decorates the window', (
      tester,
    ) async {
      final controller = FakeResizableWindowController(
        initial: const Oito2WindowState(isServerDecorated: true),
      );
      await _pump(tester, controller);
      expect(
        await _dragFrom(tester, controller, const Offset(2, 300)),
        isEmpty,
      );
      controller.value = const Oito2WindowState();
      await tester.pump();
      expect(await _dragFrom(tester, controller, const Offset(2, 300)), [
        Oito2WindowEdge.left,
      ]);
    });

    testWidgets('no edges when the window has native ones', (tester) async {
      final controller = FakeResizableWindowController(needsResizeEdges: false);
      await _pump(tester, controller);
      expect(
        await _dragFrom(tester, controller, const Offset(2, 300)),
        isEmpty,
      );
      expect(
        await _cursorAt(tester, const Offset(2, 300)),
        SystemMouseCursors.basic,
      );
    });

    testWidgets('resizeEdges false leaves the edges out', (tester) async {
      final controller = FakeResizableWindowController();
      await _pump(tester, controller, resizeEdges: false);
      expect(
        await _dragFrom(tester, controller, const Offset(2, 300)),
        isEmpty,
      );
      expect(
        await _cursorAt(tester, const Offset(2, 300)),
        SystemMouseCursors.basic,
      );
      await tester.tapAt(const Offset(2, 300));
      await tester.pump();
      expect(find.text('taps 1'), findsOneWidget);
    });

    testWidgets('controllers that do not resize get no edges', (tester) async {
      final controller = FakeWindowController();
      await _pump(tester, controller);
      expect(
        await _cursorAt(tester, const Offset(2, 300)),
        SystemMouseCursors.basic,
      );
      await tester.tapAt(const Offset(2, 300));
      await tester.pump();
      expect(find.text('taps 1'), findsOneWidget);
    });

    testWidgets('the edges are left out of the semantics tree', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, FakeResizableWindowController());
      expect(
        find.semantics.byPredicate(
          (node) => node.rect.width <= 16 || node.rect.height <= 16,
        ),
        findsNothing,
      );
      handle.dispose();
    });
  });
}
