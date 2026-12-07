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

import 'package:material_ui/material_ui.dart';

import '../theme/extensions/chrome_colors.dart';
import '../theme/extensions/spacing_theme.dart';
import '../tokens/geometry.dart';
import 'widget_helpers.dart';

/// The status bar at the bottom of a window: a thin bar with [start]
/// items, such as the state of a document or a connection, and [end]
/// items, such as the cursor position or the encoding.
///
/// The bar is [Oito2Sizes.statusBarHeight] tall, grows when an item is
/// taller, and has a thin line along its top. Its text uses the small
/// label style in the secondary text color, and its icons the default
/// icon size. The start items share the space left by the end items, and
/// their text ends with an ellipsis when it doesn't fit.
///
/// On touch platforms, where the theme pads tap targets, the bar shows
/// nothing: put what it says elsewhere in the app there.
class Oito2StatusBar extends StatelessWidget {
  /// Creates a status bar.
  const Oito2StatusBar({
    super.key,
    this.start = const [],
    this.end = const [],
    this.backgroundColor,
  });

  /// The items at the start, usually [Text]s and icons, in order.
  final List<Widget> start;

  /// The items at the end, in order.
  final List<Widget> end;

  /// The bar color; the frame color of [Oito2ChromeColors] when null.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    if (padsTapTargets(context)) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = Oito2SpacingTheme.of(context);
    final color =
        backgroundColor ??
        Oito2ChromeColors.maybeOf(context)?.frame ??
        scheme.surfaceContainer;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: Oito2Sizes.statusBarHeight,
          ),
          child: Padding(
            // Keeps the items clear of the top line.
            padding: EdgeInsets.only(
              left: spacing.md,
              right: spacing.md,
              top: 1,
            ),
            child: IconTheme.merge(
              data: IconThemeData(
                size: Oito2Sizes.iconSize,
                color: scheme.onSurfaceVariant,
              ),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: Row(
                  spacing: spacing.lg,
                  children: [
                    Expanded(
                      child: Row(
                        spacing: spacing.lg,
                        children: [
                          for (final item in start) Flexible(child: item),
                        ],
                      ),
                    ),
                    ...end,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
