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

/// How round the corners of components are, in the three levels of the
/// COSMIC desktop.
enum Oito2Roundness {
  /// Round corners and pill-shaped buttons, the default.
  round,

  /// Slightly round corners: small elements keep 2, everything else 8.
  slightlyRound,

  /// Square corners, softened to 2.
  square,
}

/// How much space components leave around and between their parts, in the
/// three densities of the COSMIC desktop.
///
/// The density changes spacing only, never radii, font sizes or control
/// heights.
enum Oito2Density {
  /// Less space: each step of the scale drops by about one step.
  compact,

  /// The default spacing.
  standard,

  /// More space: each step of the scale rises by about one step.
  spacious,
}

/// Spacing tokens on a 4-point scale, for padding, gaps and margins.
///
/// These are the values of the standard density and never change. The
/// components take their inner spacing from `Oito2SpacingTheme`, which has
/// the same names and follows the density of the theme; use it where the
/// spacing should follow the density too.
abstract final class Oito2Spacing {
  /// Extra-extra-small spacing: 2.
  static const double xxs = 2;

  /// Extra-small spacing: 4.
  static const double xs = 4;

  /// Small spacing: 8.
  static const double sm = 8;

  /// Medium spacing: 12.
  static const double md = 12;

  /// Large spacing: 16.
  static const double lg = 16;

  /// 20, the default padding around page content.
  static const double page = 20;

  /// Extra-large spacing: 24.
  static const double xl = 24;

  /// Extra-extra-large spacing: 32.
  static const double xxl = 32;

  /// The largest spacing: 48.
  static const double xxxl = 48;
}

/// Size tokens for controls and chrome.
abstract final class Oito2Sizes {
  /// Height of buttons and single-line input fields on pointer platforms:
  /// 40, the same as on touch platforms. The items inside a title bar keep
  /// the compact [titleBarItemHeight].
  static const double buttonHeight = 40;

  /// Height of buttons and single-line input fields on touch platforms:
  /// 40, with the tap target padded to [minTouchTarget].
  static const double touchButtonHeight = 40;

  /// Height of the window title bar: 40.
  static const double titleBarHeight = 40;

  /// Height of the buttons, fields and other items placed inside the
  /// title bar on pointer platforms: 32.
  static const double titleBarItemHeight = 32;

  /// Height of the status bar at the bottom of a window: 26.
  static const double statusBarHeight = 26;

  /// Default icon size, for icons inside controls on pointer platforms:
  /// 16.
  static const double iconSize = 16;

  /// Large icon size, for icons inside controls on touch platforms and for
  /// navigation on pointer platforms: 20.
  static const double iconSizeLarge = 20;

  /// Thickness of linear progress bars, Material and oito2 alike: 6.
  static const double progressHeight = 6;

  /// Width of the focus border around a focused control: 2.
  static const double focusBorderWidth = 2;

  /// Size of a round window control button: 24.
  static const double windowControlSize = 24;

  /// Width of a Windows-style rectangular window control button: 46.
  static const double windowsWindowControlWidth = 46;

  /// Minimum target size for pointer input, from WCAG 2.2 criterion 2.5.8:
  /// 24.
  static const double minPointerTarget = 24;

  /// Minimum target size for touch input, from the Material guidelines: 48.
  static const double minTouchTarget = 48;
}
