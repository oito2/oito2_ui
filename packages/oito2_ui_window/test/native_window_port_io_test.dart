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
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui_window/src/native_window_port_io.dart';
import 'package:window_manager/window_manager.dart' show ResizeEdge;

void main() {
  test('each window edge maps to the native resize edge of its side', () {
    expect(
      {for (final edge in Oito2WindowEdge.values) edge: resizeEdgeOf(edge)},
      {
        Oito2WindowEdge.top: ResizeEdge.top,
        Oito2WindowEdge.bottom: ResizeEdge.bottom,
        Oito2WindowEdge.left: ResizeEdge.left,
        Oito2WindowEdge.right: ResizeEdge.right,
        Oito2WindowEdge.topLeft: ResizeEdge.topLeft,
        Oito2WindowEdge.topRight: ResizeEdge.topRight,
        Oito2WindowEdge.bottomLeft: ResizeEdge.bottomLeft,
        Oito2WindowEdge.bottomRight: ResizeEdge.bottomRight,
      },
    );
  });

  test('the system menu opens at the given content position', () {
    var cursorRead = false;
    final position = systemMenuPositionOf(const Offset(40, 12), () {
      cursorRead = true;
      return const Offset(500, 300);
    });
    expect(position, const Offset(40, 12));
    expect(cursorRead, isFalse);
  });

  test('without a position the system menu opens at the cursor', () {
    expect(
      systemMenuPositionOf(null, () => const Offset(500, 300)),
      const Offset(500, 300),
    );
  });
}
