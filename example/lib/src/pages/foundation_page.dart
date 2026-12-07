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

/// Shows the platform and system settings the showcase runs with.
class FoundationPage extends StatelessWidget {
  /// Creates the foundation page.
  const FoundationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Oito2SystemScope.of(context);
    final platform = settings.platform;
    final layout = settings.windowButtonLayout;
    String names(List<Oito2WindowButton> buttons) =>
        buttons.isEmpty ? '—' : buttons.map((b) => b.name).join(', ');

    final rows = {
      'Target platform': platform.targetPlatform.name,
      'Web': '${platform.isWeb}',
      'Native desktop': '${platform.isDesktopNative}',
      'Native touch': '${platform.isTouch}',
      'Web on touch host': '${platform.isWebTouch}',
      'Visual density': platform.usesTouchInput ? 'standard' : 'comfortable',
      'Desktop environment': settings.desktopEnvironment?.name ?? '—',
      'Window control style': settings.windowControlStyle.name,
      'Leading window buttons': names(layout.leading),
      'Trailing window buttons': names(layout.trailing),
      'Color scheme': settings.colorScheme?.name ?? '— (no preference)',
      'High contrast': '${settings.highContrast}',
      'Roundness': settings.roundness?.name ?? '— (not reported)',
      'Density': settings.density?.name ?? '— (not reported)',
      'Automatic decoration': Oito2DecorationMode.auto
          .resolve(platform: platform, desktop: settings.desktopEnvironment)
          .name,
      'Server-side decorated (applied)': switch (Oito2WindowScope.maybeOf(
        context,
      )) {
        null => '— (no window)',
        final window => '${window.state.value.isServerDecorated}',
      },
      'Accent color': switch (settings.accentColor) {
        null => '— (none reported)',
        final color =>
          '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
      },
      'Reduced motion': switch (settings.reduceMotion) {
        null => '— (unknown)',
        final reduce => '$reduce',
      },
      'Text scale factor': switch (settings.textScaleFactor) {
        null => '— (unknown)',
        final factor => '${_twoDecimals(factor)}×',
      },
      'Cursor size': switch (settings.cursorSize) {
        null => '— (theme default)',
        final size => '$size px',
      },
      'Animations disabled (applied)':
          '${MediaQuery.disableAnimationsOf(context)}',
      'Text scale (applied)':
          '${_twoDecimals(MediaQuery.textScalerOf(context).scale(100) / 100)}×',
    };

    return ListView(
      padding: const EdgeInsets.all(Oito2Spacing.page),
      children: [
        Text(
          'System settings',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: Oito2Spacing.sm),
        Text(
          'Read from the operating system by oito2_ui_settings and kept in '
          'sync while the app runs.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: Oito2Spacing.lg),
        Table(
          columnWidths: const {0: IntrinsicColumnWidth()},
          children: [
            for (final MapEntry(:key, :value) in rows.entries)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      right: Oito2Spacing.xl,
                      bottom: Oito2Spacing.sm,
                    ),
                    child: Text(
                      key,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  SelectableText(value),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Formats [value] with two decimal places.
String _twoDecimals(double value) => value.toStringAsFixed(2);
