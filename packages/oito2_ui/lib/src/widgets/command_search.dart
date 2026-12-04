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

import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/oito2_localizations.dart';
import '../shortcuts/command_palette.dart';
import '../shortcuts/shortcut.dart';
import '../shortcuts/shortcut_widgets.dart';
import '../theme/extensions/chrome_colors.dart';
import '../theme/extensions/shape_theme.dart';
import '../theme/extensions/spacing_theme.dart';
import '../tokens/geometry.dart';
import 'utilities.dart';
import 'widget_helpers.dart';

/// A search field look-alike that opens the command palette, for the
/// middle of the frame bar of an oito2 layout.
///
/// It shows a search icon, [hintText] and the key caps of [shortcut], and
/// a click, Enter or Space calls [onPressed], or opens
/// [showOito2CommandPalette] when [onPressed] is null. The shortcut is
/// only shown: register it with a command, such as an [Oito2Command] in an
/// `Oito2Commands` scope, so it opens the palette too. On touch platforms,
/// and where less than [minFieldWidth] pixels are left for it, it is a
/// search icon button with [hintText] as its tooltip.
class Oito2CommandSearchButton extends StatelessWidget {
  /// Creates the button.
  const Oito2CommandSearchButton({
    super.key,
    this.onPressed,
    this.hintText,
    this.shortcut,
    this.maxWidth = 420,
  });

  /// Called on a press; opens the command palette when null.
  final VoidCallback? onPressed;

  /// The text inside the field; "Search or run a command" when null.
  final String? hintText;

  /// The shortcut shown at the end; the primary modifier with K (Ctrl+K,
  /// or ⌘K on Apple platforms) when null.
  final Oito2Shortcut? shortcut;

  /// The widest the field grows.
  final double maxWidth;

  /// The narrowest width that holds the field; with less room the button
  /// is a search icon button.
  static const double minFieldWidth = 160;

  @override
  Widget build(BuildContext context) {
    final hint = hintText ?? Oito2Localizations.of(context).searchOrRunCommand;
    final keys = shortcut ?? Oito2Shortcut.primary(LogicalKeyboardKey.keyK);
    final open = onPressed ?? () => showOito2CommandPalette(context);
    final iconButton = IconButton(
      icon: const Icon(LucideIcons.search),
      tooltip: hint,
      onPressed: open,
    );
    if (padsTapTargets(context)) return iconButton;
    final field = _field(context, hint, keys, open);
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth < minFieldWidth ? iconButton : field,
    );
  }

  /// Returns the field look-alike that shows [hint] and the key caps of
  /// [keys], and calls [open] on a press.
  Widget _field(
    BuildContext context,
    String hint,
    Oito2Shortcut keys,
    VoidCallback open,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = Oito2ShapeTheme.of(context);
    final spacing = Oito2SpacingTheme.of(context);
    final fill =
        Oito2ChromeColors.maybeOf(context)?.island ?? scheme.surfaceContainer;
    return Semantics(
      button: true,
      label: '$hint, ${keys.label(theme.platform)}',
      excludeSemantics: true,
      onTap: open,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Oito2FocusBorder(
          borderRadius: shape.fullAll,
          child: Material(
            color: fill,
            shape: shape.fullShape(
              side: BorderSide(color: scheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              mouseCursor: WidgetStateMouseCursor.clickable,
              onTap: open,
              focusColor: Colors.transparent,
              child: SizedBox(
                height: controlHeightOf(context),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: spacing.md,
                    end: spacing.sm,
                  ),
                  child: Row(
                    spacing: spacing.sm,
                    children: [
                      Icon(
                        LucideIcons.search,
                        size: Oito2Sizes.iconSize,
                        color: scheme.onSurfaceVariant,
                      ),
                      Expanded(
                        child: Text(
                          hint,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Oito2ShortcutLabel(keys),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
