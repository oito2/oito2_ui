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
import 'package:oito2_ui/oito2_ui.dart';

import '../docs/doc_widgets.dart';

/// Documents [Oito2Sidebar]: sections with titles, counts, a footer and
/// the collapsed form, with [Oito2SidebarToggleButton].
class SidebarPage extends StatefulWidget {
  /// Creates the sidebar page.
  const SidebarPage({super.key});

  @override
  State<SidebarPage> createState() => _SidebarPageState();
}

class _SidebarPageState extends State<SidebarPage> {
  Object _selected = 'today';
  bool _collapsed = false;
  int _folders = 2;

  @override
  Widget build(BuildContext context) {
    final chrome = Oito2ChromeColors.maybeOf(context);
    return DocPage(
      title: 'Sidebar',
      description:
          'The sidebar of the oito2 frame: entries in sections, a pill on '
          'the selected one, a fixed header and footer, and an icon-only '
          'form.',
      source: 'lib/src/pages/sidebar_page.dart',
      children: [
        ExamplePanel(
          region: 'preview',
          child: SizedBox(
            width: 560,
            height: 460,
            child: Oito2BorderContainer(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // #region preview
                  Oito2Sidebar(
                    collapsed: _collapsed,
                    selected: _selected,
                    onSelected: (id) => setState(() => _selected = id),
                    header: Row(
                      children: [
                        Oito2SidebarToggleButton(
                          collapsed: _collapsed,
                          onPressed: () =>
                              setState(() => _collapsed = !_collapsed),
                        ),
                        const Text('Planner'),
                      ],
                    ),
                    collapsedHeader: Oito2SidebarToggleButton(
                      collapsed: _collapsed,
                      onPressed: () => setState(() => _collapsed = !_collapsed),
                    ),
                    sections: [
                      const Oito2SidebarSection(
                        items: [
                          Oito2SidebarItem(
                            id: 'today',
                            icon: Icon(LucideIcons.sun),
                            label: 'Today',
                            count: 4,
                          ),
                          Oito2SidebarItem(
                            id: 'upcoming',
                            icon: Icon(LucideIcons.calendar_days),
                            label: 'Upcoming',
                          ),
                          Oito2SidebarItem(
                            id: 'notes',
                            icon: Icon(LucideIcons.notebook_pen),
                            label: 'Notes',
                          ),
                        ],
                      ),
                      Oito2SidebarSection(
                        title: 'Folders',
                        collapsible: true,
                        onAdd: () => setState(() => _folders++),
                        items: [
                          for (var i = 1; i <= _folders; i++)
                            Oito2SidebarItem(
                              id: 'folder $i',
                              icon: const Icon(LucideIcons.folder),
                              label: 'Folder $i',
                              count: i == 1 ? 12 : null,
                            ),
                        ],
                      ),
                    ],
                    footer: const Oito2SidebarSection(
                      items: [
                        Oito2SidebarItem(
                          id: 'trash',
                          icon: Icon(LucideIcons.trash),
                          label: 'Trash',
                        ),
                        Oito2SidebarItem(
                          id: 'settings',
                          icon: Icon(LucideIcons.settings),
                          label: 'Settings',
                        ),
                      ],
                    ),
                  ),
                  // #endregion
                  Expanded(
                    child: ColoredBox(
                      color: chrome?.frame ?? Colors.transparent,
                      child: Padding(
                        padding: const EdgeInsets.all(Oito2Spacing.sm),
                        child: Oito2Island(
                          child: Center(child: Text('$_selected')),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const DocHeading('Usage'),
        const DocText(
          'List the entries as `Oito2SidebarItem`s inside '
          '`Oito2SidebarSection`s. The sidebar is controlled: pass the '
          '`selected` id and update it in `onSelected`. A section with a '
          '`title` shows it small above its entries; `collapsible` lets a '
          'click on the title hide them, and `onAdd` adds a "+" button. '
          'Sections without a title are set apart by a divider. The '
          '`footer` section stays at the bottom while the others scroll.',
        ),
        const DocCode("import 'package:oito2_ui/oito2_ui.dart';"),
        const DocText(
          '`collapsed` narrows the sidebar to the icons, with the label as '
          'a tooltip and the count as a badge; `collapsedHeader` replaces '
          'the `header` then. `Oito2SidebarToggleButton` collapses and '
          'expands it from the frame bar. The sidebar takes the frame color '
          'of `Oito2ChromeColors`; on narrow windows and touch platforms, '
          'put it in a `Drawer`.',
        ),
        const DocHeading('Accessibility'),
        const DocText(
          'Each entry is a button named by its label, with the count as its '
          'value, and the selected one is reported as selected. A '
          'collapsible title is a button that reports whether the section '
          'is expanded; other titles are headings.',
        ),
        const DocHeading('Keyboard', level: 3),
        const DocTable(
          header: ['Key', 'Action'],
          rows: [
            ['`Tab`', 'Moves the focus to the next entry or title.'],
            [
              '`Enter` / `Space`',
              'Selects the focused entry, or opens or closes the section.',
            ],
          ],
        ),
        ...apiReferenceWidgets([
          'Oito2Sidebar',
          'Oito2SidebarSection',
          'Oito2SidebarItem',
          'Oito2SidebarToggleButton',
        ]),
      ],
    );
  }
}
