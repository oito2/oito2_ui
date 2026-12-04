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

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/semantics.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../collections/async_list_controller.dart';
import '../l10n/oito2_localizations.dart';
import '../theme/extensions/spacing_theme.dart';
import '../tokens/geometry.dart';
import 'resize_handle.dart';
import 'table_column.dart';
import 'touch_target.dart';
import 'utilities.dart';
import 'widget_helpers.dart';

/// Returns the padding of the cell in the column at [index] of a widget
/// with table columns: none at the start of the first column.
EdgeInsetsDirectional tableCellPadding(BuildContext context, int index) =>
    EdgeInsetsDirectional.only(
      start: index == 0 ? 0 : Oito2SpacingTheme.of(context).xs,
      end: Oito2SpacingTheme.of(context).sm,
    );

/// The column widths of a widget with table columns: the widths of the
/// last layout and the widths set by resizing, kept until the app
/// changes that column's width.
class TableColumnWidths {
  final Map<String, double> _overrides = {};

  /// The column widths of the last [resolve].
  List<double> widths = const [];

  /// Forgets the resized width of each column of [previous] whose width
  /// differs in [current].
  void update<R>(
    List<Oito2TableColumn<R>>? previous,
    List<Oito2TableColumn<R>>? current,
  ) {
    final next = {
      for (final column in current ?? const []) column.id: column.width,
    };
    for (final old in previous ?? const []) {
      if (next[old.id] != old.width) _overrides.remove(old.id);
    }
  }

  /// Returns, and keeps in [widths], the width of each of [columns] that
  /// fits in [available] logical pixels, with the resized widths.
  List<double> resolve<R>(
    List<Oito2TableColumn<R>> columns,
    double available,
  ) => widths = Oito2TableColumn.resolveWidths(
    columns,
    available,
    overrides: _overrides,
  );

  /// Returns the width of [column], the one at [index]: its resized width,
  /// or else the one of the last layout; null before the first layout.
  double? widthOf<R>(Oito2TableColumn<R> column, int index) =>
      _overrides[column.id] ?? (index < widths.length ? widths[index] : null);

  /// Grows [column], the one at [index], by [delta] in screen coordinates
  /// under [direction], no narrower than its resize minimum.
  ///
  /// Returns whether the width could be computed.
  bool resize<R>(
    Oito2TableColumn<R> column,
    int index,
    double delta,
    TextDirection direction,
  ) {
    final current = widthOf(column, index);
    if (current == null) return false;
    _overrides[column.id] = math.max(
      column.width.resizeMin,
      current + (direction == TextDirection.rtl ? -delta : delta),
    );
    return true;
  }
}

/// Returns how far [scroll], the sideways scroll of a widget with table
/// columns, has moved from its start, never less than zero; zero when it
/// isn't attached.
double tableScrollOffset(ScrollController? scroll) {
  if (scroll == null || !scroll.hasClients) return 0;
  final position = scroll.position;
  if (!position.hasPixels) return 0;
  return math.max(0, position.pixels);
}

/// Returns whether [scroll] moves its content toward the start as its
/// offset grows, as a sideways scroll does in a right-to-left layout.
bool _reversed(ScrollController scroll) =>
    scroll.hasClients && axisDirectionIsReversed(scroll.position.axisDirection);

/// Lays out the [cells] of a row of a widget with table columns side by
/// side. The first [pinned] cells, at most all but the last one, stay in
/// place while [scroll], the sideways scroll the row is in, moves the
/// others, which are clipped where they pass under the pinned cells; a
/// divider marks the end of the pinned cells once the row has scrolled.
class TableCellsRow extends StatelessWidget {
  /// Creates a row of table cells.
  const TableCellsRow({
    super.key,
    required this.cells,
    this.pinned = 0,
    this.scroll,
  });

  /// The cells, each sized to the width of its column.
  final List<Widget> cells;

  /// How many cells at the start stay in place.
  final int pinned;

  /// The sideways scroll the row is in; nothing stays in place when null.
  final ScrollController? scroll;

  @override
  Widget build(BuildContext context) {
    final scroll = this.scroll;
    final count = math.min(pinned, cells.length - 1);
    if (count <= 0 || scroll == null) return Row(children: cells);
    return Row(
      children: [
        _PinnedCells(
          scroll: scroll,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: cells.sublist(0, count),
          ),
        ),
        ClipRect(
          clipper: _ScrolledCellsClipper(scroll),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: cells.sublist(count),
          ),
        ),
      ],
    );
  }
}

/// Moves [child], the pinned cells of a row, against the sideways [scroll]
/// so that they stay in place, with a divider at their end once the row
/// has scrolled.
class _PinnedCells extends StatelessWidget {
  const _PinnedCells({required this.scroll, required this.child});

  final ScrollController scroll;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outlineVariant;
    return ListenableBuilder(
      listenable: scroll,
      child: child,
      builder: (context, child) {
        final offset = tableScrollOffset(scroll);
        return Transform.translate(
          offset: Offset(_reversed(scroll) ? -offset : offset, 0),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: offset > 0
                  ? BorderDirectional(end: BorderSide(color: color))
                  : null,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// Clips the scrolling cells of a row where they pass under the pinned
/// cells, which [scroll] has moved by its offset.
class _ScrolledCellsClipper extends CustomClipper<Rect> {
  _ScrolledCellsClipper(this.scroll) : super(reclip: scroll);

  final ScrollController scroll;

  @override
  Rect getClip(Size size) {
    final offset = math.min(tableScrollOffset(scroll), size.width);
    // Focus rings and the like may paint a little outside the cells.
    final margin = size.height;
    // Unscrolled, nothing is cut; otherwise the start side is cut by the
    // offset.
    final cut = offset > 0 ? offset : -margin;
    return _reversed(scroll)
        ? Rect.fromLTRB(
            -margin,
            -margin,
            size.width - cut,
            size.height + margin,
          )
        : Rect.fromLTRB(
            cut,
            -margin,
            size.width + margin,
            size.height + margin,
          );
  }

  @override
  bool shouldReclip(_ScrolledCellsClipper oldClipper) =>
      oldClipper.scroll != scroll;
}

/// The header row of a widget with table columns: the label of each
/// column, a resize handle at the end of each resizable one and, on
/// sortable ones, a sort button with an arrow for the current [sort].
///
/// The first [pinned] columns stay in place while [scroll] moves the
/// others, as in a [TableCellsRow].
class TableHeader<R> extends StatelessWidget {
  /// Creates a table header.
  const TableHeader({
    super.key,
    required this.columns,
    required this.widths,
    required this.height,
    required this.margin,
    required this.padding,
    required this.onResize,
    required this.onResizeEnd,
    this.sort,
    this.onSort,
    this.pinned = 0,
    this.scroll,
    this.focusable = false,
    this.labelCursorOf,
    this.actionsOf,
    this.wrapCell,
    this.dropGap,
    this.keyOf,
  });

  /// The columns.
  final List<Oito2TableColumn<R>> columns;

  /// The width of each of [columns].
  final List<double> widths;

  /// The height of the header row, raised to fit 48-pixel sort buttons
  /// above its bottom border when the headers sort and the theme pads tap
  /// targets.
  final double height;

  /// The space around the header row.
  final EdgeInsetsGeometry margin;

  /// The space inside the header row, around the cells.
  final EdgeInsetsGeometry padding;

  /// Called with a column index and a movement in screen coordinates
  /// while its resize handle moves.
  final void Function(int index, double delta) onResize;

  /// Called with a column index when a resize of that column ends.
  final ValueChanged<int> onResizeEnd;

  /// The current sort, or null.
  final Oito2SortDescriptor? sort;

  /// Called with the index of a sortable column whose header was
  /// activated; sortable headers aren't buttons when null.
  final ValueChanged<int>? onSort;

  /// How many columns at the start stay in place while [scroll] moves.
  final int pinned;

  /// The sideways scroll the header is in.
  final ScrollController? scroll;

  /// Whether the labels that aren't sort buttons take the keyboard focus,
  /// with a focus ring.
  final bool focusable;

  /// Returns the mouse cursor over the label of the column at an index,
  /// instead of the click cursor of sort buttons and the default one of
  /// the others; those cursors when it, or the function, is null.
  final MouseCursor? Function(int index)? labelCursorOf;

  /// Returns the accessibility actions of the label of the column at an
  /// index.
  final Map<CustomSemanticsAction, VoidCallback>? Function(int index)?
  actionsOf;

  /// Wraps the content of the header cell of the column at an index, its
  /// label in its padding, such as to add gestures, keys or a menu; the
  /// resize handle stays outside it.
  final Widget Function(BuildContext context, int index, Widget content)?
  wrapCell;

  /// The gap between columns where a dragged column would drop, from 0
  /// before the first column to the column count after the last one,
  /// marked by a line; no line when null.
  final int? dropGap;

  /// Returns the key of the header cell of the column at an index; the
  /// column id as a [ValueKey] when null.
  final Key Function(int index)? keyOf;

  /// Returns the accessibility value of the header of [column]: its sort
  /// direction, or that it isn't sorted.
  String _sortValue(Oito2Localizations strings, Oito2TableColumn<R> column) {
    final sort = this.sort;
    if (sort == null || sort.column != column.id) return strings.notSorted;
    return sort.direction == Oito2SortDirection.ascending
        ? strings.sortedAscending
        : strings.sortedDescending;
  }

  /// Builds the label of the column at [index], as a sort button when it
  /// is sortable.
  Widget _label(BuildContext context, int index) {
    final column = columns[index];
    final strings = Oito2Localizations.of(context);
    final onSort = this.onSort;
    final sortable = column.sortable && onSort != null;
    final sorted = sort?.column == column.id ? sort!.direction : null;
    final end =
        column.effectiveAlignment.resolve(Directionality.of(context)).x > 0;
    final actions = actionsOf?.call(index);
    final text = Text(
      column.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    Widget label;
    if (!sortable) {
      label = Semantics(
        header: true,
        customSemanticsActions: actions,
        child: text,
      );
      final cursor = labelCursorOf?.call(index);
      if (cursor != null) label = MouseRegion(cursor: cursor, child: label);
      if (focusable) {
        label = Oito2FocusBorder(
          borderRadius: Oito2ShapeTheme.of(context).sAll,
          child: Focus(child: label),
        );
      }
    } else {
      label = Semantics(
        header: true,
        button: true,
        label: column.label,
        value: _sortValue(strings, column),
        onTap: () => onSort(index),
        customSemanticsActions: actions,
        excludeSemantics: true,
        child: InkWell(
          mouseCursor:
              labelCursorOf?.call(index) ?? WidgetStateMouseCursor.clickable,
          borderRadius: Oito2ShapeTheme.of(context).sAll,
          onTap: () => onSort(index),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Oito2Spacing.xxs,
            children: [
              if (end && sorted != null) _arrow(sorted),
              Flexible(child: text),
              if (!end && sorted != null) _arrow(sorted),
            ],
          ),
        ),
      );
    }
    final tooltip = column.tooltip;
    if (tooltip != null) label = Tooltip(message: tooltip, child: label);
    if (sortable) {
      label = Oito2TouchTarget(mergeSemantics: true, child: label);
    }
    return label;
  }

  /// Builds the content of the header cell of the column at [index]: its
  /// label in its padding, wrapped by [wrapCell].
  Widget _cell(BuildContext context, int index) {
    final cell = Padding(
      padding: tableCellPadding(context, index),
      child: Align(
        alignment: columns[index].effectiveAlignment,
        child: _label(context, index),
      ),
    );
    return wrapCell?.call(context, index, cell) ?? cell;
  }

  /// The arrow of a column sorted in [direction].
  Widget _arrow(Oito2SortDirection direction) => Icon(
    direction == Oito2SortDirection.ascending
        ? LucideIcons.arrow_up
        : LucideIcons.arrow_down,
    size: 14,
  );

  /// The line that marks a column drop at the [end] or the start edge of a
  /// header cell.
  Widget _dropLine(BuildContext context, {required bool end}) =>
      PositionedDirectional(
        top: 0,
        bottom: 0,
        start: end ? null : 0,
        end: end ? 0 : null,
        width: 2,
        child: IgnorePointer(
          child: ColoredBox(
            key: const ValueKey('oito2-column-drop-line'),
            color: semanticColorsOf(context).primaryText,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = Oito2Localizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dropGap = this.dropGap;
    const step = 8.0;
    return Container(
      // The 1-pixel bottom border sits below the 48-pixel sort buttons.
      height: onSort != null && padsTapTargets(context)
          ? math.max(height, Oito2Sizes.minTouchTarget + 1)
          : height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: scheme.onSurfaceVariant),
        child: DefaultTextStyle.merge(
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
          child: TableCellsRow(
            pinned: pinned,
            scroll: scroll,
            cells: [
              for (var i = 0; i < columns.length; i++)
                SizedBox(
                  key: keyOf?.call(i) ?? ValueKey(columns[i].id),
                  width: widths[i],
                  child: Stack(
                    children: [
                      Positioned.fill(child: _cell(context, i)),
                      if (columns[i].resizable)
                        PositionedDirectional(
                          top: 0,
                          bottom: 0,
                          end: 0,
                          child: ResizeHandle(
                            axis: Axis.horizontal,
                            // The handle follows the pointer from where it
                            // went down, also when the sideways scroll
                            // competes for the drag until the touch slop.
                            dragStartBehavior: DragStartBehavior.down,
                            keyboardStep: step,
                            onMove: (delta) => onResize(i, delta),
                            onMoveEnd: () => onResizeEnd(i),
                            semanticLabel: strings.resizeColumn(
                              columns[i].label,
                            ),
                            value: '${widths[i].round()}',
                            increasedValue: '${(widths[i] + step).round()}',
                            decreasedValue:
                                '${math.max(columns[i].width.resizeMin, widths[i] - step).round()}',
                            onIncrease: () {
                              onResize(i, rtl ? -step : step);
                              onResizeEnd(i);
                            },
                            onDecrease: () {
                              onResize(i, rtl ? step : -step);
                              onResizeEnd(i);
                            },
                          ),
                        ),
                      if (dropGap == i) _dropLine(context, end: false),
                      if (dropGap == columns.length && i == columns.length - 1)
                        _dropLine(context, end: true),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lays out a widget with table columns: resolves the column widths for
/// the available width, and shows the [header] row above the [body],
/// both scrolling sideways when the columns are wider than the space.
class TableColumnsView extends StatelessWidget {
  /// Creates a table columns view.
  const TableColumnsView({
    super.key,
    required this.controller,
    required this.chrome,
    required this.resolve,
    required this.body,
    this.header,
  });

  /// The controller of the sideways scroll.
  final ScrollController controller;

  /// The horizontal space the rows take beside the columns, such as
  /// margins and padding.
  final double chrome;

  /// Resolves and returns the column widths for an available width.
  final List<double> Function(double available) resolve;

  /// Builds the header row after [resolve]; no header when null.
  final WidgetBuilder? header;

  /// The rows, which take the remaining height.
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final widths = resolve(constraints.maxWidth - chrome);
        final total = widths.fold(chrome, (sum, w) => sum + w);
        final header = this.header;
        return SingleChildScrollView(
          controller: controller,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: math.max(total, constraints.maxWidth),
            height: constraints.maxHeight,
            child: Column(
              children: [
                if (header != null) header(context),
                Expanded(child: body),
              ],
            ),
          ),
        );
      },
    );
  }
}
