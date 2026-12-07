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
import '../widgets/preview_window_controller.dart';

/// Shows the five zones of an oito2 app in a miniature window built only
/// from kit widgets: the title bar, the sidebar, the content island, the
/// collapsible context panel and the status bar.
class AppSkeletonPage extends StatefulWidget {
  /// Creates the app skeleton page.
  const AppSkeletonPage({super.key});

  @override
  State<AppSkeletonPage> createState() => _AppSkeletonPageState();
}

class _AppSkeletonPageState extends State<AppSkeletonPage> {
  final _preview = PreviewWindowController();
  bool _sidebarCollapsed = false;
  bool _contextCollapsed = false;
  Object _selected = 'today';

  @override
  void dispose() {
    _preview.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chrome = Oito2ChromeColors.maybeOf(context);
    final frame = chrome?.frame ?? Theme.of(context).colorScheme.surface;
    final spacing = Oito2SpacingTheme.of(context);
    return DocPage(
      title: 'App Skeleton',
      description:
          'The five zones of an oito2 app, built only from kit widgets: the '
          'title bar, the sidebar, the content, the context panel and the '
          'status bar.',
      source: 'lib/src/pages/app_skeleton_page.dart',
      children: [
        ExamplePanel(
          region: 'preview',
          child: Container(
            width: 760,
            height: 460,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: Oito2ShapeTheme.of(context).mAll,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: Oito2ShapeTheme.of(context).mAll,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            // #region preview
            child: ColoredBox(
              color: frame,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. The title bar on the frame color.
                  Oito2TitleBar(
                    controller: _preview,
                    isDraggable: false,
                    backgroundColor: frame,
                    border: BorderSide.none,
                    interactiveTitle: true,
                    leading: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Oito2SidebarToggleButton(
                          collapsed: _sidebarCollapsed,
                          onPressed: () => setState(
                            () => _sidebarCollapsed = !_sidebarCollapsed,
                          ),
                        ),
                        Oito2MenuBar(
                          children: [
                            for (final menu in ['File', 'Edit', 'View'])
                              SubmenuButton(
                                menuChildren: [
                                  MenuItemButton(
                                    onPressed: () {},
                                    child: const Text('Item'),
                                  ),
                                ],
                                child: Text(menu),
                              ),
                          ],
                        ),
                      ],
                    ),
                    title: Oito2CommandSearchButton(
                      maxWidth: 260,
                      onPressed: () {},
                    ),
                  ),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 2. The sidebar on the frame.
                        Oito2Sidebar(
                          collapsed: _sidebarCollapsed,
                          width: 200,
                          selected: _selected,
                          onSelected: (id) => setState(() => _selected = id),
                          sections: const [
                            Oito2SidebarSection(
                              items: [
                                Oito2SidebarItem(
                                  id: 'today',
                                  icon: Icon(LucideIcons.sun),
                                  label: 'Today',
                                  count: 2,
                                ),
                                Oito2SidebarItem(
                                  id: 'calendar',
                                  icon: Icon(LucideIcons.calendar),
                                  label: 'Calendar',
                                ),
                              ],
                            ),
                          ],
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: spacing.sm,
                              bottom: spacing.sm,
                            ),
                            // 4. The context panel, which collapses.
                            child: Oito2PanedView(
                              paneSide: Oito2PaneSide.end,
                              initialPaneSize: 200,
                              minPaneSize: 160,
                              minPageSize: 240,
                              collapsed: _contextCollapsed,
                              onCollapsedChanged: (collapsed) =>
                                  setState(() => _contextCollapsed = collapsed),
                              // 3. The content island.
                              page: Padding(
                                padding: EdgeInsetsDirectional.only(
                                  end: _contextCollapsed ? 0 : spacing.xs,
                                ),
                                child: Oito2Island(
                                  padding: EdgeInsets.all(spacing.lg),
                                  child: Align(
                                    alignment: AlignmentDirectional.topStart,
                                    child: Oito2PageHeader(
                                      title: const Text('Today'),
                                      subtitle: const Text('2 tasks'),
                                      actions: [
                                        Oito2IconButton(
                                          icon: Icon(
                                            _contextCollapsed
                                                ? LucideIcons.panel_right_open
                                                : LucideIcons.panel_right_close,
                                          ),
                                          tooltip: _contextCollapsed
                                              ? 'Show details'
                                              : 'Hide details',
                                          onPressed: () => setState(
                                            () => _contextCollapsed =
                                                !_contextCollapsed,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              pane: Padding(
                                padding: EdgeInsetsDirectional.only(
                                  start: spacing.xs,
                                ),
                                child: Oito2Island(
                                  padding: EdgeInsets.all(spacing.lg),
                                  child: const Align(
                                    alignment: AlignmentDirectional.topStart,
                                    child: Text('Details'),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 5. The status bar.
                  const Oito2StatusBar(
                    start: [Text('Synced')],
                    end: [Text('Work week')],
                  ),
                ],
              ),
            ),
            // #endregion
          ),
        ),
        const DocHeading('The five zones'),
        const DocText(
          'An oito2 app puts its content on islands over a frame, in five '
          'zones. The kit gives the pieces and the app arranges them, as in '
          'the window above; the Adaptive Layout guide describes the frame '
          'and the islands.',
        ),
        const DocTable(
          header: ['Zone', 'Widgets'],
          rows: [
            [
              'Title bar',
              '`Oito2WindowTitleBar` on the frame color, with '
                  '`Oito2SidebarToggleButton`, `Oito2MenuBar` and '
                  '`Oito2CommandSearchButton`',
            ],
            ['Sidebar', '`Oito2Sidebar`, 220 px, 56 px when collapsed'],
            ['Content', '`Oito2Island` with an `Oito2PageHeader`'],
            [
              'Context panel',
              '`Oito2PanedView` with `collapsed` and `onCollapsedChanged`, '
                  'its pane an `Oito2Island`',
            ],
            ['Status bar', '`Oito2StatusBar`, 26 px'],
          ],
        ),
        const DocNote(
          'The divider between the content and the context panel collapses '
          'the panel on a double click, Enter or Space, or when dragged '
          'past half of its minimum size; the button in the page header '
          'does the same. On touch platforms the status bar shows nothing.',
        ),
        ...apiReferenceWidgets(['Oito2StatusBar']),
      ],
    );
  }
}
