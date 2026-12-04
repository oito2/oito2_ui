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

/// Documents [Oito2Island] and [Oito2PageHeader] on the frame color.
class IslandPage extends StatelessWidget {
  /// Creates the island page.
  const IslandPage({super.key});

  @override
  Widget build(BuildContext context) {
    final chrome = Oito2ChromeColors.maybeOf(context);
    return DocPage(
      title: 'Island',
      description:
          'The content cards of the oito2 frame, with a page header of a '
          'large title, a subtitle and pill controls.',
      source: 'lib/src/pages/island_page.dart',
      children: [
        ExamplePanel(
          region: 'preview',
          child: SizedBox(
            width: 640,
            height: 300,
            child: ColoredBox(
              color: chrome?.frame ?? Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.all(Oito2Spacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Oito2Spacing.sm,
                  children: [
                    // #region preview
                    Expanded(
                      child: Oito2Island(
                        padding: const EdgeInsets.all(Oito2Spacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: Oito2Spacing.lg,
                          children: [
                            Oito2PageHeader(
                              title: const Text('Today'),
                              subtitle: const Text('Thursday, October 29'),
                              actions: [
                                OutlinedButton(
                                  onPressed: () {},
                                  child: const Text('Today'),
                                ),
                                Oito2IconButton(
                                  icon: const Icon(LucideIcons.chevron_left),
                                  tooltip: 'Previous day',
                                  onPressed: () {},
                                ),
                                Oito2IconButton(
                                  icon: const Icon(LucideIcons.chevron_right),
                                  tooltip: 'Next day',
                                  onPressed: () {},
                                ),
                              ],
                            ),
                            const Row(
                              spacing: Oito2Spacing.sm,
                              children: [
                                Text('Reply to Anna'),
                                Oito2StatusPill(
                                  label: 'Work',
                                  type: Oito2InfoType.information,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // #endregion
                    const SizedBox(
                      width: 180,
                      child: Oito2Island(
                        padding: EdgeInsets.all(Oito2Spacing.lg),
                        child: Oito2PageHeader(title: Text('Inbox')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const DocHeading('Usage'),
        const DocText(
          'In the oito2 frame, the main content and the optional context '
          'panel are `Oito2Island`s: cards with the `l` radius of the shape '
          'theme on the frame color, apart from each other and from the '
          'frame edges by a gap, usually the `sm` step of the spacing '
          'theme. `Oito2ChromeColors.frame` and `island` give the two '
          'colors: in a light scheme a gray frame around light islands, in '
          'a dark one a frame darker than the islands.',
        ),
        const DocCode("import 'package:oito2_ui/oito2_ui.dart';"),
        const DocText(
          '`Oito2PageHeader` opens the page inside an island: a `title` in '
          'the page title style, an optional `subtitle` such as a date or a '
          'count, `leading` widgets such as back and forward buttons or a '
          'breadcrumb, and `actions` at the end, such as pill buttons.',
        ),
        const DocHeading('Accessibility'),
        const DocText(
          'The page header title is a heading for assistive technologies.',
        ),
        ...apiReferenceWidgets(['Oito2Island', 'Oito2PageHeader']),
      ],
    );
  }
}
