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

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/oito2_localizations.dart';
import '../theme/extensions/spacing_theme.dart';
import '../tokens/geometry.dart';
import 'utilities.dart';
import 'widget_helpers.dart';

/// How an [Oito2ChoiceChipBar] lays out chips that don't fit.
enum Oito2ChoiceChipBarStyle {
  /// One scrollable row with arrow buttons at the edges that overflow.
  row,

  /// Several rows that wrap.
  wrap,
}

/// A bar of choices for picking one or more filters, drawn as connected
/// segments: each row of choices sits in one outline with the `full`
/// radius of [Oito2ShapeTheme], with a divider between neighbors, like a
/// [SegmentedButton].
///
/// A selected choice shows the secondary container fill and, with
/// [showCheckmark], a check mark before its label. The segments are as
/// tall as the buttons; where the theme pads tap targets, each segment
/// takes touches across [Oito2Sizes.minTouchTarget] pixels around its
/// outline.
///
/// In the [Oito2ChoiceChipBarStyle.row] style the segments scroll
/// horizontally, and arrow buttons and a soft edge shadow appear only on
/// the sides with hidden segments. In the [Oito2ChoiceChipBarStyle.wrap]
/// style the segments wrap over several rows, each with its own outline.
class Oito2ChoiceChipBar extends StatefulWidget {
  /// Creates a choice chip bar.
  ///
  /// Throws an [AssertionError] in debug builds when [labels] and
  /// [isSelected] differ in length.
  const Oito2ChoiceChipBar({
    super.key,
    required this.labels,
    required this.isSelected,
    required this.onSelected,
    this.style = Oito2ChoiceChipBarStyle.row,
    this.spacing,
    this.scrollStep = 200,
    this.previousLabel,
    this.nextLabel,
    this.showCheckmark = true,
  }) : assert(labels.length == isSelected.length);

  /// The choice labels, usually [Text]s.
  final List<Widget> labels;

  /// Whether each choice is selected, in the order of [labels].
  final List<bool> isSelected;

  /// Called with the index of the activated choice; null disables the
  /// bar.
  final ValueChanged<int>? onSelected;

  /// How choices that don't fit are laid out.
  final Oito2ChoiceChipBarStyle style;

  /// The space between rows in the wrap style; the `sm` step of
  /// [Oito2SpacingTheme] when null.
  final double? spacing;

  /// The distance, in logical pixels, one arrow button press scrolls.
  final double scrollStep;

  /// The tooltip and accessibility label of the backward arrow; defaults
  /// to [Oito2Localizations.scrollBack].
  final String? previousLabel;

  /// The tooltip and accessibility label of the forward arrow; defaults
  /// to [Oito2Localizations.scrollForward].
  final String? nextLabel;

  /// Whether a selected choice shows a check mark; without it only the
  /// fill marks the selection.
  final bool showCheckmark;

  @override
  State<Oito2ChoiceChipBar> createState() => _Oito2ChoiceChipBarState();
}

/// Tracks which edges of the [Oito2ChoiceChipBar] row hide segments, to
/// show the matching arrow buttons.
class _Oito2ChoiceChipBarState extends State<Oito2ChoiceChipBar> {
  final _controller = ScrollController();
  bool _canGoBack = false;
  bool _canGoForward = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_update);
    // The first layout gives the row its extent; later changes arrive as
    // scroll metrics notifications.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _update();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Recomputes whether segments are hidden before or after the visible
  /// part and rebuilds when that changes.
  void _update() {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    final back = position.pixels > position.minScrollExtent;
    final forward = position.pixels < position.maxScrollExtent;
    if (back != _canGoBack || forward != _canGoForward) {
      setState(() {
        _canGoBack = back;
        _canGoForward = forward;
      });
    }
  }

  /// Scrolls the row by [delta], within its extent, animating unless
  /// animations are disabled.
  void _scrollBy(double delta) {
    final position = _controller.position;
    final target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final duration = motionDuration(context, const Duration(milliseconds: 200));
    duration == Duration.zero
        ? _controller.jumpTo(target)
        : _controller.animateTo(
            target,
            duration: duration,
            curve: Curves.easeOut,
          );
  }

  /// Builds the connected segments, one per label, wrapping over rows
  /// when [wrap].
  Widget _segments(BuildContext context, {required bool wrap}) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.onSelected != null;
    final band = controlHeightOf(context);
    return _SegmentRows(
      wrap: wrap,
      runSpacing: widget.spacing ?? Oito2SpacingTheme.of(context).sm,
      bandHeight: band,
      slotHeight: padsTapTargets(context)
          ? math.max(band, Oito2Sizes.minTouchTarget)
          : band,
      radius: Oito2ShapeTheme.of(context).full,
      outlineColor: enabled
          ? scheme.outline
          : scheme.onSurface.withValues(alpha: 0.12),
      textDirection: Directionality.of(context),
      children: [
        for (var i = 0; i < widget.labels.length; i++)
          _ChipSegment(
            label: widget.labels[i],
            selected: widget.isSelected[i],
            showCheckmark: widget.showCheckmark,
            onTap: enabled ? () => widget.onSelected!(i) : null,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.style == Oito2ChoiceChipBarStyle.wrap) {
      return _segments(context, wrap: true);
    }
    Widget arrow(bool forward) => IconButton(
      tooltip: forward
          ? widget.nextLabel ?? Oito2Localizations.of(context).scrollForward
          : widget.previousLabel ?? Oito2Localizations.of(context).scrollBack,
      onPressed: () =>
          _scrollBy(forward ? widget.scrollStep : -widget.scrollStep),
      icon: Icon(directionalChevron(context, forward: forward)),
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        _update();
        return false;
      },
      child: Row(
        children: [
          if (_canGoBack) arrow(false),
          Expanded(
            child: Oito2ScrollViewUndershoot(
              child: SingleChildScrollView(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                child: _segments(context, wrap: false),
              ),
            ),
          ),
          if (_canGoForward) arrow(true),
        ],
      ),
    );
  }
}

/// One segment of an [Oito2ChoiceChipBar]: [label], after a check mark
/// when [selected] and [showCheckmark], on the secondary container fill
/// when [selected]. A null [onTap] disables it.
class _ChipSegment extends StatelessWidget {
  const _ChipSegment({
    required this.label,
    required this.selected,
    required this.showCheckmark,
    required this.onTap,
  });

  final Widget label;
  final bool selected;
  final bool showCheckmark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = onTap != null;
    final foreground = !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : selected
        ? scheme.onSecondaryContainer
        : scheme.onSurface;
    final spacing = Oito2SpacingTheme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected
            ? (enabled
                  ? scheme.secondaryContainer
                  : scheme.onSurface.withValues(alpha: 0.12))
            : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          mouseCursor: WidgetStateMouseCursor.clickable,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: spacing.xs,
              children: [
                if (selected && showCheckmark)
                  Icon(
                    LucideIcons.check,
                    size: Oito2Sizes.iconSize,
                    color: foreground,
                  ),
                DefaultTextStyle.merge(
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                  maxLines: 1,
                  child: label,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays [children] out in rows of connected segments: each segment as
/// tall as [slotHeight] and as wide as it wants, a new row of [runSpacing]
/// below when [wrap] and the next segment doesn't fit. Each row draws an
/// outline [bandHeight] tall, centered in the slot, with [radius] corners
/// in [outlineColor] and a divider between neighbors, and clips its
/// segments to it.
class _SegmentRows extends MultiChildRenderObjectWidget {
  const _SegmentRows({
    required this.wrap,
    required this.runSpacing,
    required this.bandHeight,
    required this.slotHeight,
    required this.radius,
    required this.outlineColor,
    required this.textDirection,
    super.children,
  });

  final bool wrap;
  final double runSpacing;
  final double bandHeight;
  final double slotHeight;
  final double radius;
  final Color outlineColor;
  final TextDirection textDirection;

  @override
  _RenderSegmentRows createRenderObject(BuildContext context) =>
      _RenderSegmentRows(
        wrap: wrap,
        runSpacing: runSpacing,
        bandHeight: bandHeight,
        slotHeight: slotHeight,
        radius: radius,
        outlineColor: outlineColor,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSegmentRows renderObject,
  ) {
    renderObject
      ..wrap = wrap
      ..runSpacing = runSpacing
      ..bandHeight = bandHeight
      ..slotHeight = slotHeight
      ..radius = radius
      ..outlineColor = outlineColor
      ..textDirection = textDirection;
  }
}

/// The parent data of a segment: its offset and the row it is on.
class _SegmentParentData extends ContainerBoxParentData<RenderBox> {
  int row = 0;
}

/// The render object of [_SegmentRows].
class _RenderSegmentRows extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SegmentParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SegmentParentData> {
  _RenderSegmentRows({
    required this._wrap,
    required this._runSpacing,
    required this._bandHeight,
    required this._slotHeight,
    required this._radius,
    required this._outlineColor,
    required this._textDirection,
  });

  bool get wrap => _wrap;
  bool _wrap;
  set wrap(bool value) {
    if (value == _wrap) return;
    _wrap = value;
    markNeedsLayout();
  }

  double get runSpacing => _runSpacing;
  double _runSpacing;
  set runSpacing(double value) {
    if (value == _runSpacing) return;
    _runSpacing = value;
    markNeedsLayout();
  }

  double get bandHeight => _bandHeight;
  double _bandHeight;
  set bandHeight(double value) {
    if (value == _bandHeight) return;
    _bandHeight = value;
    markNeedsPaint();
  }

  double get slotHeight => _slotHeight;
  double _slotHeight;
  set slotHeight(double value) {
    if (value == _slotHeight) return;
    _slotHeight = value;
    markNeedsLayout();
  }

  double get radius => _radius;
  double _radius;
  set radius(double value) {
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  Color get outlineColor => _outlineColor;
  Color _outlineColor;
  set outlineColor(Color value) {
    if (value == _outlineColor) return;
    _outlineColor = value;
    markNeedsPaint();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// The segments of each row, in reading order, from the last layout.
  List<List<RenderBox>> _rows = const [];

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SegmentParentData) {
      child.parentData = _SegmentParentData();
    }
  }

  /// The constraints of a segment: the slot height and any width up to
  /// [maxWidth].
  BoxConstraints _childConstraints(double maxWidth) => BoxConstraints(
    minHeight: slotHeight,
    maxHeight: slotHeight,
    maxWidth: maxWidth,
  );

  /// Splits the segments into rows that fit [maxWidth], given the width
  /// of each by [widthOf]. Returns the rows and the widest row's width.
  (List<List<RenderBox>>, double) _split(
    double maxWidth,
    double Function(RenderBox child) widthOf,
  ) {
    final rows = <List<RenderBox>>[];
    var current = <RenderBox>[];
    var x = 0.0;
    var widest = 0.0;
    var child = firstChild;
    while (child != null) {
      final width = widthOf(child);
      if (wrap && current.isNotEmpty && x + width > maxWidth) {
        rows.add(current);
        widest = math.max(widest, x);
        current = [];
        x = 0;
      }
      current.add(child);
      x += width;
      child = childAfter(child);
    }
    if (current.isNotEmpty) {
      rows.add(current);
      widest = math.max(widest, x);
    }
    return (rows, widest);
  }

  /// Returns the size of [rows] that are [widest] wide.
  Size _sizeOf(List<List<RenderBox>> rows, double widest) => Size(
    widest,
    rows.isEmpty
        ? 0
        : rows.length * slotHeight + (rows.length - 1) * runSpacing,
  );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final maxWidth = wrap ? constraints.maxWidth : double.infinity;
    final inner = _childConstraints(maxWidth);
    final (rows, widest) = _split(
      maxWidth,
      (child) => child.getDryLayout(inner).width,
    );
    return constraints.constrain(_sizeOf(rows, widest));
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var widest = 0.0;
    var child = firstChild;
    while (child != null) {
      widest = math.max(widest, child.getMinIntrinsicWidth(slotHeight));
      child = childAfter(child);
    }
    return wrap ? widest : computeMaxIntrinsicWidth(height);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var total = 0.0;
    var child = firstChild;
    while (child != null) {
      total += child.getMaxIntrinsicWidth(slotHeight);
      child = childAfter(child);
    }
    return total;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      firstChild == null ? 0 : slotHeight;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      firstChild == null ? 0 : slotHeight;

  @override
  void performLayout() {
    final maxWidth = wrap ? constraints.maxWidth : double.infinity;
    final inner = _childConstraints(maxWidth);
    var child = firstChild;
    while (child != null) {
      child.layout(inner, parentUsesSize: true);
      child = childAfter(child);
    }
    final (rows, widest) = _split(maxWidth, (child) => child.size.width);
    size = constraints.constrain(_sizeOf(rows, widest));
    final rtl = textDirection == TextDirection.rtl;
    for (final (index, row) in rows.indexed) {
      final top = index * (slotHeight + runSpacing);
      var x = 0.0;
      for (final segment in row) {
        final data = segment.parentData! as _SegmentParentData;
        data.row = index;
        data.offset = Offset(
          rtl ? size.width - x - segment.size.width : x,
          top,
        );
        x += segment.size.width;
      }
    }
    _rows = rows;
  }

  /// The outline of [row]: the band across its segments, centered in the
  /// slot height.
  RRect _outlineOf(List<RenderBox> row) {
    var left = double.infinity;
    var right = double.negativeInfinity;
    for (final segment in row) {
      final data = segment.parentData! as _SegmentParentData;
      left = math.min(left, data.offset.dx);
      right = math.max(right, data.offset.dx + segment.size.width);
    }
    final first = row.first.parentData! as _SegmentParentData;
    final top = first.offset.dy + (slotHeight - bandHeight) / 2;
    return RRect.fromLTRBR(
      left,
      top,
      right,
      top + bandHeight,
      Radius.circular(math.min(radius, bandHeight / 2)),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final line = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final row in _rows) {
      final outline = _outlineOf(row);
      context.pushClipRRect(
        needsCompositing,
        offset,
        outline.outerRect,
        outline,
        (context, offset) {
          for (final segment in row) {
            final data = segment.parentData! as _SegmentParentData;
            context.paintChild(segment, offset + data.offset);
          }
        },
      );
      final canvas = context.canvas;
      canvas.drawRRect(outline.shift(offset).deflate(0.5), line);
      // A divider on the reading-order end of every segment but the last.
      for (final segment in row.take(row.length - 1)) {
        final data = segment.parentData! as _SegmentParentData;
        final x = textDirection == TextDirection.rtl
            ? data.offset.dx
            : data.offset.dx + segment.size.width;
        canvas.drawLine(
          offset + Offset(x, outline.top),
          offset + Offset(x, outline.bottom),
          line,
        );
      }
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// How an [Oito2PageIndicator] spaces its dots.
enum Oito2PageIndicatorLayout {
  /// Always [Oito2PageIndicator.spacing] apart.
  fixed,

  /// Closer together as pages are added: the full spacing up to 5 pages,
  /// three quarters up to 10 and half beyond.
  stepped,

  /// The full spacing when it fits, otherwise as close as needed to fit
  /// the width, down to half the dot size.
  bounded,
}

/// Dots showing the current page of a carousel or a paged view.
///
/// The current page is a wider pill in the text-safe primary tone. Each
/// dot is a button when [onTap] is given. When the dots don't fit the
/// available width, the indicator shows "page / length" text instead.
class Oito2PageIndicator extends StatelessWidget {
  /// Creates a page indicator.
  ///
  /// Throws an [AssertionError] in debug builds when [page] is not
  /// between 0 and [length] - 1.
  const Oito2PageIndicator({
    super.key,
    required this.length,
    required this.page,
    this.onTap,
    this.dotSize = 8,
    this.spacing = Oito2Spacing.sm,
    this.layout = Oito2PageIndicatorLayout.fixed,
    this.pageLabel,
    this.minTargetSize = 24,
  }) : assert(page >= 0 && page < length),
       assert(minTargetSize >= 0);

  /// The number of pages.
  final int length;

  /// The current page, from 0.
  final int page;

  /// Called with the index of the activated dot; the dots are not
  /// interactive when null.
  final ValueChanged<int>? onTap;

  /// The diameter of the dots.
  final double dotSize;

  /// The space between dots; [layout] may reduce it.
  final double spacing;

  /// How the dots are spaced.
  final Oito2PageIndicatorLayout layout;

  /// Builds the accessibility label of a dot from its 1-based page number
  /// and the page count; defaults to [Oito2Localizations.pageOf].
  final String Function(int page, int length)? pageLabel;

  /// The smallest width and height of an interactive dot's target; the
  /// spacing between dots absorbs as much of it as it can.
  ///
  /// Defaults to 24 logical pixels. A smaller value, down to 0 for targets
  /// the size of the dots, suits an indicator whose pages another control,
  /// such as previous and next buttons, also reaches.
  final double minTargetSize;

  /// Moves to the page the arrow, Home or End key of [event] points at.
  KeyEventResult _onKey(BuildContext context, KeyEvent event) {
    final onTap = this.onTap;
    if (onTap == null || (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
      return KeyEventResult.ignored;
    }
    final (:back, :forward) = readingArrowsOf(context);
    final key = event.logicalKey;
    final int target;
    if (key == back) {
      target = page - 1;
    } else if (key == forward) {
      target = page + 1;
    } else if (key == LogicalKeyboardKey.home) {
      target = 0;
    } else if (key == LogicalKeyboardKey.end) {
      target = length - 1;
    } else {
      return KeyEventResult.ignored;
    }
    if (target >= 0 && target < length && target != page) onTap(target);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = semanticColorsOf(context).primaryText;
    final pageLabel = this.pageLabel ?? Oito2Localizations.of(context).pageOf;
    final interactive = onTap != null;
    final selectedWidth = dotSize * 3;
    // Interactive dots sit in boxes at least minTargetSize wide, which the
    // spacing between them absorbs as far as it can.
    double boxWidth(double width) =>
        interactive ? math.max(width, minTargetSize) : width;
    final boxes = boxWidth(selectedWidth) + (length - 1) * boxWidth(dotSize);
    final absorbed = boxWidth(dotSize) - dotSize;
    final gaps = math.max(1, length - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = switch (layout) {
          Oito2PageIndicatorLayout.fixed => this.spacing,
          Oito2PageIndicatorLayout.stepped =>
            length <= 5
                ? this.spacing
                : length <= 10
                ? this.spacing * 0.75
                : this.spacing * 0.5,
          Oito2PageIndicatorLayout.bounded => math.max(
            dotSize / 2,
            math.min(
              this.spacing,
              (constraints.maxWidth - boxes) / gaps + absorbed,
            ),
          ),
        };
        final gap = math.max(0.0, spacing - absorbed);
        if (constraints.maxWidth < boxes + (length - 1) * gap) {
          return Semantics(
            label: pageLabel(page + 1, length),
            excludeSemantics: true,
            child: Text(
              '${page + 1} / $length',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          );
        }
        Widget dots = Row(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            for (var i = 0; i < length; i++)
              Semantics(
                button: interactive,
                selected: i == page,
                label: pageLabel(i + 1, length),
                excludeSemantics: true,
                onTap: interactive ? () => onTap!(i) : null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: interactive ? () => onTap!(i) : null,
                  child: MouseRegion(
                    cursor: interactive
                        ? SystemMouseCursors.click
                        : SystemMouseCursors.basic,
                    child: Container(
                      width: boxWidth(i == page ? selectedWidth : dotSize),
                      height: math.max(minTargetSize, dotSize),
                      alignment: Alignment.center,
                      child: AnimatedContainer(
                        duration: motionDuration(
                          context,
                          const Duration(milliseconds: 200),
                        ),
                        curve: Curves.easeOut,
                        width: i == page ? selectedWidth : dotSize,
                        height: dotSize,
                        decoration: BoxDecoration(
                          color: i == page ? active : scheme.outline,
                          borderRadius: BorderRadius.circular(dotSize / 2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
        if (interactive) {
          // The dots are one stop in keyboard navigation; the arrow keys,
          // Home and End change the page.
          dots = Oito2FocusBorder(
            borderRadius: Oito2ShapeTheme.of(context).sAll,
            child: Focus(
              onKeyEvent: (_, event) => _onKey(context, event),
              child: dots,
            ),
          );
        }
        return dots;
      },
    );
  }
}
