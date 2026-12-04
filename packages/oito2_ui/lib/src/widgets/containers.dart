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

import 'package:material_ui/material_ui.dart';

import '../theme/extensions/spacing_theme.dart';
import '../tokens/geometry.dart';

/// A container with a thin `outlineVariant` border, the large radius and
/// the scheme surface as background.
///
/// It paints on a [Material], so ink effects of widgets inside it, such as
/// [ListTile] hover and splashes, show on its surface.
class Oito2BorderContainer extends StatelessWidget {
  /// Creates a bordered container.
  const Oito2BorderContainer({
    super.key,
    this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.color,
    this.borderColor,
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
  });

  /// Creates a container tinted with [tint]: a [tint] border over a fill
  /// of [tint] at [opacity], such as a status color for a highlighted
  /// note.
  ///
  /// Throws an [AssertionError] in debug builds when [opacity] is outside
  /// 0 to 1.
  Oito2BorderContainer.tinted({
    super.key,
    required Color tint,
    double opacity = 0.1,
    this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
  }) : assert(opacity >= 0 && opacity <= 1),
       color = tint.withValues(alpha: tint.a * opacity),
       borderColor = tint;

  /// The content.
  final Widget? child;

  /// Space inside the border.
  final EdgeInsetsGeometry? padding;

  /// Space outside the border.
  final EdgeInsetsGeometry? margin;

  /// A fixed width; the container sizes to its content when null.
  final double? width;

  /// A fixed height; the container sizes to its content when null.
  final double? height;

  /// The background; defaults to the scheme surface.
  final Color? color;

  /// The border color; defaults to the scheme `outlineVariant`.
  final Color? borderColor;

  /// The corner radius; defaults to the `m` radius of [Oito2ShapeTheme].
  final BorderRadius? borderRadius;

  /// How the content is clipped to the rounded border.
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final padding = this.padding;
    final child = this.child;
    Widget result = Material(
      color: color ?? scheme.surface,
      clipBehavior: clipBehavior,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? Oito2ShapeTheme.of(context).mAll,
        side: BorderSide(color: borderColor ?? scheme.outlineVariant),
      ),
      child: padding == null || child == null
          ? child
          : Padding(padding: padding, child: child),
    );
    if (width != null || height != null) {
      result = SizedBox(width: width, height: height, child: result);
    }
    final margin = this.margin;
    return margin == null ? result : Padding(padding: margin, child: result);
  }
}

/// A titled group of content: a headline with optional actions above a
/// [Oito2BorderContainer].
class Oito2Section extends StatelessWidget {
  /// Creates a section.
  const Oito2Section({
    super.key,
    this.headline,
    this.actions = const [],
    required this.child,
    this.padding,
    this.margin,
  });

  /// The section title, usually a [Text]; exposed as a header to
  /// assistive technologies.
  final Widget? headline;

  /// Widgets placed at the end of the headline row, such as buttons.
  final List<Widget> actions;

  /// The section content.
  final Widget child;

  /// Space inside the bordered container; the `lg` step of
  /// [Oito2SpacingTheme] on every side when null.
  final EdgeInsetsGeometry? padding;

  /// Space around the whole section.
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final headline = this.headline;
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (headline != null || actions.isNotEmpty)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: Oito2SpacingTheme.of(context).xs,
                bottom: Oito2SpacingTheme.of(context).sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: headline == null
                        ? const SizedBox.shrink()
                        : Semantics(
                            header: true,
                            child: DefaultTextStyle.merge(
                              style: Theme.of(context).textTheme.titleMedium,
                              child: headline,
                            ),
                          ),
                  ),
                  ...actions,
                ],
              ),
            ),
          Oito2BorderContainer(
            padding:
                padding ?? EdgeInsets.all(Oito2SpacingTheme.of(context).lg),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// A row with an optional leading widget, a title, a subtitle and a
/// trailing widget, as used in settings and property lists.
///
/// With [onTap] the whole row is a button. Without it, the tile is read
/// as one element with its trailing control, such as a switch.
class Oito2Tile extends StatelessWidget {
  /// Creates a tile.
  const Oito2Tile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.padding,
  });

  /// A widget before the text, usually an icon.
  final Widget? leading;

  /// The primary text.
  final Widget? title;

  /// The secondary text, below the title.
  final Widget? subtitle;

  /// A widget after the text, such as a switch or a value.
  ///
  /// When the tile has [onTap] and a [Text] title, a trailing widget other
  /// than a [Text] or an [Icon] is read as a separate element labeled with
  /// the title, so its action stays apart from the tile's.
  final Widget? trailing;

  /// Called when the tile is activated; null makes the tile static.
  final VoidCallback? onTap;

  /// Whether the tile can be interacted with; disabled tiles are dimmed.
  final bool enabled;

  /// Space around the content; the `lg` step of [Oito2SpacingTheme] on
  /// the sides and its `md` step above and below when null.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = enabled
        ? scheme.onSurface
        : scheme.onSurface.withValues(alpha: 0.38);
    final secondary = enabled
        ? scheme.onSurfaceVariant
        : scheme.onSurface.withValues(alpha: 0.38);
    final title = this.title;
    final subtitle = this.subtitle;
    final leading = this.leading;
    var trailing = this.trailing;
    final titleText = title is Text
        ? title.data ?? title.textSpan?.toPlainText()
        : null;
    if (onTap != null &&
        titleText != null &&
        trailing != null &&
        trailing is! Text &&
        trailing is! Icon) {
      trailing = MergeSemantics(
        child: Semantics(label: titleText, child: trailing),
      );
    }

    Widget content = Padding(
      padding:
          padding ??
          EdgeInsets.symmetric(
            horizontal: Oito2SpacingTheme.of(context).lg,
            vertical: Oito2SpacingTheme.of(context).md,
          ),
      child: Row(
        children: [
          if (leading != null) ...[
            IconTheme.merge(
              data: IconThemeData(color: secondary),
              child: leading,
            ),
            SizedBox(width: Oito2SpacingTheme.of(context).md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  DefaultTextStyle.merge(
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: foreground,
                    ),
                    child: title,
                  ),
                if (subtitle != null)
                  DefaultTextStyle.merge(
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: secondary,
                    ),
                    child: subtitle,
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: Oito2SpacingTheme.of(context).md),
            trailing,
          ],
        ],
      ),
    );

    if (onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? onTap : null,
          mouseCursor: WidgetStateMouseCursor.clickable,
          child: content,
        ),
      );
    }
    if (onTap != null) {
      return Semantics(
        container: true,
        button: true,
        enabled: enabled,
        child: content,
      );
    }
    // Merging gives a trailing control, such as a switch, the title and
    // subtitle as its label.
    return MergeSemantics(
      child: Semantics(enabled: enabled, child: content),
    );
  }
}

/// A bordered list of [Oito2Tile]s separated by dividers.
class Oito2TileList extends StatelessWidget {
  /// Creates a tile list.
  const Oito2TileList({super.key, required this.children});

  /// The tiles, in order.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Oito2BorderContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Places a faint [watermark] behind [child], for example a large icon
/// in an empty page. The watermark is hidden from assistive technologies
/// and ignores pointer events.
///
/// The watermark covers the area [child] takes; to watermark a whole page,
/// give [child] the full size, for example with [Center] or [Align].
class Oito2Watermark extends StatelessWidget {
  /// Creates a watermarked area.
  const Oito2Watermark({
    super.key,
    required this.watermark,
    required this.child,
    this.alignment = AlignmentDirectional.centerEnd,
    this.padding = const EdgeInsets.all(Oito2Spacing.page),
    this.opacity = 0.1,
  });

  /// The decorative widget.
  final Widget watermark;

  /// The content drawn over the watermark.
  final Widget child;

  /// Where the watermark sits.
  final AlignmentGeometry alignment;

  /// Space between the watermark and the edges.
  final EdgeInsetsGeometry padding;

  /// The watermark opacity, from 0 to 1.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Padding(
                padding: padding,
                child: Align(
                  alignment: alignment,
                  child: Opacity(opacity: opacity, child: watermark),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
