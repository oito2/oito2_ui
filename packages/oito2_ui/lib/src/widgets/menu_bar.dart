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

import '../l10n/oito2_localizations.dart';
import 'widget_helpers.dart';

/// The classic text menu of an app (File, Edit, View…), for the frame
/// bar of an oito2 layout.
///
/// [children] are the top-level menus, usually [SubmenuButton]s holding
/// [MenuItemButton]s, as in a [MenuBar], which this widget uses: Alt, the
/// arrow keys and assistive technologies work as in any Material menu
/// bar. The bar is drawn flat, on the color around it.
///
/// On touch platforms, and while the window is narrower than
/// [collapseBreakpoint], the menus move into a single menu button whose
/// menu lists them as submenus. [collapsed] forces either form.
class Oito2MenuBar extends StatelessWidget {
  /// Creates a text menu bar of [children].
  const Oito2MenuBar({
    super.key,
    required this.children,
    this.collapseBreakpoint = 600,
    this.collapsed,
  });

  /// The top-level menus, in order.
  final List<Widget> children;

  /// The window width below which the menus move into a menu button.
  final double collapseBreakpoint;

  /// Whether the menus are in a menu button; by the platform and the
  /// window width when null.
  final bool? collapsed;

  @override
  Widget build(BuildContext context) {
    final isCollapsed =
        collapsed ??
        (padsTapTargets(context) ||
            MediaQuery.sizeOf(context).width < collapseBreakpoint);
    if (isCollapsed) {
      return MenuAnchor(
        menuChildren: children,
        builder: (context, controller, _) => IconButton(
          icon: const Icon(LucideIcons.menu),
          tooltip: Oito2Localizations.of(context).mainMenu,
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
        ),
      );
    }
    const transparent = WidgetStatePropertyAll(Colors.transparent);
    return MenuBar(
      style: const MenuStyle(
        backgroundColor: transparent,
        surfaceTintColor: transparent,
        shadowColor: transparent,
        elevation: WidgetStatePropertyAll(0),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
      ),
      children: children,
    );
  }
}
