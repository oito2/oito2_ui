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

import '../l10n/oito2_localizations.dart';
import '../theme/appearance_preferences.dart';
import '../theme/extensions/spacing_theme.dart';
import '../tokens/colors.dart';
import '../tokens/geometry.dart';
import '../window/window_controller.dart';
import '../window/window_decoration.dart';
import 'containers.dart';
import 'controls.dart';
import 'toggles.dart';
import 'touch_target.dart';
import 'widget_helpers.dart';

/// A titled group of settings rows, as in preference pages: a [title]
/// above a bordered list of [children] separated by dividers.
///
/// The children are usually [Oito2PreferencesRow]s, or [Oito2Tile]s for
/// rows with a switch or rows that open something.
class Oito2PreferencesGroup extends StatelessWidget {
  /// Creates a preferences group.
  const Oito2PreferencesGroup({
    super.key,
    required this.title,
    required this.children,
  });

  /// The group title, usually a [Text]; a header for assistive
  /// technologies.
  final Widget title;

  /// The rows, in order.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final spacing = Oito2SpacingTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: spacing.xs,
            bottom: spacing.sm,
          ),
          child: Semantics(
            header: true,
            child: DefaultTextStyle.merge(
              style: Theme.of(context).textTheme.titleMedium,
              child: title,
            ),
          ),
        ),
        Oito2TileList(children: children),
      ],
    );
  }
}

/// A row of an [Oito2PreferencesGroup]: a [title], with an optional
/// [subtitle], and a [control] at the end, such as a segmented button.
///
/// When the title and the control don't fit side by side, the control
/// moves below the title. The row is read as one group.
class Oito2PreferencesRow extends StatelessWidget {
  /// Creates a preferences row.
  const Oito2PreferencesRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.control,
  });

  /// The setting name, usually a [Text].
  final Widget title;

  /// A line below the title, usually a [Text].
  final Widget? subtitle;

  /// The control that changes the setting.
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = Oito2SpacingTheme.of(context);
    final subtitle = this.subtitle;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        DefaultTextStyle.merge(style: theme.textTheme.bodyLarge, child: title),
        if (subtitle != null)
          DefaultTextStyle.merge(
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            child: subtitle,
          ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.lg,
          vertical: spacing.md,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: spacing.lg,
          runSpacing: spacing.sm,
          children: [text, control],
        ),
      ),
    );
  }
}

/// A panel that edits [Oito2AppearancePreferences]: the light or dark
/// style and high contrast, the accent color, the corner roundness and
/// the spacing, and the window decorations, in [Oito2PreferencesGroup]s.
///
/// The panel is controlled: it shows [value] and reports every change to
/// [onChanged]. The spacing row shows only on pointer platforms, since
/// touch platforms always use the standard spacing, and the window group
/// only when the controller of the closest [Oito2WindowScope] is an
/// [Oito2WindowDecorator]. [extraSections] come after the groups, such as
/// app settings in [Oito2PreferencesGroup]s. The strings come from
/// [Oito2Localizations].
///
/// The panel doesn't scroll; put it in a scroll view.
class Oito2AppearancePanel extends StatelessWidget {
  /// Creates an appearance panel.
  const Oito2AppearancePanel({
    super.key,
    required this.value,
    required this.onChanged,
    this.extraSections = const [],
  });

  /// The preferences shown.
  final Oito2AppearancePreferences value;

  /// Called with the preferences after each change.
  final ValueChanged<Oito2AppearancePreferences> onChanged;

  /// Widgets after the appearance groups, in order.
  final List<Widget> extraSections;

  @override
  Widget build(BuildContext context) {
    final strings = Oito2Localizations.of(context);
    final spacing = Oito2SpacingTheme.of(context);
    final decorator = Oito2WindowScope.maybeOf(context) is Oito2WindowDecorator;
    final touch = padsTapTargets(context);

    Widget choice<T>(
      List<(T, String)> choices,
      T selected,
      ValueChanged<T> select,
    ) => SegmentedButton<T>(
      showSelectedIcon: false,
      segments: [
        for (final (value, label) in choices)
          ButtonSegment(value: value, label: Text(label)),
      ],
      selected: {selected},
      onSelectionChanged: (values) => select(values.single),
    );

    Widget switchRow(String title, bool on, ValueChanged<bool> change) =>
        Oito2Tile(
          title: Text(title),
          trailing: Oito2Switch(value: on, onChanged: change),
          onTap: () => change(!on),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: spacing.xl,
      children: [
        Oito2PreferencesGroup(
          title: Text(strings.appearanceStyle),
          children: [
            Oito2PreferencesRow(
              title: Text(strings.appearanceMode),
              control: choice<ThemeMode>(
                [
                  (ThemeMode.system, strings.appearanceSystem),
                  (ThemeMode.light, strings.appearanceLight),
                  (ThemeMode.dark, strings.appearanceDark),
                ],
                value.themeMode,
                (mode) => onChanged(value.copyWith(themeMode: mode)),
              ),
            ),
            switchRow(
              strings.appearanceHighContrast,
              value.highContrast,
              (on) => onChanged(value.copyWith(highContrast: on)),
            ),
          ],
        ),
        Oito2PreferencesGroup(
          title: Text(strings.appearanceAccentColor),
          children: [
            Padding(
              padding: EdgeInsets.all(spacing.lg),
              child: Wrap(
                // On touch platforms each disk takes a 48-pixel target,
                // which keeps them apart.
                spacing: touch ? 0 : spacing.md,
                runSpacing: touch ? 0 : spacing.md,
                children: [
                  for (final accent in Oito2AccentColor.values)
                    Oito2TouchTarget(
                      mergeSemantics: true,
                      child: Oito2ColorDisk(
                        color: accent.color,
                        size: Oito2Sizes.iconSizeLarge + 4,
                        label: strings.accentName(accent),
                        selected: value.accent == accent,
                        // The disks pick the fallback while the system
                        // accent comes first, so they stay enabled.
                        onPressed: () =>
                            onChanged(value.copyWith(accent: accent)),
                      ),
                    ),
                ],
              ),
            ),
            switchRow(
              strings.appearanceSystemAccent,
              value.followSystemAccent,
              (on) => onChanged(value.copyWith(followSystemAccent: on)),
            ),
          ],
        ),
        Oito2PreferencesGroup(
          title: Text(strings.appearanceShapes),
          children: [
            Oito2PreferencesRow(
              title: Text(strings.appearanceCorners),
              control: choice<Oito2Roundness?>(
                [
                  (null, strings.appearanceSystem),
                  (Oito2Roundness.round, strings.appearanceRound),
                  (
                    Oito2Roundness.slightlyRound,
                    strings.appearanceSlightlyRound,
                  ),
                  (Oito2Roundness.square, strings.appearanceSquare),
                ],
                value.roundness,
                (roundness) => onChanged(
                  roundness == null
                      ? value.copyWith(clearRoundness: true)
                      : value.copyWith(roundness: roundness),
                ),
              ),
            ),
            if (!touch)
              Oito2PreferencesRow(
                title: Text(strings.appearanceSpacing),
                control: choice<Oito2Density?>(
                  [
                    (null, strings.appearanceSystem),
                    (Oito2Density.compact, strings.appearanceCompact),
                    (Oito2Density.standard, strings.appearanceStandard),
                    (Oito2Density.spacious, strings.appearanceSpacious),
                  ],
                  value.density,
                  (density) => onChanged(
                    density == null
                        ? value.copyWith(clearDensity: true)
                        : value.copyWith(density: density),
                  ),
                ),
              ),
          ],
        ),
        if (decorator)
          Oito2PreferencesGroup(
            title: Text(strings.appearanceWindow),
            children: [
              Oito2PreferencesRow(
                title: Text(strings.appearanceDecoration),
                control: choice<Oito2DecorationMode>(
                  [
                    (Oito2DecorationMode.auto, strings.appearanceAutomatic),
                    (
                      Oito2DecorationMode.clientSide,
                      strings.appearanceDecorationApp,
                    ),
                    (
                      Oito2DecorationMode.serverSide,
                      strings.appearanceDecorationSystem,
                    ),
                  ],
                  value.decoration,
                  (mode) => onChanged(value.copyWith(decoration: mode)),
                ),
              ),
            ],
          ),
        ...extraSections,
      ],
    );
  }
}
