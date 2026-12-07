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

/// Documents [Oito2StatusBar] at the bottom of a miniature window.
class StatusBarPage extends StatelessWidget {
  /// Creates the status bar page.
  const StatusBarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final chrome = Oito2ChromeColors.maybeOf(context);
    final touch =
        Theme.of(context).materialTapTargetSize == MaterialTapTargetSize.padded;
    return DocPage(
      title: 'Status Bar',
      description:
          'The thin bar at the bottom of a window, with the state of the '
          'document or the app at the start and details such as the cursor '
          'position at the end.',
      source: 'lib/src/pages/status_bar_page.dart',
      children: [
        if (touch)
          const DocNote(
            'Status bars show nothing on touch platforms; open this page on '
            'a desktop or in a browser to see the bar.',
          ),
        ExamplePanel(
          region: 'preview',
          child: SizedBox(
            width: 560,
            height: 160,
            child: ColoredBox(
              color: chrome?.frame ?? Colors.transparent,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: Center(child: Text('Page'))),
                  // #region preview
                  Oito2StatusBar(
                    start: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: Oito2Spacing.xs,
                        children: [
                          Icon(LucideIcons.circle_check),
                          Text('Saved'),
                        ],
                      ),
                      Text('3 changes synced'),
                    ],
                    end: [Text('Ln 12, Col 4'), Text('UTF-8')],
                  ),
                  // #endregion
                ],
              ),
            ),
          ),
        ),
        const DocHeading('Usage'),
        const DocText(
          'Place `Oito2StatusBar` at the bottom of the window, below the '
          'sidebar and the islands. `start` holds the state of the document '
          'or the app, such as whether it is saved or connected; `end` holds '
          'details such as the cursor position, the encoding or a zoom '
          'level. The bar is 26 pixels tall (`Oito2Sizes.statusBarHeight`), '
          'has the frame color and a thin line along its top, and sets its '
          'text in the small label style. When the window is narrow, the '
          'start items give way to the end items and their text ends with '
          'an ellipsis.',
        ),
        const DocCode("import 'package:oito2_ui/oito2_ui.dart';"),
        const DocNote(
          'On touch platforms the bar shows nothing, so the app can keep it '
          'in its layout everywhere. Put what it says somewhere else there, '
          'such as in a page header or a menu.',
        ),
        const DocHeading('Accessibility'),
        const DocText(
          'The bar is one group for assistive technologies, and each item '
          'is read on its own. To announce a change, such as a finished '
          'save, also send it with `SemanticsService.sendAnnouncement` or '
          'show a toast.',
        ),
        ...apiReferenceWidgets(['Oito2StatusBar']),
      ],
    );
  }
}
