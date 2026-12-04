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

import '../theme/extensions/shape_theme.dart';

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/oito2_localizations.dart';
import '../tokens/geometry.dart';
import 'widget_helpers.dart';

/// Draws a 2-pixel ring in the text-safe primary tone around [child]
/// while a widget inside it has keyboard focus.
///
/// The ring shows only in keyboard navigation mode, not after pointer
/// clicks, and doesn't affect layout.
class Oito2FocusBorder extends StatefulWidget {
  /// Creates a focus border.
  const Oito2FocusBorder({
    super.key,
    required this.child,
    this.borderRadius,
    this.focused,
  });

  /// The content the ring surrounds.
  final Widget child;

  /// The ring corner radius; defaults to the `s` radius of
  /// [Oito2ShapeTheme].
  final BorderRadius? borderRadius;

  /// Forces the ring on or off; null follows keyboard focus and the
  /// highlight mode.
  final bool? focused;

  @override
  State<Oito2FocusBorder> createState() => _Oito2FocusBorderState();
}

class _Oito2FocusBorderState extends State<Oito2FocusBorder> {
  bool _hasFocus = false;
  late FocusHighlightMode _mode = FocusManager.instance.highlightMode;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onMode);
    super.dispose();
  }

  /// Tracks the highlight mode; only a border that could show, with the
  /// focus inside, rebuilds when it changes.
  void _onMode(FocusHighlightMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    if (_hasFocus && widget.focused == null) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final show =
        widget.focused ??
        (_hasFocus && _mode == FocusHighlightMode.traditional);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (value) => setState(() => _hasFocus = value),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius ?? Oito2ShapeTheme.of(context).sAll,
          border: show
              ? Border.all(
                  color: semanticColorsOf(context).primaryText,
                  width: Oito2Sizes.focusBorderWidth,
                  strokeAlign: BorderSide.strokeAlignOutside,
                )
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Keeps arrow-key focus navigation inside [child]: at the edges of the
/// group the arrow keys stop instead of moving focus out of it.
///
/// Useful for grids and toolbars navigated with the arrow keys, so the
/// keyboard user doesn't fall out of the group by accident. Tab and
/// Shift+Tab still move to the widgets around the group.
class Oito2EdgeFocusInterceptor extends StatefulWidget {
  /// Creates an edge focus interceptor.
  const Oito2EdgeFocusInterceptor({super.key, required this.child});

  /// The group of focusable widgets.
  final Widget child;

  @override
  State<Oito2EdgeFocusInterceptor> createState() =>
      _Oito2EdgeFocusInterceptorState();
}

class _Oito2EdgeFocusInterceptorState extends State<Oito2EdgeFocusInterceptor> {
  final _scope = FocusScopeNode(
    debugLabel: 'Oito2EdgeFocusInterceptor',
    traversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
    directionalTraversalEdgeBehavior: TraversalEdgeBehavior.stop,
  );

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(node: _scope, child: widget.child);
  }
}

/// Fades a soft shadow in at the start and end edges of a scrollable
/// [child] while there is more content beyond them.
///
/// Works with any scroll view below it; no controller is needed. With
/// [pointerScrolling], a horizontal scroll view also scrolls with the
/// vertical mouse wheel and with mouse drags, which Flutter leaves to
/// Shift+wheel and touch by default.
class Oito2ScrollViewUndershoot extends StatefulWidget {
  /// Creates a scroll undershoot.
  const Oito2ScrollViewUndershoot({
    super.key,
    required this.child,
    this.start = true,
    this.end = true,
    this.extent = Oito2Spacing.md,
    this.pointerScrolling = true,
  });

  /// The scroll view.
  final Widget child;

  /// Whether the shadow at the start edge is shown.
  final bool start;

  /// Whether the shadow at the end edge is shown.
  final bool end;

  /// The depth of the shadows, in logical pixels.
  final double extent;

  /// Whether a horizontal scroll view below scrolls with the vertical
  /// mouse wheel and with mouse drags.
  final bool pointerScrolling;

  @override
  State<Oito2ScrollViewUndershoot> createState() =>
      _Oito2ScrollViewUndershootState();
}

class _Oito2ScrollViewUndershootState extends State<Oito2ScrollViewUndershoot> {
  bool _before = false;
  bool _after = false;
  AxisDirection _direction = AxisDirection.down;

  /// The position of the direct scroll view, read from its notifications.
  ScrollPosition? _position;

  Axis get _axis => axisDirectionToAxis(_direction);

  /// Records which ends of the scroll have content beyond them and the
  /// direction the content runs in, rebuilding when either changes.
  /// Returns false so the notification keeps bubbling.
  ///
  /// A scroll view can notify while it lays out, such as when it settles
  /// back after its content shrank; the rebuild then waits for the end of
  /// the frame.
  bool _onMetrics(ScrollMetrics metrics) {
    final before = metrics.extentBefore > 0;
    final after = metrics.extentAfter > 0;
    final direction = metrics.axisDirection;
    if (before == _before && after == _after && direction == _direction) {
      return false;
    }
    void update() {
      if (!mounted) return;
      setState(() {
        _before = before;
        _after = after;
        _direction = direction;
      });
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => update());
    } else {
      update();
    }
    return false;
  }

  /// Remembers the position of the scroll view that notified from
  /// [context], then records its [metrics]. Returns false so the
  /// notification keeps bubbling.
  bool _onNotification(BuildContext? context, ScrollMetrics metrics) {
    if (context != null) _position = Scrollable.maybeOf(context)?.position;
    return _onMetrics(metrics);
  }

  /// Scrolls a horizontal scroll view by the vertical part of a mouse
  /// wheel event that the scroll view itself doesn't take.
  void _onPointerSignal(PointerSignalEvent event) {
    final position = _position;
    if (!widget.pointerScrolling ||
        event is! PointerScrollEvent ||
        position == null ||
        _axis != Axis.horizontal) {
      return;
    }
    final delta = event.scrollDelta;
    if (delta.dy == 0 || delta.dx.abs() >= delta.dy.abs()) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => position.pointerScroll(delta.dy),
    );
  }

  /// Whether the scroll's leading end, where [_before] counts, lies at the
  /// painted end edge (bottom, or the reading end) instead of the start
  /// edge, as in reversed scroll views.
  bool get _leadingAtEnd {
    if (_axis == Axis.vertical) return _direction == AxisDirection.up;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // A right-running scroll leads at the left, which is the start edge in
    // left-to-right text.
    return (_direction == AxisDirection.right) == rtl;
  }

  /// Builds the shadow along the start edge when [atStart], or along the
  /// end edge.
  Widget _shadow(bool atStart) {
    final color = Theme.of(context).colorScheme.shadow;
    final vertical = _axis == Axis.vertical;
    final visible = atStart == !_leadingAtEnd ? _before : _after;
    final begin = vertical
        ? (atStart ? Alignment.topCenter : Alignment.bottomCenter)
        : (atStart
                  ? AlignmentDirectional.centerStart
                  : AlignmentDirectional.centerEnd)
              .resolve(Directionality.of(context));
    final shadow = IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: motionDuration(context, const Duration(milliseconds: 150)),
        child: Container(
          width: vertical ? null : widget.extent,
          height: vertical ? widget.extent : null,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: begin,
              end: Alignment(-begin.x, -begin.y),
              colors: [
                color.withValues(alpha: 0.12),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
    if (vertical) {
      return Positioned(
        left: 0,
        right: 0,
        top: atStart ? 0 : null,
        bottom: atStart ? null : 0,
        child: shadow,
      );
    }
    return PositionedDirectional(
      top: 0,
      bottom: 0,
      start: atStart ? 0 : null,
      end: atStart ? null : 0,
      child: shadow,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ambient = ScrollConfiguration.of(context);
    final mouseDrags = widget.pointerScrolling && _axis == Axis.horizontal;
    // Only the direct scroll view counts, not scroll views nested in it.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) =>
          notification.depth == 0 &&
          _onNotification(notification.context, notification.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) =>
            notification.depth == 0 &&
            _onNotification(notification.context, notification.metrics),
        child: Stack(
          children: [
            Listener(
              onPointerSignal: _onPointerSignal,
              // The configuration stays in the tree either way, so turning
              // mouse drags on keeps the scroll view and its position.
              child: ScrollConfiguration(
                behavior: mouseDrags
                    ? ambient.copyWith(
                        dragDevices: {
                          ...ambient.dragDevices,
                          PointerDeviceKind.mouse,
                        },
                      )
                    : ambient,
                child: widget.child,
              ),
            ),
            if (widget.start) _shadow(true),
            if (widget.end) _shadow(false),
          ],
        ),
      ),
    );
  }
}

/// The corner cut off by [Oito2DiagonalClip].
enum Oito2DiagonalCorner {
  /// The top-left corner.
  topLeft,

  /// The top-right corner.
  topRight,

  /// The bottom-left corner.
  bottomLeft,

  /// The bottom-right corner.
  bottomRight,
}

/// Clips [child] along a diagonal, keeping the triangle on the side of
/// [corner]. Combine two of them to split an area diagonally, for example
/// to preview light and dark themes in one swatch.
class Oito2DiagonalClip extends StatelessWidget {
  /// Creates a diagonal clip.
  const Oito2DiagonalClip({
    super.key,
    required this.corner,
    required this.child,
  });

  /// The corner whose triangle is kept.
  final Oito2DiagonalCorner corner;

  /// The clipped content.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ClipPath(clipper: _DiagonalClipper(corner), child: child);
}

/// Clips to the triangle of [corner] cut by the diagonal between its two
/// neighboring corners.
class _DiagonalClipper extends CustomClipper<Path> {
  const _DiagonalClipper(this.corner);

  final Oito2DiagonalCorner corner;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final points = switch (corner) {
      Oito2DiagonalCorner.topLeft => [Offset.zero, Offset(w, 0), Offset(0, h)],
      Oito2DiagonalCorner.topRight => [Offset.zero, Offset(w, 0), Offset(w, h)],
      Oito2DiagonalCorner.bottomLeft => [
        Offset.zero,
        Offset(w, h),
        Offset(0, h),
      ],
      Oito2DiagonalCorner.bottomRight => [
        Offset(w, 0),
        Offset(w, h),
        Offset(0, h),
      ],
    };
    return Path()..addPolygon(points, true);
  }

  @override
  bool shouldReclip(_DiagonalClipper oldClipper) => oldClipper.corner != corner;
}

/// A widget the user can move inside a [Stack], with the pointer or, once
/// focused, with the arrow keys.
///
/// It must be a direct child of a [Stack]. The position is relative to
/// the stack's top-left corner. With [boundedByStack], the default, moves
/// stop at the stack's edges, so the widget stays inside it.
class Oito2Draggable extends StatefulWidget {
  /// Creates a draggable widget.
  const Oito2Draggable({
    super.key,
    required this.child,
    this.initialPosition = Offset.zero,
    this.onDragStart,
    this.onDragEnd,
    this.onMoved,
    this.keyboardStep = 8,
    this.semanticLabel,
    this.boundedByStack = true,
  });

  /// The content that moves.
  final Widget child;

  /// The initial offset from the stack's top-left corner; later changes
  /// are ignored.
  final Offset initialPosition;

  /// Called when a pointer drag starts.
  final VoidCallback? onDragStart;

  /// Called when a pointer drag ends.
  final VoidCallback? onDragEnd;

  /// Called with each new position, after a pointer or keyboard move.
  final ValueChanged<Offset>? onMoved;

  /// How far one arrow key press, or one accessibility move action, moves
  /// the widget, in logical pixels.
  final double keyboardStep;

  /// The name assistive technologies read for the widget, which they also
  /// tell can be moved with the arrow keys or the move actions.
  final String? semanticLabel;

  /// Whether moves keep the widget inside the [Stack]; when false, it can
  /// be moved past the stack's edges.
  final bool boundedByStack;

  @override
  State<Oito2Draggable> createState() => _Oito2DraggableState();
}

class _Oito2DraggableState extends State<Oito2Draggable> {
  late Offset _position = widget.initialPosition;
  bool _dragging = false;

  /// Shifts the position by [delta], within the stack with
  /// [Oito2Draggable.boundedByStack], and reports it when it changed.
  void _move(Offset delta) {
    final next = _bound(_position + delta);
    if (next == _position) return;
    setState(() => _position = next);
    widget.onMoved?.call(_position);
  }

  /// Returns [position] limited so the widget stays inside the stack, or
  /// [position] itself without [Oito2Draggable.boundedByStack] or before
  /// the first layout.
  Offset _bound(Offset position) {
    if (!widget.boundedByStack) return position;
    final box = context.findRenderObject();
    final stack = box?.parent;
    if (box is! RenderBox ||
        stack is! RenderBox ||
        !box.hasSize ||
        !stack.hasSize) {
      return position;
    }
    final maxX = math.max(0.0, stack.size.width - box.size.width);
    final maxY = math.max(0.0, stack.size.height - box.size.height);
    return Offset(position.dx.clamp(0.0, maxX), position.dy.clamp(0.0, maxY));
  }

  /// Moves the widget by [Oito2Draggable.keyboardStep] along the arrow key
  /// pressed.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final step = widget.keyboardStep;
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => Offset(0, -step),
      LogicalKeyboardKey.arrowDown => Offset(0, step),
      LogicalKeyboardKey.arrowLeft => Offset(-step, 0),
      LogicalKeyboardKey.arrowRight => Offset(step, 0),
      _ => null,
    };
    if (delta == null) return KeyEventResult.ignored;
    _move(delta);
    return KeyEventResult.handled;
  }

  /// Ends a pointer drag in progress and reports it.
  void _endDrag() {
    if (!_dragging) return;
    setState(() => _dragging = false);
    widget.onDragEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Oito2Localizations.of(context);
    final step = widget.keyboardStep;
    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: Oito2FocusBorder(
        child: Focus(
          onKeyEvent: _onKey,
          child: Semantics(
            container: true,
            label: widget.semanticLabel,
            hint: strings.moveWithArrowKeys,
            customSemanticsActions: {
              CustomSemanticsAction(label: strings.moveUp): () =>
                  _move(Offset(0, -step)),
              CustomSemanticsAction(label: strings.moveDown): () =>
                  _move(Offset(0, step)),
              CustomSemanticsAction(label: strings.moveLeft): () =>
                  _move(Offset(-step, 0)),
              CustomSemanticsAction(label: strings.moveRight): () =>
                  _move(Offset(step, 0)),
            },
            child: GestureDetector(
              onPanStart: (_) {
                setState(() => _dragging = true);
                widget.onDragStart?.call();
              },
              onPanUpdate: (details) => _move(details.delta),
              // A pointer cancelled mid-drag also ends here.
              onPanEnd: (_) => _endDrag(),
              child: Stack(
                children: [
                  widget.child,
                  // Lies over the content, so the grab cursor replaces
                  // the cursor of the content while pointer events still
                  // reach it.
                  Positioned.fill(
                    child: MouseRegion(
                      opaque: false,
                      hitTestBehavior: HitTestBehavior.translucent,
                      cursor: _dragging
                          ? SystemMouseCursors.grabbing
                          : SystemMouseCursors.grab,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
