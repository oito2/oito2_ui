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

import '../tokens/geometry.dart';
import 'desktop_environment.dart';
import 'platform_info.dart';
import 'window_button_layout.dart';

/// The operating system preferences that shape an `oito2_ui` app: platform,
/// desktop environment, window controls, accent color, color scheme,
/// contrast, motion, text scaling, cursor size, corner roundness and
/// density.
///
/// [Oito2SystemSettings.fallback] derives every value from the platform
/// alone. The `oito2_ui_settings` package reads the real values from the
/// operating system.
@immutable
class Oito2SystemSettings {
  /// Creates system settings from explicit values.
  const Oito2SystemSettings({
    required this.platform,
    required this.windowControlStyle,
    required this.windowButtonLayout,
    this.desktopEnvironment,
    this.accentColor,
    this.colorScheme,
    this.highContrast = false,
    this.reduceMotion,
    this.textScaleFactor,
    this.cursorSize,
    this.roundness,
    this.density,
  });

  /// Creates settings derived from [platform] only.
  ///
  /// On native Linux, [desktopEnvironment] defaults to
  /// [Oito2DesktopEnvironment.unknown]; on other platforms it stays null.
  /// The window control style and button layout follow
  /// [Oito2WindowControlStyle.resolve] and
  /// [Oito2WindowButtonLayout.defaultFor]. There is no accent color, no
  /// color scheme preference and high contrast is off; the motion, text
  /// scaling, cursor size, roundness and density preferences are unknown.
  factory Oito2SystemSettings.fallback(
    Oito2Platform platform, {
    Oito2DesktopEnvironment? desktopEnvironment,
  }) {
    final environment = platform.isLinux && platform.isDesktopNative
        ? desktopEnvironment ?? Oito2DesktopEnvironment.unknown
        : null;
    final style = Oito2WindowControlStyle.resolve(
      platform,
      desktopEnvironment: environment,
    );
    return Oito2SystemSettings(
      platform: platform,
      desktopEnvironment: environment,
      windowControlStyle: style,
      windowButtonLayout: Oito2WindowButtonLayout.defaultFor(style),
    );
  }

  /// The platform the app runs on.
  final Oito2Platform platform;

  /// The Linux desktop environment, or null outside native Linux.
  final Oito2DesktopEnvironment? desktopEnvironment;

  /// The visual family of the window control buttons.
  final Oito2WindowControlStyle windowControlStyle;

  /// The order and side of the window control buttons.
  final Oito2WindowButtonLayout windowButtonLayout;

  /// The system accent color, or null when the system has none or it is
  /// unknown.
  final Color? accentColor;

  /// The light or dark scheme the system asks for, or null when it states
  /// no preference or the preference is unknown.
  final Brightness? colorScheme;

  /// Whether the system asks for high contrast.
  final bool highContrast;

  /// Whether the system asks for reduced motion, or null when it is unknown.
  ///
  /// True when the user turned animations off or asked for reduced motion
  /// in the system settings.
  final bool? reduceMotion;

  /// The factor the system scales text by, or null when it is unknown.
  ///
  /// 1.0 means text at its normal size. This is the system preference as
  /// read, which may already be part of `MediaQuery.textScalerOf`; use
  /// that one to size text.
  final double? textScaleFactor;

  /// The mouse cursor size in logical pixels, or null when it is unknown
  /// or left to the cursor theme's default.
  final int? cursorSize;

  /// The corner roundness the desktop asks for, or null when the desktop
  /// has no such setting, as on every desktop but COSMIC, or it is unknown.
  final Oito2Roundness? roundness;

  /// The interface density the desktop asks for, or null when the desktop
  /// has no such setting, as on every desktop but COSMIC, or it is unknown.
  final Oito2Density? density;

  /// Returns a copy with the given fields replaced.
  ///
  /// [accentColor], [colorScheme], [desktopEnvironment], [reduceMotion],
  /// [textScaleFactor], [cursorSize], [roundness] and [density] can't be
  /// reset to null through this method; create a new instance for that.
  Oito2SystemSettings copyWith({
    Oito2Platform? platform,
    Oito2DesktopEnvironment? desktopEnvironment,
    Oito2WindowControlStyle? windowControlStyle,
    Oito2WindowButtonLayout? windowButtonLayout,
    Color? accentColor,
    Brightness? colorScheme,
    bool? highContrast,
    bool? reduceMotion,
    double? textScaleFactor,
    int? cursorSize,
    Oito2Roundness? roundness,
    Oito2Density? density,
  }) {
    return Oito2SystemSettings(
      platform: platform ?? this.platform,
      desktopEnvironment: desktopEnvironment ?? this.desktopEnvironment,
      windowControlStyle: windowControlStyle ?? this.windowControlStyle,
      windowButtonLayout: windowButtonLayout ?? this.windowButtonLayout,
      accentColor: accentColor ?? this.accentColor,
      colorScheme: colorScheme ?? this.colorScheme,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
      cursorSize: cursorSize ?? this.cursorSize,
      roundness: roundness ?? this.roundness,
      density: density ?? this.density,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Oito2SystemSettings &&
      other.platform == platform &&
      other.desktopEnvironment == desktopEnvironment &&
      other.windowControlStyle == windowControlStyle &&
      other.windowButtonLayout == windowButtonLayout &&
      other.accentColor == accentColor &&
      other.colorScheme == colorScheme &&
      other.highContrast == highContrast &&
      other.reduceMotion == reduceMotion &&
      other.textScaleFactor == textScaleFactor &&
      other.cursorSize == cursorSize &&
      other.roundness == roundness &&
      other.density == density;

  @override
  int get hashCode => Object.hash(
    platform,
    desktopEnvironment,
    windowControlStyle,
    windowButtonLayout,
    accentColor,
    colorScheme,
    highContrast,
    reduceMotion,
    textScaleFactor,
    cursorSize,
    roundness,
    density,
  );

  @override
  String toString() =>
      'Oito2SystemSettings(platform: $platform, '
      'desktopEnvironment: ${desktopEnvironment?.name}, '
      'windowControlStyle: ${windowControlStyle.name}, '
      'windowButtonLayout: $windowButtonLayout, '
      'accentColor: $accentColor, colorScheme: ${colorScheme?.name}, '
      'highContrast: $highContrast, reduceMotion: $reduceMotion, '
      'textScaleFactor: $textScaleFactor, cursorSize: $cursorSize, '
      'roundness: ${roundness?.name}, density: ${density?.name})';
}

/// Exposes [Oito2SystemSettings] to the widgets below it.
class Oito2SystemScope extends InheritedWidget {
  /// Creates a scope that provides [settings] to [child].
  const Oito2SystemScope({
    super.key,
    required this.settings,
    required super.child,
  });

  /// The settings provided to descendant widgets.
  final Oito2SystemSettings settings;

  /// Returns the settings of the closest enclosing [Oito2SystemScope], or
  /// null when there is none. Registers [context] for rebuilds when they
  /// change.
  static Oito2SystemSettings? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<Oito2SystemScope>()
        ?.settings;
  }

  /// Returns the settings of the closest enclosing [Oito2SystemScope], or
  /// [Oito2SystemSettings.fallback] for [Oito2Platform.current] when there
  /// is none.
  static Oito2SystemSettings of(BuildContext context) {
    return maybeOf(context) ??
        Oito2SystemSettings.fallback(Oito2Platform.current());
  }

  @override
  bool updateShouldNotify(Oito2SystemScope oldWidget) =>
      settings != oldWidget.settings;
}
