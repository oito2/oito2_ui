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

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui_themes/oito2_ui_themes.dart';

/// How the showcase sizes its controls.
enum ShowcaseDensity {
  /// Follows the platform the app runs on.
  auto,

  /// Pointer-sized controls, as on desktop platforms.
  desktop,

  /// Touch-sized controls, as on phones and tablets.
  touch,
}

/// The font of the showcase text, to compare the bundled Inter with other
/// fonts.
enum ShowcaseFont {
  /// Inter, the font the kit bundles.
  inter,

  /// Noto Sans, bundled by the showcase and loaded when selected.
  notoSans,

  /// The system sans-serif font.
  system;

  /// The font family name the theme uses.
  String get family => switch (this) {
    inter => Oito2Typography.fontFamily,
    notoSans => _notoSansFamily,
    system => 'sans-serif',
  };

  static const _notoSansFamily = 'Showcase Noto Sans';
  static Future<void>? _notoSans;

  /// Loads the font files when the font needs them; completes at once for
  /// the others. Noto Sans loads once, and its license joins the license
  /// page.
  Future<void> load() {
    if (this != notoSans) return Future.value();
    return _notoSans ??= () async {
      const dir = 'assets/fonts/noto_sans';
      final loader = FontLoader(_notoSansFamily);
      for (final name in ['Regular', 'Italic', 'Medium', 'SemiBold', 'Bold']) {
        loader.addFont(rootBundle.load('$dir/NotoSans-$name.ttf'));
      }
      await loader.load();
      LicenseRegistry.addLicense(() async* {
        yield LicenseEntryWithLineBreaks(const [
          'Noto Sans',
        ], await rootBundle.loadString('$dir/OFL.txt'));
      });
    }();
  }
}

/// The user-selected appearance and layout of the showcase.
@immutable
class ShowcaseOptions {
  /// Creates showcase options.
  const ShowcaseOptions({
    this.themeMode = ThemeMode.system,
    this.preset,
    this.accent = Oito2AccentColor.fallback,
    this.followSystemAccent = false,
    this.highContrast = false,
    this.compactMode = false,
    this.rtl = false,
    this.locale,
    this.density = ShowcaseDensity.auto,
    this.roundness,
    this.spacing,
    this.decoration = Oito2DecorationMode.auto,
    this.font = ShowcaseFont.inter,
  });

  /// Light, dark or system brightness for the base scheme. Presets have a
  /// fixed brightness and ignore it.
  final ThemeMode themeMode;

  /// The selected preset, or null for the oito2 base scheme.
  final Oito2ThemePreset? preset;

  /// The accent color of the base scheme.
  final Oito2AccentColor accent;

  /// Whether the base scheme follows the system accent color, falling back
  /// to [accent] when the system reports none.
  final bool followSystemAccent;

  /// Whether the colors force high contrast, on top of the system
  /// preference.
  final bool highContrast;

  /// Whether the pages are listed in a navigation rail instead of a
  /// master-detail list.
  final bool compactMode;

  /// Whether the showcase is laid out right to left.
  final bool rtl;

  /// The app language, or null to follow the system.
  final Locale? locale;

  /// How the controls are sized.
  final ShowcaseDensity density;

  /// The corner roundness, or null to follow the system, which only COSMIC
  /// reports, then [Oito2Roundness.round].
  final Oito2Roundness? roundness;

  /// The roundness the theme uses with [system].
  Oito2Roundness roundnessFor(Oito2SystemSettings system) =>
      roundness ?? system.roundness ?? Oito2Roundness.round;

  /// The spacing density, or null to follow the system, which only COSMIC
  /// reports, then [Oito2Density.standard].
  final Oito2Density? spacing;

  /// The spacing density the theme uses with [system].
  Oito2Density spacingFor(Oito2SystemSettings system) =>
      spacing ?? system.density ?? Oito2Density.standard;

  /// Who draws the window's title bar and borders, applied to a native
  /// window whose controller is an [Oito2WindowDecorator].
  final Oito2DecorationMode decoration;

  /// The font of the text.
  final ShowcaseFont font;

  /// The platform the theme is built for: [system], or a desktop or touch
  /// platform when [density] forces one.
  Oito2Platform platformFor(Oito2Platform system) => switch (density) {
    ShowcaseDensity.auto => system,
    ShowcaseDensity.desktop when system.usesTouchInput => Oito2Platform(
      targetPlatform: TargetPlatform.linux,
      isWeb: system.isWeb,
    ),
    ShowcaseDensity.touch when !system.usesTouchInput => Oito2Platform(
      targetPlatform: TargetPlatform.android,
      isWeb: system.isWeb,
    ),
    _ => system,
  };

  /// The accent the base scheme uses with [system]: the system accent
  /// when [followSystemAccent] is on and the system reports one, otherwise
  /// [accent].
  Color accentFor(Oito2SystemSettings system) =>
      (followSystemAccent ? system.accentColor : null) ?? accent.color;

  /// The theme mode the app applies: the preset's brightness when a
  /// preset is selected, otherwise [themeMode].
  ThemeMode get effectiveThemeMode => switch (preset) {
    null => themeMode,
    final preset => preset.isDark ? ThemeMode.dark : ThemeMode.light,
  };

  /// The resolved colors for [brightness] with the [system] accent and
  /// contrast preferences.
  Oito2ColorTheme colorsFor(Brightness brightness, Oito2SystemSettings system) {
    final contrast = highContrast || system.highContrast;
    if (preset case final preset?) {
      return Oito2ColorTheme.fromRoles(preset.roles, highContrast: contrast);
    }
    final color = accentFor(system);
    return brightness == Brightness.dark
        ? Oito2ColorTheme.dark(accent: color, highContrast: contrast)
        : Oito2ColorTheme.light(accent: color, highContrast: contrast);
  }

  /// Returns a copy with the given fields replaced. Pass [clearPreset] to
  /// return to the base scheme, [clearLocale] to follow the system
  /// language, [clearRoundness] to follow the system roundness and
  /// [clearSpacing] to follow the system density.
  ShowcaseOptions copyWith({
    ThemeMode? themeMode,
    Oito2ThemePreset? preset,
    bool clearPreset = false,
    Oito2AccentColor? accent,
    bool? followSystemAccent,
    bool? highContrast,
    bool? compactMode,
    bool? rtl,
    Locale? locale,
    bool clearLocale = false,
    ShowcaseDensity? density,
    Oito2Roundness? roundness,
    bool clearRoundness = false,
    Oito2Density? spacing,
    bool clearSpacing = false,
    Oito2DecorationMode? decoration,
    ShowcaseFont? font,
  }) {
    return ShowcaseOptions(
      themeMode: themeMode ?? this.themeMode,
      preset: clearPreset ? null : preset ?? this.preset,
      accent: accent ?? this.accent,
      followSystemAccent: followSystemAccent ?? this.followSystemAccent,
      highContrast: highContrast ?? this.highContrast,
      compactMode: compactMode ?? this.compactMode,
      rtl: rtl ?? this.rtl,
      locale: clearLocale ? null : locale ?? this.locale,
      density: density ?? this.density,
      roundness: clearRoundness ? null : roundness ?? this.roundness,
      spacing: clearSpacing ? null : spacing ?? this.spacing,
      decoration: decoration ?? this.decoration,
      font: font ?? this.font,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ShowcaseOptions &&
      other.themeMode == themeMode &&
      other.preset == preset &&
      other.accent == accent &&
      other.followSystemAccent == followSystemAccent &&
      other.highContrast == highContrast &&
      other.compactMode == compactMode &&
      other.rtl == rtl &&
      other.locale == locale &&
      other.density == density &&
      other.roundness == roundness &&
      other.spacing == spacing &&
      other.decoration == decoration &&
      other.font == font;

  @override
  int get hashCode => Object.hash(
    themeMode,
    preset,
    accent,
    followSystemAccent,
    highContrast,
    compactMode,
    rtl,
    locale,
    density,
    roundness,
    spacing,
    decoration,
    font,
  );
}

/// Holds the showcase options and notifies listeners when they change.
class ShowcaseController extends ValueNotifier<ShowcaseOptions> {
  /// Creates a controller with [initial] options.
  ShowcaseController([super.initial = const ShowcaseOptions()]);

  /// Replaces the options with the result of [change].
  void update(ShowcaseOptions Function(ShowcaseOptions options) change) =>
      value = change(value);
}
