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

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import '../docs/doc_widgets.dart';

/// Documents [Oito2AppearancePanel], [Oito2AppearancePreferences],
/// [Oito2PreferencesGroup] and [Oito2PreferencesRow].
class AppearancePanelPage extends StatefulWidget {
  /// Creates the appearance panel page.
  const AppearancePanelPage({super.key});

  @override
  State<AppearancePanelPage> createState() => _AppearancePanelPageState();
}

class _AppearancePanelPageState extends State<AppearancePanelPage> {
  // #region state
  var _appearance = const Oito2AppearancePreferences();
  // #endregion
  var _notifications = true;

  @override
  Widget build(BuildContext context) {
    return DocPage(
      title: 'Appearance Panel',
      description:
          'A settings panel for the light or dark style, high contrast, the '
          'accent color, the corners, the spacing and the window '
          'decorations, with room for the app\'s own settings.',
      source: 'lib/src/pages/appearance_panel_page.dart',
      children: [
        ExamplePanel(
          regions: const ['state', 'preview'],
          child: SizedBox(
            width: 600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Oito2Spacing.lg,
              children: [
                // #region preview
                Oito2AppearancePanel(
                  value: _appearance,
                  onChanged: (value) => setState(() => _appearance = value),
                ),
                // #endregion
                Oito2BorderContainer(
                  padding: const EdgeInsets.all(Oito2Spacing.md),
                  child: Text(
                    jsonEncode(_appearance.toJson()),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        const DocHeading('Usage'),
        const DocText(
          '`Oito2AppearancePanel` is controlled: it shows `value` and reports '
          'each change to `onChanged`. Keep the `Oito2AppearancePreferences` '
          'in the app state, build the themes with '
          '`Oito2Theme.fromPreferences`, give `themeMode` to the '
          '`MaterialApp` and the decoration to `Oito2WindowScope`. The '
          'defaults follow the system: its style, contrast, roundness and '
          'density, the last two reported only by COSMIC.',
        ),
        const DocCode("import 'package:oito2_ui/oito2_ui.dart';"),
        const DocCode('''Oito2WindowScope(
  controller: windowController,
  decorationMode: appearance.decoration,
  child: MaterialApp(
    theme: Oito2Theme.fromPreferences(
      appearance,
      Oito2SystemScope.of(context),
      brightness: Brightness.light,
    ),
    darkTheme: Oito2Theme.fromPreferences(
      appearance,
      Oito2SystemScope.of(context),
      brightness: Brightness.dark,
    ),
    themeMode: appearance.themeMode,
    home: home,
  ),
)'''),
        const DocNote(
          'The panel doesn\'t scroll: put it in a scroll view, such as the '
          'body of a settings page or dialog.',
        ),
        const DocHeading('Examples'),
        const DocHeading('App settings', level: 3),
        const DocText(
          '`extraSections` come after the appearance groups. '
          '`Oito2PreferencesGroup` gives them the same look: a title over '
          'a bordered list of rows. `Oito2PreferencesRow` puts a control at '
          'the end of its title, or below it when they don\'t fit side by '
          'side; `Oito2Tile` serves rows with a switch.',
        ),
        ExamplePanel(
          region: 'extra',
          child: SizedBox(
            width: 600,
            // #region extra
            child: Oito2PreferencesGroup(
              title: const Text('Notifications'),
              children: [
                Oito2Tile(
                  title: const Text('Show notifications'),
                  trailing: Oito2Switch(
                    value: _notifications,
                    onChanged: (on) => setState(() => _notifications = on),
                  ),
                  onTap: () => setState(() => _notifications = !_notifications),
                ),
                Oito2PreferencesRow(
                  title: const Text('Sound'),
                  subtitle: const Text('Played with each notification'),
                  control: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 0, label: Text('None')),
                      ButtonSegment(value: 1, label: Text('Chime')),
                      ButtonSegment(value: 2, label: Text('Bell')),
                    ],
                    selected: const {1},
                    onSelectionChanged: (_) {},
                  ),
                ),
              ],
            ),
            // #endregion
          ),
        ),
        const DocHeading('Saving the preferences', level: 3),
        const DocText(
          'The kit doesn\'t store the preferences. `toJson` gives a map of '
          'plain values and `Oito2AppearancePreferences.fromJson` reads it '
          'back; unknown or missing values take their defaults, so '
          'preferences saved by another version still load.',
        ),
        const DocCode('''final saved = jsonEncode(appearance.toJson());
final loaded = Oito2AppearancePreferences.fromJson(
  jsonDecode(saved) as Map<String, Object?>,
);'''),
        const DocHeading('Platforms', level: 3),
        const DocText(
          'The spacing row shows only on pointer platforms: touch platforms '
          'always use the standard spacing. The window group shows only '
          'when the controller of the closest `Oito2WindowScope` is an '
          '`Oito2WindowDecorator`, such as the one of `oito2_ui_window` on '
          'Linux.',
        ),
        const DocHeading('Accessibility'),
        const DocText(
          'Group titles are headers for assistive technologies. Each '
          'choice is a segmented button whose segments read their labels '
          'and selected state, the accent disks read their color names, and '
          'the switch rows toggle from the whole row. The strings come from '
          '`Oito2Localizations`, in English and Brazilian Portuguese.',
        ),
        const DocHeading('Keyboard', level: 3),
        const DocTable(
          header: ['Key', 'Action'],
          rows: [
            ['`Tab`', 'Moves the focus to the next choice, disk or switch.'],
            ['`Space` / `Enter`', 'Selects the focused choice or disk.'],
          ],
        ),
        ...apiReferenceWidgets([
          'Oito2AppearancePanel',
          'Oito2AppearancePreferences',
          'Oito2PreferencesGroup',
          'Oito2PreferencesRow',
        ]),
      ],
    );
  }
}
