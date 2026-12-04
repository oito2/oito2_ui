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

import '../foundation/desktop_environment.dart';
import '../foundation/platform_info.dart';

/// Who draws the window's title bar and borders.
enum Oito2DecorationMode {
  /// [clientSide] or [serverSide], by the desktop: see [resolve].
  auto,

  /// Client-side decorations: the app draws its own title bar, with the
  /// window buttons, and on Linux its own resize edges.
  clientSide,

  /// Server-side decorations: the system draws the title bar and the
  /// borders, and the app's title bar is a plain toolbar without window
  /// buttons.
  serverSide;

  /// Returns the decoration this mode gives on [platform] with [desktop],
  /// the Linux desktop environment: the mode itself, unless it is [auto].
  ///
  /// [auto] gives [clientSide] on Windows, macOS and the Linux desktops
  /// whose own apps draw their title bars (GNOME, COSMIC, KDE Plasma,
  /// Budgie and Pantheon), and [serverSide] on the other Linux desktops
  /// (Cinnamon, Xfce, MATE, LXQt and Unity), on tiling window managers and
  /// when the desktop is unknown or null. Platforms without desktop
  /// windows, such as the web, Android and iOS, get [clientSide].
  Oito2DecorationMode resolve({
    required Oito2Platform platform,
    Oito2DesktopEnvironment? desktop,
  }) {
    if (this != auto) return this;
    if (!platform.isLinux || !platform.isDesktopNative) return clientSide;
    return switch (desktop) {
      Oito2DesktopEnvironment.gnome ||
      Oito2DesktopEnvironment.cosmic ||
      Oito2DesktopEnvironment.kde ||
      Oito2DesktopEnvironment.budgie ||
      Oito2DesktopEnvironment.pantheon => clientSide,
      _ => serverSide,
    };
  }
}
