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

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/oito2_localizations.dart';
import 'resize_handle.dart';
import 'widget_helpers.dart';

/// The side of an [Oito2PanedView] its pane is placed on.
enum Oito2PaneSide {
  /// The start side: left in left-to-right text, right otherwise.
  start,

  /// The end side: right in left-to-right text, left otherwise.
  end,

  /// The top.
  top,

  /// The bottom.
  bottom;

  /// Whether the pane and the page are stacked vertically.
  bool get isVertical => this == top || this == bottom;
}

/// Splits its area between a [pane] and a [page], separated by a divider.
///
/// When [resizable], the divider can be dragged with the pointer or moved
/// with the arrow keys once focused, and it is exposed to assistive
/// technologies as an adjustable control. The pane never shrinks below
/// [minPaneSize] and never leaves less than [minPageSize] for the page.
///
/// The pane hides while [collapsed], with an animation, and the page takes
/// the whole area; the pane keeps its state and its size for when it
/// shows again. When [onCollapsedChanged] is set, the user can collapse
/// the pane too: by dragging the divider past half of [minPaneSize], by
/// shrinking it below [minPaneSize] with the arrow keys, or with a double
/// click, Enter or Space on the divider, which also expand it again, as
/// does dragging it back out or growing it with the arrow keys. The view
/// then reports the new state, and the app passes it back as [collapsed].
class Oito2PanedView extends StatefulWidget {
  /// Creates a paned view.
  ///
  /// Throws an [AssertionError] in debug mode when the view is laid out
  /// with an unbounded extent along the split: an unbounded width for a
  /// pane at the start or end, or an unbounded height for one at the top
  /// or bottom.
  const Oito2PanedView({
    super.key,
    required this.pane,
    required this.page,
    this.paneSide = Oito2PaneSide.start,
    this.initialPaneSize = 280,
    this.minPaneSize = 180,
    this.minPageSize = 320,
    this.resizable = true,
    this.onPaneSizeChanged,
    this.keyboardStep = 16,
    this.resizeLabel,
    this.collapsed = false,
    this.onCollapsedChanged,
  });

  /// The side widget, such as a list.
  final Widget pane;

  /// The main widget.
  final Widget page;

  /// Which side the pane is on.
  final Oito2PaneSide paneSide;

  /// The initial pane width (or height, when stacked vertically).
  final double initialPaneSize;

  /// The smallest pane size.
  final double minPaneSize;

  /// The smallest size left for the page.
  final double minPageSize;

  /// Whether the divider can be moved.
  final bool resizable;

  /// Called with the new pane size while it is resized.
  final ValueChanged<double>? onPaneSizeChanged;

  /// How far one arrow key press moves the divider.
  final double keyboardStep;

  /// The accessibility label of the divider; defaults to
  /// [Oito2Localizations.resizePane].
  final String? resizeLabel;

  /// Whether the pane is hidden.
  final bool collapsed;

  /// Called with the requested state when the user collapses or expands
  /// the pane from the divider; the divider can't do either when null.
  final ValueChanged<bool>? onCollapsedChanged;

  @override
  State<Oito2PanedView> createState() => _Oito2PanedViewState();
}

class _Oito2PanedViewState extends State<Oito2PanedView>
    with SingleTickerProviderStateMixin {
  late double _size = widget.initialPaneSize;
  double _available = 0;

  /// The size the divider was dragged to, before the limits, while a drag
  /// or a key press is in progress.
  double? _dragSize;

  /// The state last asked of [Oito2PanedView.onCollapsedChanged] during
  /// the current drag, until the widget brings the answer.
  bool? _requested;

  /// Whether the pane is collapsed, or was just asked to be.
  bool get _collapsed => _requested ?? widget.collapsed;

  /// How much of the pane shows: 1 when expanded, 0 when collapsed.
  late final AnimationController _shown = AnimationController(
    vsync: this,
    value: widget.collapsed ? 0 : 1,
  );

  @override
  void didUpdateWidget(Oito2PanedView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _requested = null;
    if (widget.collapsed != oldWidget.collapsed) {
      _shown.duration = motionDuration(
        context,
        const Duration(milliseconds: 200),
      );
      unawaited(
        widget.collapsed
            ? _shown.animateTo(0, curve: Curves.easeOutCubic)
            : _shown.animateTo(1, curve: Curves.easeOutCubic),
      );
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  /// Asks to collapse or expand the pane, when the view allows it.
  void _setCollapsed(bool collapsed) {
    final onCollapsedChanged = widget.onCollapsedChanged;
    if (onCollapsedChanged == null || collapsed == _collapsed) return;
    _requested = collapsed;
    onCollapsedChanged(collapsed);
  }

  /// Moves the divider by [growth] along the pane: collapses the pane once
  /// it is dragged past half of its minimum size, and expands it once it
  /// is dragged back out that far.
  void _move(double growth) {
    final dragged = (_dragSize ?? (_collapsed ? 0 : _clamp(_size))) + growth;
    _dragSize = dragged;
    if (widget.onCollapsedChanged != null) {
      final threshold = widget.minPaneSize / 2;
      if (_collapsed) {
        if (dragged < threshold) return;
        _resize(dragged);
        _setCollapsed(false);
        return;
      }
      if (dragged < threshold) {
        _setCollapsed(true);
        return;
      }
    }
    if (!_collapsed) _resize(dragged);
  }

  /// Grows the pane by one keyboard step, expanding it first when it is
  /// collapsed.
  void _increase() {
    if (_collapsed) {
      _setCollapsed(false);
    } else {
      _resize(_clamp(_size) + widget.keyboardStep);
    }
  }

  /// Shrinks the pane by one keyboard step, collapsing it when it is
  /// already at its minimum size.
  void _decrease() {
    if (_collapsed) return;
    if (widget.onCollapsedChanged != null &&
        _clamp(_size) <= widget.minPaneSize) {
      _setCollapsed(true);
    } else {
      _resize(_clamp(_size) - widget.keyboardStep);
    }
  }

  /// Clamps [value] between the minimum pane size and the space left
  /// after the minimum page size.
  double _clamp(double value) {
    final max = math.max(widget.minPaneSize, _available - widget.minPageSize);
    return value.clamp(widget.minPaneSize, max).toDouble();
  }

  /// Sets the pane size to [value] within the limits; callers start from
  /// the clamped size, so a pane wider than the window allows moves on
  /// the first step.
  void _resize(double value) {
    final next = _clamp(value);
    if (next == _size) return;
    setState(() => _size = next);
    widget.onPaneSizeChanged?.call(next);
  }

  /// Whether growing the pane means moving the divider toward the
  /// positive axis direction (right or down).
  bool _growsForward(TextDirection direction) => switch (widget.paneSide) {
    Oito2PaneSide.top => true,
    Oito2PaneSide.bottom => false,
    Oito2PaneSide.start => direction == TextDirection.ltr,
    Oito2PaneSide.end => direction == TextDirection.rtl,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final vertical = widget.paneSide.isVertical;
    final direction = Directionality.of(context);
    final forward = _growsForward(direction);

    return AnimatedBuilder(
      animation: _shown,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          _available = vertical ? constraints.maxHeight : constraints.maxWidth;
          assert(
            _available.isFinite,
            'Oito2PanedView was given an unbounded '
            '${vertical ? 'height' : 'width'}. Place it where its extent '
            'along the split is bounded, such as in an Expanded or a SizedBox.',
          );
          final fullSize = _clamp(_size);
          final shown = _shown.value;
          final size = fullSize * shown;
          final hidden = shown == 0;

          final line = hidden ? 0.0 : 1.0;
          final divider = Container(
            width: vertical ? null : line,
            height: vertical ? line : null,
            color: scheme.outlineVariant,
          );

          final step = widget.keyboardStep;
          final collapsible = widget.onCollapsedChanged != null;
          final collapsed = widget.collapsed;
          final atMinimum = fullSize <= widget.minPaneSize;
          final handle = ResizeHandle(
            axis: vertical ? Axis.vertical : Axis.horizontal,
            keyboardStep: step,
            onMove: (delta) => _move(forward ? delta : -delta),
            onMoveEnd: () {
              _dragSize = null;
              _requested = null;
            },
            onKey: (event) {
              final key = event.logicalKey;
              final positive = vertical
                  ? LogicalKeyboardKey.arrowDown
                  : LogicalKeyboardKey.arrowRight;
              final negative = vertical
                  ? LogicalKeyboardKey.arrowUp
                  : LogicalKeyboardKey.arrowLeft;
              if (key != positive && key != negative) {
                return KeyEventResult.ignored;
              }
              (key == positive) == forward ? _increase() : _decrease();
              return KeyEventResult.handled;
            },
            onToggle: collapsible ? () => _setCollapsed(!collapsed) : null,
            semanticLabel:
                widget.resizeLabel ?? Oito2Localizations.of(context).resizePane,
            value: collapsed ? '0' : '${fullSize.round()}',
            increasedValue: collapsed
                ? '${fullSize.round()}'
                : '${_clamp(fullSize + step).round()}',
            decreasedValue: collapsed || (collapsible && atMinimum)
                ? '0'
                : '${_clamp(fullSize - step).round()}',
            onIncrease: _increase,
            onDecrease: _decrease,
          );

          // While the pane animates, it keeps its full size and is clipped
          // on the side of the divider; once collapsed it stays in the tree,
          // hidden and with its animations paused, so it keeps its state.
          final pane = SizedBox(
            width: vertical ? null : size,
            height: vertical ? size : null,
            child: ClipRect(
              child: OverflowBox(
                alignment: forward ? Alignment.topLeft : Alignment.bottomRight,
                minWidth: vertical ? null : fullSize,
                maxWidth: vertical ? null : fullSize,
                minHeight: vertical ? fullSize : null,
                maxHeight: vertical ? fullSize : null,
                child: Offstage(
                  offstage: hidden,
                  child: TickerMode(enabled: !hidden, child: widget.pane),
                ),
              ),
            ),
          );
          final page = Expanded(child: widget.page);
          final paneFirst =
              widget.paneSide == Oito2PaneSide.start ||
              widget.paneSide == Oito2PaneSide.top;
          final children = paneFirst ? [pane, page] : [page, pane];
          // The handle is centered on the 1-pixel divider and overlaps half of
          // each neighbour, so the drag area is wider than the line without
          // shifting the layout. The divider sits after the pane when the
          // pane is on the left or top, and before it otherwise.
          // When the pane doesn't fit, the content keeps the pane's size
          // and the divider stays within it.
          final width = math.max(_available, size + line);
          final dividerStart = forward ? size : width - size - line;
          final extent = ResizeHandle.extentOf(context);
          // A collapsed pane leaves the handle at the edge, inside the view.
          final handleStart = (dividerStart + 0.5 - extent / 2)
              .clamp(0, math.max(0, width - extent))
              .toDouble();
          final content = Stack(
            children: [
              Flex(
                direction: vertical ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [children[0], divider, children[1]],
              ),
              if (widget.resizable && (!collapsed || collapsible))
                Positioned(
                  left: vertical ? 0 : handleStart,
                  top: vertical ? handleStart : 0,
                  right: vertical ? 0 : null,
                  bottom: vertical ? null : 0,
                  child: handle,
                ),
            ],
          );
          // A pane wider than the space keeps its minimum size and the end is
          // clipped, instead of overflowing.
          final needed = size + line;
          if (needed <= _available) return content;
          return ClipRect(
            child: OverflowBox(
              alignment: AlignmentDirectional.topStart,
              minWidth: vertical ? null : needed,
              maxWidth: vertical ? null : needed,
              minHeight: vertical ? needed : null,
              maxHeight: vertical ? needed : null,
              child: content,
            ),
          );
        },
      ),
    );
  }
}
