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
import '../theme/extensions/shape_theme.dart';
import '../theme/extensions/spacing_theme.dart';

/// An island of an oito2 layout: a card of content over the frame, such
/// as the main content or a context panel, with the `l` radius of the
/// shape theme and the island color of [Oito2ChromeColors].
///
/// Islands sit on the frame color, apart from each other and from the
/// frame edges by a gap the app chooses, usually the `sm` step of the
/// spacing theme.
class Oito2Island extends StatelessWidget {
  /// Creates an island around [child].
  const Oito2Island({super.key, required this.child, this.padding, this.color});

  /// The content.
  final Widget child;

  /// The space around [child]; none when null.
  final EdgeInsetsGeometry? padding;

  /// The island color; the island color of [Oito2ChromeColors] when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final padding = this.padding;
    return Material(
      color:
          color ??
          Oito2ChromeColors.maybeOf(context)?.island ??
          Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: Oito2ShapeTheme.of(context).lAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: padding == null ? child : Padding(padding: padding, child: child),
    );
  }
}

/// The header of a page inside an island: a large [title] with an
/// optional [subtitle] below it, such as a date or a count, and
/// [actions] at the end, such as pill buttons to move between dates,
/// filter or switch views.
///
/// [leading] comes before the title, such as back and forward buttons or
/// a breadcrumb. The title is a heading for assistive technologies.
class Oito2PageHeader extends StatelessWidget {
  /// Creates a page header.
  const Oito2PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
  });

  /// The page title, usually a [Text], in the page title style.
  final Widget title;

  /// A line below the title, usually a [Text], in the small body style.
  final Widget? subtitle;

  /// A widget before the title.
  final Widget? leading;

  /// Widgets at the end, in order.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = Oito2SpacingTheme.of(context);
    final subtitle = this.subtitle;
    final leading = this.leading;
    return Row(
      spacing: spacing.md,
      children: [
        ?leading,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: title,
                ),
              ),
              if (subtitle != null)
                DefaultTextStyle.merge(
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: subtitle,
                ),
            ],
          ),
        ),
        if (actions.isNotEmpty)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: spacing.sm,
            children: actions,
          ),
      ],
    );
  }
}
