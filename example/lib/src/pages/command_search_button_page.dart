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

/// Documents [Oito2CommandSearchButton], which opens the command palette.
class CommandSearchButtonPage extends StatelessWidget {
  /// Creates the command search button page.
  const CommandSearchButtonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DocPage(
      title: 'Command Search Button',
      description:
          'A search field look-alike in the middle of the frame bar that '
          'opens the command palette, with the hint of its shortcut.',
      source: 'lib/src/pages/command_search_button_page.dart',
      children: [
        ExamplePanel(
          region: 'preview',
          child: SizedBox(
            width: 420,
            // #region preview
            child: Oito2Commands(
              commands: [
                Oito2Command(
                  id: 'palette',
                  label: 'Command palette',
                  shortcut: Oito2Shortcut.primary(LogicalKeyboardKey.keyK),
                  onInvoke: () => showOito2CommandPalette(context),
                ),
                Oito2Command(
                  id: 'new-note',
                  label: 'New note',
                  group: 'File',
                  onInvoke: () {},
                ),
                Oito2Command(
                  id: 'toggle-sidebar',
                  label: 'Toggle sidebar',
                  group: 'View',
                  onInvoke: () {},
                ),
              ],
              child: const Oito2CommandSearchButton(),
            ),
            // #endregion
          ),
        ),
        const DocHeading('Usage'),
        const DocText(
          'Place it in the middle of the frame bar, inside an '
          '`Oito2Commands` scope. A click, Enter or Space opens '
          '`showOito2CommandPalette` with the commands of the scope, or '
          'calls `onPressed` when given. The key caps of `shortcut` (Ctrl+K, '
          'or ⌘K on Apple platforms, by default) are only shown: register '
          'the shortcut with a command, as here, so it opens the palette '
          'too.',
        ),
        const DocCode("import 'package:oito2_ui/oito2_ui.dart';"),
        const DocText(
          'It grows up to `maxWidth`. On touch platforms it is a search '
          'icon button with the hint as its tooltip.',
        ),
        const DocHeading('Accessibility'),
        const DocText(
          'It is a button named by its hint and its shortcut, such as '
          '"Search or run a command, Ctrl+K".',
        ),
        ...apiReferenceWidgets(['Oito2CommandSearchButton']),
      ],
    );
  }
}
