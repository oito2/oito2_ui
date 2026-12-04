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

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/extensions/spacing_theme.dart';
import '../tokens/geometry.dart';
import 'widget_helpers.dart';

/// Where [Oito2Expandable] places its expand button.
enum Oito2ExpandButtonPosition {
  /// Before the header.
  start,

  /// After the header.
  end,
}

/// A header that shows or hides [child] when activated.
///
/// The whole header row toggles the content, with keyboard support and the
/// expanded state exposed to assistive technologies.
///
/// With [onChanged], the state is controlled: activating the header only
/// calls [onChanged], and the content follows [isExpanded], so the parent
/// decides whether it changes. Without [onChanged], [isExpanded] is only
/// the initial state and the header toggles the content itself.
class Oito2Expandable extends StatefulWidget {
  /// Creates an expandable section.
  const Oito2Expandable({
    super.key,
    required this.header,
    required this.child,
    this.collapsedChild,
    this.isExpanded = false,
    this.onChanged,
    this.buttonPosition = Oito2ExpandButtonPosition.end,
    this.gap,
    this.padding = EdgeInsets.zero,
    this.headerBorderRadius,
  });

  /// The always-visible header, usually a [Text].
  final Widget header;

  /// The content shown when expanded.
  final Widget child;

  /// The content shown when collapsed, such as a summary.
  final Widget? collapsedChild;

  /// Whether the content is shown; only the initial state when
  /// [onChanged] is null.
  final bool isExpanded;

  /// Called with the requested state when the header is activated; when
  /// set, the parent applies it through [isExpanded].
  final ValueChanged<bool>? onChanged;

  /// Where the expand button sits.
  final Oito2ExpandButtonPosition buttonPosition;

  /// Space between the header and the content; the `xs` step of
  /// [Oito2SpacingTheme] when null.
  final double? gap;

  /// Space around the header, inside its hover and press highlight, and
  /// around the content; with it, the highlight spans the whole width of
  /// an expandable placed in a container, as a list row does.
  final EdgeInsetsGeometry padding;

  /// The corners of the header highlight; defaults to the `s` radius of
  /// [Oito2ShapeTheme]. Use [BorderRadius.zero] for full-width rows.
  final BorderRadius? headerBorderRadius;

  @override
  State<Oito2Expandable> createState() => _Oito2ExpandableState();
}

/// Holds the expanded state of an uncontrolled [Oito2Expandable].
class _Oito2ExpandableState extends State<Oito2Expandable> {
  late bool _ownExpanded = widget.isExpanded;

  /// The state shown: the widget's when controlled, the own one
  /// otherwise.
  bool get _expanded =>
      widget.onChanged == null ? _ownExpanded : widget.isExpanded;

  @override
  void didUpdateWidget(Oito2Expandable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      _ownExpanded = widget.isExpanded;
    }
  }

  /// Requests the opposite state from the parent when controlled, or
  /// flips the own state otherwise.
  void _toggle() {
    final onChanged = widget.onChanged;
    if (onChanged != null) {
      onChanged(!widget.isExpanded);
    } else {
      setState(() => _ownExpanded = !_ownExpanded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = widget.padding.resolve(Directionality.of(context));
    final icon = AnimatedRotation(
      turns: _expanded ? 0.5 : 0,
      duration: motionDuration(context, const Duration(milliseconds: 200)),
      child: Icon(
        LucideIcons.chevron_down,
        size: Oito2Sizes.iconSize,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    final atStart = widget.buttonPosition == Oito2ExpandButtonPosition.start;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final collapsedChild = widget.collapsedChild;
    // The content keeps the side and bottom padding; the header keeps
    // the top one.
    final bodyPadding = EdgeInsets.fromLTRB(
      padding.left,
      widget.gap ?? Oito2SpacingTheme.of(context).xs,
      padding.right,
      padding.bottom,
    );
    final body = _expanded
        ? Padding(padding: bodyPadding, child: widget.child)
        : collapsedChild == null
        ? const SizedBox(width: double.infinity)
        : Padding(padding: bodyPadding, child: collapsedChild);
    // Without content below, the header also keeps the bottom padding,
    // so its highlight is even.
    final headerBottom =
        Oito2SpacingTheme.of(context).xs +
        (_expanded || collapsedChild != null ? 0 : padding.bottom);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          expanded: _expanded,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              mouseCursor: WidgetStateMouseCursor.clickable,
              onTap: _toggle,
              borderRadius:
                  widget.headerBorderRadius ?? Oito2ShapeTheme.of(context).sAll,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  padding.left,
                  padding.top + Oito2SpacingTheme.of(context).xs,
                  padding.right,
                  headerBottom,
                ),
                child: _HeaderHeight(
                  child: Row(
                    spacing: Oito2SpacingTheme.of(context).sm,
                    children: [
                      if (atStart) icon,
                      Expanded(
                        child: DefaultTextStyle.merge(
                          style: theme.textTheme.titleSmall,
                          child: widget.header,
                        ),
                      ),
                      if (!atStart) icon,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ClipRect(
          // Reduced motion swaps the content directly, without animating
          // the size.
          child: reduced
              ? body
              : AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  alignment: AlignmentDirectional.topStart,
                  child: body,
                ),
        ),
      ],
    );
  }
}

/// Gives the header row of [Oito2Expandable] a height that, with its
/// vertical padding, reaches the 48-pixel minimum tap target when the
/// theme pads tap targets, as on touch platforms; otherwise returns
/// [child] unchanged.
class _HeaderHeight extends StatelessWidget {
  const _HeaderHeight({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!padsTapTargets(context)) return child;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight:
            Oito2Sizes.minTouchTarget - 2 * Oito2SpacingTheme.of(context).xs,
      ),
      child: child,
    );
  }
}
