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
import 'package:material_ui/material_ui.dart';

import 'window_controller.dart';

/// Invisible resize edges along the borders of [child]: a band of
/// [edgeWidth] pixels on each side and L-shaped corners that reach
/// [cornerSize] pixels along both sides they join.
///
/// Each edge shows its resize cursor, and pressing it and dragging calls
/// [Oito2WindowResizer.startResize] of [resizer] with its edge. The edges
/// leave while [state] is maximized, in full-screen mode or decorated by
/// the system, whose borders resize the window then. They are left
/// out of the semantics tree: the window manager offers resizing to
/// assistive technologies.
class Oito2WindowResizeEdges extends StatelessWidget {
  /// Creates resize edges around [child].
  const Oito2WindowResizeEdges({
    super.key,
    required this.state,
    required this.resizer,
    required this.child,
  });

  /// The thickness of the edge bands, in logical pixels.
  static const double edgeWidth = 6;

  /// How far a corner reaches along each side it joins, in logical pixels.
  static const double cornerSize = 16;

  /// The window state, which hides the edges while the window is
  /// maximized, in full-screen mode or decorated by the system.
  final ValueListenable<Oito2WindowState> state;

  /// Starts the resizes.
  final Oito2WindowResizer resizer;

  /// The content the edges surround.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The edges are physical sides of the window, so the stack lays them
    // out left to right in every text direction.
    return Stack(
      textDirection: TextDirection.ltr,
      fit: StackFit.passthrough,
      children: [
        child,
        ValueListenableBuilder<Oito2WindowState>(
          valueListenable: state,
          builder: (context, state, _) {
            if (state.isMaximized ||
                state.isFullScreen ||
                state.isServerDecorated) {
              return const SizedBox.shrink();
            }
            return ExcludeSemantics(
              child: Stack(
                textDirection: TextDirection.ltr,
                children: _bands(),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Returns the positioned bands of the four sides and the two arms of
  /// each corner.
  List<Widget> _bands() {
    const e = edgeWidth;
    const c = cornerSize;
    return [
      _band(Oito2WindowEdge.top, left: c, right: c, top: 0, height: e),
      _band(Oito2WindowEdge.bottom, left: c, right: c, bottom: 0, height: e),
      _band(Oito2WindowEdge.left, left: 0, top: c, bottom: c, width: e),
      _band(Oito2WindowEdge.right, right: 0, top: c, bottom: c, width: e),
      _band(Oito2WindowEdge.topLeft, left: 0, top: 0, width: c, height: e),
      _band(Oito2WindowEdge.topLeft, left: 0, top: 0, width: e, height: c),
      _band(Oito2WindowEdge.topRight, right: 0, top: 0, width: c, height: e),
      _band(Oito2WindowEdge.topRight, right: 0, top: 0, width: e, height: c),
      _band(
        Oito2WindowEdge.bottomLeft,
        left: 0,
        bottom: 0,
        width: c,
        height: e,
      ),
      _band(
        Oito2WindowEdge.bottomLeft,
        left: 0,
        bottom: 0,
        width: e,
        height: c,
      ),
      _band(
        Oito2WindowEdge.bottomRight,
        right: 0,
        bottom: 0,
        width: c,
        height: e,
      ),
      _band(
        Oito2WindowEdge.bottomRight,
        right: 0,
        bottom: 0,
        width: e,
        height: c,
      ),
    ];
  }

  /// Returns a band at the given position that shows the cursor of [edge]
  /// and starts resizing from [edge] when dragged.
  Widget _band(
    Oito2WindowEdge edge, {
    double? left,
    double? top,
    double? right,
    double? bottom,
    double? width,
    double? height,
  }) {
    return Positioned(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      width: width,
      height: height,
      child: MouseRegion(
        cursor: _cursors[edge]!,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onPanStart: (_) => resizer.startResize(edge),
        ),
      ),
    );
  }

  /// The resize cursor of each edge.
  static const Map<Oito2WindowEdge, MouseCursor> _cursors = {
    Oito2WindowEdge.top: SystemMouseCursors.resizeUp,
    Oito2WindowEdge.bottom: SystemMouseCursors.resizeDown,
    Oito2WindowEdge.left: SystemMouseCursors.resizeLeft,
    Oito2WindowEdge.right: SystemMouseCursors.resizeRight,
    Oito2WindowEdge.topLeft: SystemMouseCursors.resizeUpLeft,
    Oito2WindowEdge.topRight: SystemMouseCursors.resizeUpRight,
    Oito2WindowEdge.bottomLeft: SystemMouseCursors.resizeDownLeft,
    Oito2WindowEdge.bottomRight: SystemMouseCursors.resizeDownRight,
  };
}
