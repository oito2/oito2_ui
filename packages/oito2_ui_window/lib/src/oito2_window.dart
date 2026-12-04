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

import 'dart:ui' show Size;

import 'package:oito2_ui/oito2_ui.dart';

import 'window_stub.dart' if (dart.library.io) 'window_io.dart' as platform;

/// Entry point for native window integration.
abstract final class Oito2Window {
  /// Sets up the window decorations, applies the initial window options,
  /// shows the window and returns an [Oito2WindowController] for it.
  ///
  /// [title] sets the window title, [size] the initial size and
  /// [minimumSize] the smallest size the user can resize it to; when
  /// [center] is true the window opens centered on the screen.
  ///
  /// [decoration] says who draws the title bar and the borders; by default
  /// ([Oito2DecorationMode.auto]) the app draws them on Windows, macOS and
  /// the Linux desktops whose apps draw their own, and the system on the
  /// others (see [Oito2DecorationMode.resolve]). With client-side
  /// decorations the native title bar is hidden; with server-side ones it
  /// stays, and `Oito2WindowTitleBar` becomes a toolbar without window
  /// buttons. The controller, an [Oito2WindowDecorator], switches the
  /// decorations while the app runs.
  ///
  /// Call it in `main` before `runApp`, and provide the result through an
  /// [Oito2WindowScope]. Returns null on the web, Android and iOS, where
  /// the app doesn't own a desktop window, and when no native window can
  /// be found; `Oito2WindowTitleBar` then adapts on its own. On
  /// desktop the controller is an [Oito2NativeWindowController], which the
  /// app can dispose when it no longer needs it; it is only created here.
  ///
  /// With client-side decorations, on macOS the native traffic lights stay
  /// visible over the hidden title bar, and on Linux the hidden title bar
  /// leaves the window without resize borders: the [Oito2WindowScope] that
  /// holds the controller places resize edges along the borders of the app
  /// instead, unless its `resizeEdges` is false.
  static Future<Oito2WindowController?> ensureInitialized({
    String? title,
    Size? size,
    Size? minimumSize,
    bool center = true,
    Oito2DecorationMode decoration = Oito2DecorationMode.auto,
  }) {
    return platform.ensureInitialized(
      title: title,
      size: size,
      minimumSize: minimumSize,
      center: center,
      decoration: decoration,
    );
  }
}
