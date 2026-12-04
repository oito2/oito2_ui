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

import '../widgets/showcase_widgets.dart';

const _desktops = ['GNOME', 'KDE Plasma', 'Xfce', 'COSMIC', 'Cinnamon'];

/// The Text fields section of the Material theme page: text fields in
/// their states, with decorations, and the Material menus and search
/// that share their look.
class ThemeTextFieldsView extends StatelessWidget {
  /// Creates the text fields section.
  const ThemeTextFieldsView({super.key});

  @override
  Widget build(BuildContext context) {
    Widget field(Widget child) => SizedBox(width: 260, child: child);
    return ListView(
      padding: const EdgeInsets.all(Oito2Spacing.page),
      children: [
        ShowcaseSection(
          'States',
          children: [
            field(
              const Oito2FieldLabel(
                label: 'Name',
                child: TextField(
                  decoration: InputDecoration(hintText: 'Your full name'),
                ),
              ),
            ),
            field(
              const Oito2FieldLabel(
                label: 'Username',
                child: TextField(
                  decoration: InputDecoration(
                    helperText: 'Letters and numbers only',
                  ),
                ),
              ),
            ),
            field(
              const Oito2FieldLabel(
                label: 'E-mail',
                child: TextField(
                  decoration: InputDecoration(
                    errorText: 'Enter a valid address',
                  ),
                ),
              ),
            ),
            field(
              const Oito2FieldLabel(
                label: 'Disabled',
                enabled: false,
                child: TextField(
                  enabled: false,
                  decoration: InputDecoration(hintText: 'Not editable'),
                ),
              ),
            ),
          ],
        ),
        ShowcaseSection(
          'Decorations',
          children: [
            field(
              const TextField(
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: Icon(LucideIcons.search),
                ),
              ),
            ),
            field(
              const Oito2FieldLabel(
                label: 'Password',
                child: TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    suffixIcon: Icon(LucideIcons.eye),
                  ),
                ),
              ),
            ),
            field(
              const Oito2FieldLabel(
                label: 'Price',
                child: TextField(
                  decoration: InputDecoration(
                    prefixText: r'$ ',
                    suffixText: 'USD',
                  ),
                ),
              ),
            ),
            field(
              const Oito2FieldLabel(
                label: 'Title',
                child: TextField(maxLength: 40),
              ),
            ),
          ],
        ),
        ShowcaseSection(
          'Multiline',
          children: [
            field(
              const Oito2FieldLabel(
                label: 'Description',
                child: TextField(minLines: 3, maxLines: 5),
              ),
            ),
          ],
        ),
        ShowcaseSection(
          'Menus and search',
          children: [
            SizedBox(
              width: 220,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Oito2Spacing.xs,
                children: [
                  Oito2FieldLabel(
                    label: 'Desktop',
                    child: DropdownMenu<String>(
                      width: 220,
                      initialSelection: 'GNOME',
                      dropdownMenuEntries: [
                        for (final name in _desktops)
                          DropdownMenuEntry(value: name, label: name),
                      ],
                    ),
                  ),
                  // The Material dropdown keeps its own 4-pixel padding
                  // around the arrow button, which the theme can't change.
                  Text(
                    'Material DropdownMenu: 8 px taller than the other '
                    'fields under the theme. Use Oito2DropdownMenu for the '
                    'field height.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            field(
              Autocomplete<String>(
                optionsBuilder: (value) => _desktops.where(
                  (d) => d.toLowerCase().contains(value.text.toLowerCase()),
                ),
                fieldViewBuilder: (context, controller, focusNode, submit) =>
                    Oito2FieldLabel(
                      label: 'Autocomplete',
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        onSubmitted: (_) => submit(),
                      ),
                    ),
              ),
            ),
            SizedBox(
              width: 300,
              child: SearchAnchor.bar(
                barHintText: 'Search desktops',
                suggestionsBuilder: (context, controller) => [
                  for (final name in _desktops)
                    if (name.toLowerCase().contains(
                      controller.text.toLowerCase(),
                    ))
                      ListTile(
                        title: Text(name),
                        onTap: () => controller.closeView(name),
                      ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
