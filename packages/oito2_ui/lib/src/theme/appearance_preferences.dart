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

import '../tokens/colors.dart';
import '../tokens/geometry.dart';
import '../window/window_decoration.dart';

/// The appearance a user picks for an app: the light or dark style, high
/// contrast, the accent color, the corner roundness, the spacing density
/// and the window decorations.
///
/// The kit doesn't store it: the app keeps it where it wants, with
/// [toJson] and [fromJson], builds its themes with
/// `Oito2Theme.fromPreferences`, applies [themeMode] to its `MaterialApp`
/// and [decoration] through `Oito2WindowScope.decorationMode`.
/// `Oito2AppearancePanel` edits it.
@immutable
class Oito2AppearancePreferences {
  /// Creates appearance preferences; the defaults follow the system.
  const Oito2AppearancePreferences({
    this.themeMode = ThemeMode.system,
    this.highContrast = false,
    this.accent = Oito2AccentColor.fallback,
    this.followSystemAccent = false,
    this.roundness,
    this.density,
    this.decoration = Oito2DecorationMode.auto,
  });

  /// Creates preferences from a map written by [toJson].
  ///
  /// Missing keys and unknown values take their defaults, so preferences
  /// saved by another version of the app still load.
  factory Oito2AppearancePreferences.fromJson(Map<String, Object?> json) {
    T? byName<T extends Enum>(List<T> values, Object? name) {
      for (final value in values) {
        if (value.name == name) return value;
      }
      return null;
    }

    const defaults = Oito2AppearancePreferences();
    return Oito2AppearancePreferences(
      themeMode:
          byName(ThemeMode.values, json['themeMode']) ?? defaults.themeMode,
      highContrast: json['highContrast'] is bool
          ? json['highContrast']! as bool
          : defaults.highContrast,
      accent:
          byName(Oito2AccentColor.values, json['accent']) ?? defaults.accent,
      followSystemAccent: json['followSystemAccent'] is bool
          ? json['followSystemAccent']! as bool
          : defaults.followSystemAccent,
      roundness: byName(Oito2Roundness.values, json['roundness']),
      density: byName(Oito2Density.values, json['density']),
      decoration:
          byName(Oito2DecorationMode.values, json['decoration']) ??
          defaults.decoration,
    );
  }

  /// Light, dark or the system style.
  final ThemeMode themeMode;

  /// Whether the colors use high contrast, on top of the system
  /// preference: the system's high contrast setting turns it on as well.
  final bool highContrast;

  /// The accent color, used unless [followSystemAccent] finds a system
  /// accent.
  final Oito2AccentColor accent;

  /// Whether the system accent color comes first, falling back to
  /// [accent] when the system reports none.
  final bool followSystemAccent;

  /// The corner roundness, or null to follow the system, which only
  /// COSMIC reports, then [Oito2Roundness.round].
  final Oito2Roundness? roundness;

  /// The spacing density, or null to follow the system, which only
  /// COSMIC reports, then [Oito2Density.standard]. Touch platforms always
  /// use the standard density.
  final Oito2Density? density;

  /// Who draws the window's title bar and borders.
  final Oito2DecorationMode decoration;

  /// Returns a copy with the given fields replaced. Pass [clearRoundness]
  /// or [clearDensity] to follow the system again.
  Oito2AppearancePreferences copyWith({
    ThemeMode? themeMode,
    bool? highContrast,
    Oito2AccentColor? accent,
    bool? followSystemAccent,
    Oito2Roundness? roundness,
    bool clearRoundness = false,
    Oito2Density? density,
    bool clearDensity = false,
    Oito2DecorationMode? decoration,
  }) {
    return Oito2AppearancePreferences(
      themeMode: themeMode ?? this.themeMode,
      highContrast: highContrast ?? this.highContrast,
      accent: accent ?? this.accent,
      followSystemAccent: followSystemAccent ?? this.followSystemAccent,
      roundness: clearRoundness ? null : roundness ?? this.roundness,
      density: clearDensity ? null : density ?? this.density,
      decoration: decoration ?? this.decoration,
    );
  }

  /// Returns a JSON-compatible map of the preferences, with the enum
  /// values by name and null for the fields that follow the system.
  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'highContrast': highContrast,
    'accent': accent.name,
    'followSystemAccent': followSystemAccent,
    'roundness': roundness?.name,
    'density': density?.name,
    'decoration': decoration.name,
  };

  @override
  bool operator ==(Object other) =>
      other is Oito2AppearancePreferences &&
      other.themeMode == themeMode &&
      other.highContrast == highContrast &&
      other.accent == accent &&
      other.followSystemAccent == followSystemAccent &&
      other.roundness == roundness &&
      other.density == density &&
      other.decoration == decoration;

  @override
  int get hashCode => Object.hash(
    themeMode,
    highContrast,
    accent,
    followSystemAccent,
    roundness,
    density,
    decoration,
  );

  @override
  String toString() => 'Oito2AppearancePreferences(${toJson()})';
}
