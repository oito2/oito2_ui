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

import '../foundation/platform_info.dart';
import '../foundation/system_settings.dart';
import '../tokens/geometry.dart';
import '../tokens/typography.dart';
import '../window/title_bar_theme.dart';
import 'appearance_preferences.dart';
import 'color_theme.dart';
import 'components/bar_controls.dart';
import 'components/buttons.dart';
import 'components/component_context.dart';
import 'components/inputs.dart';
import 'components/menus.dart';
import 'components/navigation.dart';
import 'components/selection.dart';
import 'components/surfaces.dart';
import 'extensions/navigation_themes.dart';
import 'extensions/progress_theme.dart';
import 'extensions/shape_theme.dart';
import 'extensions/spacing_theme.dart';
import 'extensions/syntax_theme.dart';
import 'page_transitions.dart';

/// Builds the oito2 Material 3 [ThemeData].
///
/// The platform drives density, control sizes, tap targets, splash effects
/// and page transitions. [light], [dark] and [fromColors] take it as an
/// optional [Oito2Platform] that defaults to [Oito2Platform.current];
/// [fromSystem] takes it from the settings.
abstract final class Oito2Theme {
  /// The light oito2 base theme with [accent] as the primary hue, the
  /// corner radii of [roundness], the spacing of [density] and the text in
  /// [fontFamily], the bundled Inter by default.
  static ThemeData light({
    Color? accent,
    bool highContrast = false,
    Oito2Platform? platform,
    Oito2Roundness roundness = Oito2Roundness.round,
    Oito2Density density = Oito2Density.standard,
    String fontFamily = Oito2Typography.fontFamily,
  }) => fromColors(
    Oito2ColorTheme.light(accent: accent, highContrast: highContrast),
    platform: platform,
    roundness: roundness,
    density: density,
    fontFamily: fontFamily,
  );

  /// The dark oito2 base theme with [accent] as the primary hue, the
  /// corner radii of [roundness], the spacing of [density] and the text in
  /// [fontFamily], the bundled Inter by default.
  static ThemeData dark({
    Color? accent,
    bool highContrast = false,
    Oito2Platform? platform,
    Oito2Roundness roundness = Oito2Roundness.round,
    Oito2Density density = Oito2Density.standard,
    String fontFamily = Oito2Typography.fontFamily,
  }) => fromColors(
    Oito2ColorTheme.dark(accent: accent, highContrast: highContrast),
    platform: platform,
    roundness: roundness,
    density: density,
    fontFamily: fontFamily,
  );

  /// The theme that follows the system [settings] for [brightness].
  ///
  /// Builds the base theme with the system high-contrast preference and
  /// the platform of [settings]. The accent is [accent], or the brand
  /// accent [Oito2AccentColor.fallback] when it is null. With
  /// [followSystemAccent], the system accent color of [settings] comes
  /// first, and the theme falls back to [accent] or the brand accent when
  /// the system reports none.
  ///
  /// The corner radii follow [roundness], otherwise the roundness the
  /// system reports, which only COSMIC does, otherwise
  /// [Oito2Roundness.round]. The spacing follows [density], otherwise the
  /// density the system reports, which only COSMIC does, otherwise
  /// [Oito2Density.standard]. The text uses [fontFamily], the bundled
  /// Inter by default.
  static ThemeData fromSystem(
    Oito2SystemSettings settings, {
    required Brightness brightness,
    Color? accent,
    bool followSystemAccent = false,
    Oito2Roundness? roundness,
    Oito2Density? density,
    String fontFamily = Oito2Typography.fontFamily,
  }) {
    final color = followSystemAccent ? settings.accentColor ?? accent : accent;
    final shape = roundness ?? settings.roundness ?? Oito2Roundness.round;
    final spacing = density ?? settings.density ?? Oito2Density.standard;
    return brightness == Brightness.dark
        ? dark(
            accent: color,
            highContrast: settings.highContrast,
            platform: settings.platform,
            roundness: shape,
            density: spacing,
            fontFamily: fontFamily,
          )
        : light(
            accent: color,
            highContrast: settings.highContrast,
            platform: settings.platform,
            roundness: shape,
            density: spacing,
            fontFamily: fontFamily,
          );
  }

  /// The theme of the user's [preferences] for [brightness], with the
  /// system [settings] where the preferences follow the system.
  ///
  /// The colors use high contrast when the preferences or the system ask
  /// for it, and the accent of the preferences, or the system accent first
  /// when they follow it and the system reports one. The corner radii and
  /// the spacing come from the preferences, otherwise from what the system
  /// reports, otherwise [Oito2Roundness.round] and [Oito2Density.standard].
  /// The platform comes from [settings], and the text uses [fontFamily].
  ///
  /// The light or dark choice of the preferences is not part of the theme:
  /// give [Oito2AppearancePreferences.themeMode] to the `MaterialApp`, with
  /// one theme for each brightness.
  static ThemeData fromPreferences(
    Oito2AppearancePreferences preferences,
    Oito2SystemSettings settings, {
    required Brightness brightness,
    String fontFamily = Oito2Typography.fontFamily,
  }) {
    final accent =
        (preferences.followSystemAccent ? settings.accentColor : null) ??
        preferences.accent.color;
    final highContrast = preferences.highContrast || settings.highContrast;
    return fromColors(
      brightness == Brightness.dark
          ? Oito2ColorTheme.dark(accent: accent, highContrast: highContrast)
          : Oito2ColorTheme.light(accent: accent, highContrast: highContrast),
      platform: settings.platform,
      roundness:
          preferences.roundness ?? settings.roundness ?? Oito2Roundness.round,
      density: preferences.density ?? settings.density ?? Oito2Density.standard,
      fontFamily: fontFamily,
    );
  }

  /// The theme for already resolved [colors].
  ///
  /// [colors] provides the `ColorScheme`, the scaffold background and the
  /// color [ThemeExtension]s ([Oito2ColorTheme.semantic],
  /// [Oito2ColorTheme.chrome] and [Oito2ColorTheme.syntax] wrapped in
  /// [Oito2SyntaxTheme]); the theme also carries the navigation, progress
  /// and title bar extensions derived from them, and the
  /// [Oito2ShapeTheme] of [roundness], which also shapes the components,
  /// and the [Oito2SpacingTheme] of [density], which also spaces them. On
  /// touch platforms the spacing is always [Oito2Density.standard]. Every
  /// text style uses [fontFamily], the bundled Inter by default, with the
  /// [Oito2Typography.fontFamilyFallback] families.
  ///
  /// Calls with an equal [colors], platform, [roundness], [density] and
  /// [fontFamily] return the same [ThemeData] instance while it stays
  /// among the 16 most recently used.
  static ThemeData fromColors(
    Oito2ColorTheme colors, {
    Oito2Platform? platform,
    Oito2Roundness roundness = Oito2Roundness.round,
    Oito2Density density = Oito2Density.standard,
    String fontFamily = Oito2Typography.fontFamily,
  }) {
    _registerFontLicense();
    final target = platform ?? Oito2Platform.current();
    final spacing = target.usesTouchInput ? Oito2Density.standard : density;
    final key = (colors, target, roundness, spacing, fontFamily);
    final cached = _cache.remove(key);
    if (cached != null) return _cache[key] = cached;
    if (_cache.length >= 16) _cache.remove(_cache.keys.first);
    return _cache[key] = _build(
      colors,
      target,
      Oito2ShapeTheme.forRoundness(roundness),
      Oito2SpacingTheme.forDensity(spacing),
      fontFamily,
    );
  }

  /// The 16 most recently used themes, by their inputs, in least
  /// to most recently used order, so rebuilding an app with the same
  /// inputs returns the same theme.
  static final Map<
    (Oito2ColorTheme, Oito2Platform, Oito2Roundness, Oito2Density, String),
    ThemeData
  >
  _cache = {};

  /// Builds the theme of [colors] for [target], with every component theme
  /// and extension.
  static ThemeData _build(
    Oito2ColorTheme colors,
    Oito2Platform target,
    Oito2ShapeTheme shape,
    Oito2SpacingTheme spacing,
    String fontFamily,
  ) {
    final scheme = colors.colorScheme;
    final textTheme = Oito2Typography.textTheme(
      colors.brightness,
      family: fontFamily,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    final c = ComponentThemeContext(
      colors: colors,
      platform: target,
      textTheme: textTheme,
      shape: shape,
      spacing: spacing,
    );
    final inputDecorationTheme = buildInputDecorationTheme(c);
    // The controls inside a title bar keep the compact item height on
    // pointer platforms; on touch platforms they keep the touch height.
    final barControls = target.usesTouchInput
        ? null
        : BarControlsTheme.of(
            ComponentThemeContext(
              colors: colors,
              platform: target,
              textTheme: textTheme,
              shape: shape,
              spacing: spacing,
              controlHeightOverride: Oito2Sizes.titleBarItemHeight,
            ),
          );
    final menuStyle = buildMenuStyle(c);
    final pointerDesktop = !target.usesTouchInput;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      platform: target.targetPlatform,
      visualDensity: target.visualDensity,
      materialTapTargetSize: target.usesTouchInput
          ? MaterialTapTargetSize.padded
          : MaterialTapTargetSize.shrinkWrap,
      splashFactory: pointerDesktop ? NoSplash.splashFactory : null,
      fontFamily: fontFamily,
      fontFamilyFallback: Oito2Typography.fontFamilyFallback,
      textTheme: textTheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      hoverColor: ComponentThemeContext.fade(scheme.onSurface, 0.04),
      focusColor: ComponentThemeContext.fade(c.indicator, 0.12),
      iconTheme: IconThemeData(color: scheme.onSurface, size: c.iconSize),
      pageTransitionsTheme: oito2PageTransitionsTheme(),
      extensions: [
        shape,
        spacing,
        ?barControls,
        colors.semantic,
        colors.chrome,
        Oito2SyntaxTheme(colors.syntax),
        Oito2NavigationPageThemeData(railColor: colors.chrome.sidebar),
        Oito2MasterDetailThemeData(paneColor: colors.chrome.mainbar),
        Oito2ProgressIndicatorThemeData(
          color: c.selectedFill,
          trackColor: scheme.surfaceContainerHighest,
        ),
        Oito2TitleBarThemeData(
          style: Oito2TitleBarStyle.normal,
          height: Oito2Sizes.titleBarHeight,
          backgroundColor: colors.chrome.titleBar,
          foregroundColor: scheme.onSurface,
          border: BorderSide(color: scheme.outlineVariant),
          titleTextStyle: textTheme.titleMedium,
          centerTitle: !target.isWindows,
          inactiveOpacity: 0.7,
        ),
      ],
      appBarTheme: buildAppBarTheme(c),
      badgeTheme: buildBadgeTheme(c),
      bottomSheetTheme: buildBottomSheetTheme(c),
      cardTheme: buildCardTheme(c),
      carouselViewTheme: buildCarouselViewTheme(c),
      checkboxTheme: buildCheckboxTheme(c),
      chipTheme: buildChipTheme(c),
      dialogTheme: buildDialogTheme(c),
      dividerTheme: buildDividerTheme(c),
      drawerTheme: buildDrawerTheme(c),
      dropdownMenuTheme: buildDropdownMenuTheme(
        c,
        inputDecorationTheme,
        menuStyle,
      ),
      elevatedButtonTheme: buildElevatedButtonTheme(c),
      expansionTileTheme: buildExpansionTileTheme(c),
      filledButtonTheme: buildFilledButtonTheme(c),
      floatingActionButtonTheme: buildFloatingActionButtonTheme(c),
      iconButtonTheme: buildIconButtonTheme(c),
      inputDecorationTheme: inputDecorationTheme,
      listTileTheme: buildListTileTheme(c),
      menuBarTheme: buildMenuBarTheme(c),
      menuButtonTheme: buildMenuButtonTheme(c),
      menuTheme: buildMenuTheme(menuStyle),
      navigationBarTheme: buildNavigationBarTheme(c),
      navigationDrawerTheme: buildNavigationDrawerTheme(c),
      navigationRailTheme: buildNavigationRailTheme(c),
      outlinedButtonTheme: buildOutlinedButtonTheme(c),
      popupMenuTheme: buildPopupMenuTheme(c),
      progressIndicatorTheme: buildProgressIndicatorTheme(c),
      radioTheme: buildRadioTheme(c),
      scrollbarTheme: buildScrollbarTheme(c),
      searchBarTheme: buildSearchBarTheme(c),
      segmentedButtonTheme: buildSegmentedButtonTheme(c),
      sliderTheme: buildSliderTheme(c),
      snackBarTheme: buildSnackBarTheme(c),
      switchTheme: buildSwitchTheme(c),
      tabBarTheme: buildTabBarTheme(c),
      textButtonTheme: buildTextButtonTheme(c),
      textSelectionTheme: buildTextSelectionTheme(c),
      tooltipTheme: buildTooltipTheme(c),
    );
  }
}

/// Whether [_registerFontLicense] has added the Inter license.
bool _fontLicenseRegistered = false;

/// Adds the license of the bundled Inter font, the SIL Open Font License,
/// to the [LicenseRegistry] the first time it is called.
void _registerFontLicense() {
  if (_fontLicenseRegistered) return;
  _fontLicenseRegistered = true;
  LicenseRegistry.addLicense(() async* {
    // An app bundles the file under the package prefix; the package's own
    // tests bundle it without. A missing file adds no entry.
    for (final key in const [
      'packages/oito2_ui/assets/fonts/inter/OFL.txt',
      'assets/fonts/inter/OFL.txt',
    ]) {
      try {
        final text = await rootBundle.loadString(key);
        yield LicenseEntryWithLineBreaks(const ['Inter'], text);
        return;
      } on Object {
        continue;
      }
    }
  });
}
