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

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/contrast.dart';
import '../l10n/oito2_localizations.dart';
import '../theme/components/component_context.dart';
import '../theme/extensions/chrome_colors.dart';
import '../theme/extensions/shape_theme.dart';
import '../theme/extensions/spacing_theme.dart';
import '../tokens/geometry.dart';
import '../tokens/typography.dart';
import 'utilities.dart';
import 'widget_helpers.dart';

/// An entry of an [Oito2Sidebar].
@immutable
class Oito2SidebarItem {
  /// Creates a sidebar entry identified by [id].
  const Oito2SidebarItem({
    required this.id,
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.count,
    this.trailing,
    this.tooltip,
  });

  /// The value that tells this entry from the others, reported by
  /// [Oito2Sidebar.onSelected] and matched against
  /// [Oito2Sidebar.selected].
  final Object id;

  /// The icon, usually an [Icon].
  final Widget icon;

  /// The icon shown while the entry is selected; [icon] when null.
  final Widget? selectedIcon;

  /// The text of the entry.
  final String label;

  /// A count shown at the end of the entry, such as unread items, or as a
  /// badge on the icon while the sidebar is collapsed; nothing when null
  /// or zero.
  final int? count;

  /// A widget shown at the end of the entry, after [count], such as a
  /// status dot; hidden while the sidebar is collapsed.
  final Widget? trailing;

  /// The tooltip of the entry while the sidebar is collapsed; [label] when
  /// null.
  final String? tooltip;
}

/// A group of entries of an [Oito2Sidebar], with an optional [title].
@immutable
class Oito2SidebarSection {
  /// Creates a section of [items].
  const Oito2SidebarSection({
    required this.items,
    this.title,
    this.collapsible = false,
    this.initiallyExpanded = true,
    this.onAdd,
    this.addTooltip,
  });

  /// The entries, in order.
  final List<Oito2SidebarItem> items;

  /// The small heading above the entries; a section without one is set
  /// apart from the section above by a divider.
  final String? title;

  /// Whether a click on [title] hides and shows the entries.
  final bool collapsible;

  /// Whether the entries of a [collapsible] section show at first.
  final bool initiallyExpanded;

  /// Called by the "+" button at the end of [title], such as to add a
  /// folder; no button when null.
  final VoidCallback? onAdd;

  /// The tooltip and accessibility label of the "+" button; "Add to"
  /// followed by [title] when null.
  final String? addTooltip;
}

/// The sidebar of an oito2 layout: entries grouped in sections, on the
/// frame color, with a fixed [header] and [footer].
///
/// Sections may have a small title, collapsible and with a "+" button,
/// and are otherwise set apart by dividers. Each entry has an icon, a
/// label and an optional count; the [selected] one is a tint of the
/// accent color with the `s` radius of the shape theme. A click, Enter or Space on an entry calls [onSelected] with its
/// [Oito2SidebarItem.id].
///
/// When [collapsed], the sidebar is [collapsedWidth] wide and shows only
/// the icons, with the label as a tooltip and the count as a badge; the
/// section titles become dividers, and [collapsedHeader] replaces
/// [header]. The width animates when [collapsed] changes. The entries
/// scroll when they don't fit the height; [header] and [footer] stay.
///
/// On narrow windows and touch platforms, place it in a `Drawer` (with
/// `Scaffold.drawer`) instead of beside the content.
class Oito2Sidebar extends StatefulWidget {
  /// Creates a sidebar.
  const Oito2Sidebar({
    super.key,
    required this.sections,
    required this.selected,
    required this.onSelected,
    this.header,
    this.collapsedHeader,
    this.footer,
    this.collapsed = false,
    this.width = 220,
    this.collapsedWidth = 56,
    this.backgroundColor,
  });

  /// The sections, from top to bottom.
  final List<Oito2SidebarSection> sections;

  /// The [Oito2SidebarItem.id] of the selected entry, or null when none
  /// is.
  final Object? selected;

  /// Called with the [Oito2SidebarItem.id] of the entry the user picks.
  final ValueChanged<Object> onSelected;

  /// A widget at the top, such as the app brand or a workspace switcher.
  final Widget? header;

  /// The widget at the top while [collapsed], such as the brand icon;
  /// nothing when null.
  final Widget? collapsedHeader;

  /// A section fixed at the bottom, such as settings and trash, below the
  /// scrolling sections.
  final Oito2SidebarSection? footer;

  /// Whether the sidebar shows only the icons.
  final bool collapsed;

  /// The width of the full sidebar.
  final double width;

  /// The width of the collapsed sidebar.
  final double collapsedWidth;

  /// The sidebar color; the frame color of [Oito2ChromeColors] when null.
  final Color? backgroundColor;

  @override
  State<Oito2Sidebar> createState() => _Oito2SidebarState();
}

class _Oito2SidebarState extends State<Oito2Sidebar> {
  /// Whether each collapsible section shows its entries, by its title.
  final Map<String, bool> _expanded = {};

  bool _isExpanded(Oito2SidebarSection section) {
    final title = section.title;
    if (!section.collapsible || title == null) return true;
    return _expanded[title] ?? section.initiallyExpanded;
  }

  void _toggle(Oito2SidebarSection section) {
    setState(() => _expanded[section.title!] = !_isExpanded(section));
  }

  @override
  Widget build(BuildContext context) {
    final chrome = Oito2ChromeColors.maybeOf(context);
    final background =
        widget.backgroundColor ??
        chrome?.frame ??
        Theme.of(context).colorScheme.surfaceContainer;
    final spacing = Oito2SpacingTheme.of(context);
    return AnimatedContainer(
      duration: motionDuration(context, const Duration(milliseconds: 200)),
      curve: Curves.easeOutCubic,
      width: widget.collapsed ? widget.collapsedWidth : widget.width,
      color: background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // While the width animates, the entries switch to icons once the
          // labels no longer fit.
          final compact = constraints.maxWidth < 120;
          final header = compact ? widget.collapsedHeader : widget.header;
          final footer = widget.footer;
          return _SidebarColor(
            color: background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null)
                  Padding(padding: EdgeInsets.all(spacing.sm), child: header),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(vertical: spacing.xs),
                    children: [
                      for (final (index, section) in widget.sections.indexed)
                        ..._section(context, section, index, compact),
                    ],
                  ),
                ),
                if (footer != null) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: spacing.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _section(context, footer, 0, compact),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the title or divider and the entries of [section], the
  /// [index]th, with icons only when [compact].
  List<Widget> _section(
    BuildContext context,
    Oito2SidebarSection section,
    int index,
    bool compact,
  ) {
    final spacing = Oito2SpacingTheme.of(context);
    final title = section.title;
    final expanded = _isExpanded(section);
    return [
      if (title != null && !compact)
        _SectionTitle(
          section: section,
          expanded: expanded,
          onToggle: section.collapsible ? () => _toggle(section) : null,
        )
      else if (index > 0)
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.md,
            vertical: spacing.xs,
          ),
          child: const Divider(height: 1),
        ),
      if (expanded)
        for (final item in section.items)
          _SidebarEntry(
            item: item,
            selected: item.id == widget.selected,
            compact: compact,
            onTap: () => widget.onSelected(item.id),
          ),
    ];
  }
}

/// Provides the color of the [Oito2Sidebar] to its entries, which keep
/// their text readable over the selection tint on it.
class _SidebarColor extends InheritedWidget {
  const _SidebarColor({required this.color, required super.child});

  final Color color;

  static Color? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SidebarColor>()?.color;

  @override
  bool updateShouldNotify(_SidebarColor oldWidget) => color != oldWidget.color;
}

/// The small title of a sidebar section, with its "+" button.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.section,
    required this.expanded,
    required this.onToggle,
  });

  final Oito2SidebarSection section;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = Oito2SpacingTheme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final title = section.title!;
    final style = theme.textTheme.labelSmall?.copyWith(color: color);
    Widget label = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Oito2Spacing.xxs,
      children: [
        Flexible(
          child: Text(title, style: style, overflow: TextOverflow.ellipsis),
        ),
        if (onToggle != null)
          Icon(
            expanded ? LucideIcons.chevron_down : LucideIcons.chevron_right,
            size: Oito2Typography.captionSize,
            color: color,
          ),
      ],
    );
    final toggle = onToggle;
    if (toggle != null) {
      final radius = Oito2ShapeTheme.of(context).xsAll;
      label = Semantics(
        button: true,
        expanded: expanded,
        label: title,
        excludeSemantics: true,
        onTap: toggle,
        child: Oito2FocusBorder(
          borderRadius: radius,
          child: InkWell(
            mouseCursor: WidgetStateMouseCursor.clickable,
            borderRadius: radius,
            onTap: toggle,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Oito2Spacing.xxs,
                vertical: Oito2Spacing.xxs,
              ),
              child: label,
            ),
          ),
        ),
      );
    } else {
      label = Semantics(header: true, child: label);
    }
    final onAdd = section.onAdd;
    final addLabel =
        section.addTooltip ?? Oito2Localizations.of(context).addTo(title);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: spacing.md - Oito2Spacing.xxs,
        end: spacing.sm,
        top: spacing.md,
        bottom: spacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: label,
            ),
          ),
          if (onAdd != null)
            IconButton(
              icon: const Icon(LucideIcons.plus),
              iconSize: Oito2Sizes.iconSize,
              tooltip: addLabel,
              visualDensity: padsTapTargets(context)
                  ? null
                  : VisualDensity.compact,
              onPressed: onAdd,
            ),
        ],
      ),
    );
  }
}

/// An entry of an [Oito2Sidebar]: a row with the icon and the label, or
/// only the icon when [compact].
class _SidebarEntry extends StatelessWidget {
  const _SidebarEntry({
    required this.item,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final Oito2SidebarItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = Oito2SpacingTheme.of(context);
    final shape = Oito2ShapeTheme.of(context);
    // The pill is a tint of the accent over the sidebar; the accent text
    // is darkened or lightened until it reads over the pill.
    final background = _SidebarColor.of(context) ?? scheme.surface;
    final pill = Color.alphaBlend(
      ComponentThemeContext.fade(semanticColorsOf(context).primaryText, 0.12),
      background,
    );
    final accent = Oito2Contrast.ensure(semanticColorsOf(context).primaryText, [
      pill,
    ], Oito2Contrast.textAA);
    final foreground = selected ? accent : scheme.onSurface;
    final iconColor = selected ? accent : scheme.onSurfaceVariant;
    final height = padsTapTargets(context) ? Oito2Sizes.minTouchTarget : 36.0;
    final count = item.count ?? 0;
    final countText = count > 0 ? '$count' : null;

    Widget icon = IconTheme.merge(
      data: IconThemeData(color: iconColor, size: Oito2Sizes.iconSizeLarge),
      child: selected ? item.selectedIcon ?? item.icon : item.icon,
    );
    if (compact && countText != null) {
      icon = Badge(label: Text(countText), child: icon);
    }

    final Widget content = compact
        ? Center(child: icon)
        : Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.md),
            child: Row(
              spacing: spacing.md,
              children: [
                icon,
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : null,
                    ),
                  ),
                ),
                if (countText != null)
                  Text(
                    countText,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: selected ? accent : scheme.onSurfaceVariant,
                      fontFeatures: Oito2Typography.tabularFigures,
                    ),
                  ),
                ?item.trailing,
              ],
            ),
          );

    Widget entry = Oito2FocusBorder(
      borderRadius: shape.sAll,
      child: Material(
        color: selected ? pill : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: shape.sAll),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          mouseCursor: WidgetStateMouseCursor.clickable,
          onTap: onTap,
          focusColor: Colors.transparent,
          child: SizedBox(height: height, child: content),
        ),
      ),
    );
    if (compact) {
      entry = Tooltip(message: item.tooltip ?? item.label, child: entry);
    }
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      value: countText,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.sm,
          vertical: Oito2Spacing.xxs,
        ),
        child: entry,
      ),
    );
  }
}

/// The button that hides and shows an [Oito2Sidebar], for the start of the
/// frame bar; its tooltip says what a press does.
class Oito2SidebarToggleButton extends StatelessWidget {
  /// Creates the toggle of a sidebar that is [collapsed] or not.
  const Oito2SidebarToggleButton({
    super.key,
    required this.collapsed,
    required this.onPressed,
  });

  /// Whether the sidebar is collapsed or hidden.
  final bool collapsed;

  /// Called on a press.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = Oito2Localizations.of(context);
    return IconButton(
      icon: Icon(
        collapsed ? LucideIcons.panel_left_open : LucideIcons.panel_left_close,
      ),
      tooltip: collapsed ? strings.showSidebar : strings.hideSidebar,
      onPressed: onPressed,
    );
  }
}
