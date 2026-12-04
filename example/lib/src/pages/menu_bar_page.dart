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
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import '../docs/doc_widgets.dart';

/// Documents [Oito2MenuBar], as text menus and as a menu button.
class MenuBarPage extends StatefulWidget {
  /// Creates the menu bar page.
  const MenuBarPage({super.key});

  @override
  State<MenuBarPage> createState() => _MenuBarPageState();
}

class _MenuBarPageState extends State<MenuBarPage> {
  String _last = 'Nothing chosen yet';

  void _choose(String item) => setState(() => _last = 'Chose $item');

  // #region menus
  List<Widget> _menus() => [
    SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: () => _choose('New'),
          shortcut: const SingleActivator(
            LogicalKeyboardKey.keyN,
            control: true,
          ),
          child: const Text('New'),
        ),
        MenuItemButton(
          onPressed: () => _choose('Open'),
          child: const Text('Open…'),
        ),
      ],
      child: const Text('File'),
    ),
    SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: () => _choose('Undo'),
          child: const Text('Undo'),
        ),
        MenuItemButton(
          onPressed: () => _choose('Redo'),
          child: const Text('Redo'),
        ),
      ],
      child: const Text('Edit'),
    ),
    SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: () => _choose('Sidebar'),
          child: const Text('Sidebar'),
        ),
      ],
      child: const Text('View'),
    ),
  ];
  // #endregion

  @override
  Widget build(BuildContext context) {
    return DocPage(
      title: 'Menu Bar',
      description:
          'The classic text menu of an app, for the frame bar, which turns '
          'into a menu button on narrow windows and touch platforms.',
      source: 'lib/src/pages/menu_bar_page.dart',
      children: [
        ExamplePanel(
          regions: const ['menus', 'preview'],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: Oito2Spacing.md,
            children: [
              // #region preview
              Oito2MenuBar(children: _menus()),
              // #endregion
              Text(_last),
            ],
          ),
        ),
        const DocHeading('Usage'),
        const DocText(
          'Pass the top-level menus as `SubmenuButton`s holding '
          '`MenuItemButton`s, as in a Material `MenuBar`, which the widget '
          'uses: Alt, the arrow keys and assistive technologies work as '
          'in any menu bar. The bar is flat, on the color around it.',
        ),
        const DocCode("import 'package:oito2_ui/oito2_ui.dart';"),
        const DocHeading('Examples'),
        const DocHeading('Collapsed', level: 3),
        const DocText(
          'On touch platforms and below `collapseBreakpoint` (600 by '
          'default) the menus move into one menu button, whose menu lists '
          'them as submenus. `collapsed` forces either form.',
        ),
        ExamplePanel(
          region: 'collapsed',
          // #region collapsed
          child: Oito2MenuBar(collapsed: true, children: _menus()),
          // #endregion
        ),
        const DocHeading('Accessibility'),
        const DocText(
          'The menus are a Material menu bar: each menu is a button that '
          'reports whether it is open, and the collapsed button is named '
          '"Main menu".',
        ),
        const DocHeading('Keyboard', level: 3),
        const DocTable(
          header: ['Key', 'Action'],
          rows: [
            ['`Alt`', 'Moves the focus to the menu bar, on desktop.'],
            ['`←` / `→`', 'Moves between the menus.'],
            ['`↓` / `Enter` / `Space`', 'Opens the focused menu.'],
            ['`Escape`', 'Closes the open menu.'],
          ],
        ),
        ...apiReferenceWidgets(['Oito2MenuBar']),
      ],
    );
  }
}
