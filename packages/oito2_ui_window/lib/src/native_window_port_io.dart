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

import 'dart:io' show Platform;
import 'dart:ui' show Offset;

import 'package:nativeapi/nativeapi.dart' show DisplayManager;
import 'package:oito2_ui/oito2_ui.dart' show Oito2WindowEdge;
import 'package:window_manager/window_manager.dart';

import 'native_window_port.dart';

/// Runs [body] and returns its result, or null when the native library
/// isn't loaded, as in a test that runs without the desktop runner.
T? tryNative<T>(T Function() body) {
  try {
    return body();
  } on ArgumentError {
    return null;
  }
}

/// A [NativeWindowPort] over a `window_manager` [Window].
final class WindowManagerPort implements NativeWindowPort {
  /// Creates a port that drives [window]; [needsResizeEdges] defaults to
  /// true on Linux only.
  WindowManagerPort(this._window, {bool? needsResizeEdges})
    : needsResizeEdges = needsResizeEdges ?? Platform.isLinux;

  final Window _window;

  /// True on Linux, where the hidden title bar leaves the window without
  /// resize borders; Windows and macOS keep their native ones.
  @override
  final bool needsResizeEdges;

  /// Returns the result of [query], or throws a
  /// [NativeWindowUnavailableException] when the native library isn't
  /// loaded.
  bool _query(bool Function() query) {
    try {
      return query();
    } on ArgumentError {
      throw const NativeWindowUnavailableException();
    }
  }

  @override
  Future<bool> isMaximized() async => _query(() => _window.isMaximized);

  @override
  Future<bool> isFullScreen() async => _query(() => _window.isFullScreen);

  @override
  Future<bool> isFocused() async => _query(() => _window.isFocused);

  @override
  Future<void> minimize() async => _window.minimize();

  @override
  Future<void> maximize() async => _window.maximize();

  @override
  Future<void> unmaximize() async {
    if (_window.isMaximizedVertically) _window.setMaximizedVertically(false);
    _window.unmaximize();
  }

  @override
  Future<void> close() async => _window.close();

  @override
  Future<void> startDragging() async => _window.startDragging();

  /// Opens the system menu at [position], relative to the window content,
  /// or at the global cursor position mapped into the window content when
  /// [position] is null; does nothing where the platform has no system
  /// menu.
  @override
  Future<void> showSystemMenu([Offset? position]) async {
    tryNative(() {
      if (!Window.isSystemMenuSupported()) return;
      final origin = systemMenuPositionOf(position, () {
        final cursor = DisplayManager.instance.getCursorPosition().toOffset();
        return cursor - _window.contentBounds.toRect().topLeft;
      });
      _window.showSystemMenu(origin.toNative());
    });
  }

  @override
  Future<void> setServerDecorated(bool serverSide) async {
    tryNative(() => applyDecoration(_window, serverSide: serverSide));
  }

  @override
  Future<void> startResizing(Oito2WindowEdge edge) async {
    tryNative(() => _window.startResizing(resizeEdgeOf(edge)));
  }

  /// Forwards the maximize, restore, focus, full-screen and close request
  /// events of the window to [listener]; a close request stays pending
  /// until the future [listener] returns completes.
  @override
  void Function() addListener(NativeWindowListener listener) {
    final id = _window.addListener((event) {
      switch (event) {
        case WindowMaximizedEvent():
          return listener(const NativeWindowMaximized());
        case WindowRestoredEvent():
          return listener(const NativeWindowRestored());
        case WindowFocusedEvent():
          return listener(const NativeWindowFocused());
        case WindowBlurredEvent():
          return listener(const NativeWindowBlurred());
        case WindowEnteredFullScreenEvent():
          return listener(const NativeWindowEnteredFullScreen());
        case WindowExitedFullScreenEvent():
          return listener(const NativeWindowExitedFullScreen());
        case WindowCloseRequestedEvent(:final request):
          return listener(NativeWindowCloseRequested(request.cancel));
        default:
          return null;
      }
    });
    return () => _window.removeListener(id);
  }
}

/// Shows the system title bar of [window] when [serverSide] is true, or
/// hides it, keeping the native window buttons only on macOS, where a
/// window that was frameless gets its shadow back.
void applyDecoration(Window window, {required bool serverSide}) {
  final wasFrameless = window.isFrameless;
  window
    ..titleBarStyle = serverSide ? TitleBarStyle.normal : TitleBarStyle.hidden
    ..isWindowControlButtonsVisible = serverSide || Platform.isMacOS;
  if (Platform.isMacOS && wasFrameless) window.hasShadow = true;
}

/// Returns where the system menu opens, relative to the window content:
/// [position] when given, otherwise the result of [cursorInContent], which
/// is only called then.
///
/// Global cursor and window positions are unknown on Wayland, so only a
/// given [position] places the menu at the pointer there.
Offset systemMenuPositionOf(
  Offset? position,
  Offset Function() cursorInContent,
) => position ?? cursorInContent();

/// Returns the native resize edge of [edge].
ResizeEdge resizeEdgeOf(Oito2WindowEdge edge) => switch (edge) {
  Oito2WindowEdge.top => ResizeEdge.top,
  Oito2WindowEdge.bottom => ResizeEdge.bottom,
  Oito2WindowEdge.left => ResizeEdge.left,
  Oito2WindowEdge.right => ResizeEdge.right,
  Oito2WindowEdge.topLeft => ResizeEdge.topLeft,
  Oito2WindowEdge.topRight => ResizeEdge.topRight,
  Oito2WindowEdge.bottomLeft => ResizeEdge.bottomLeft,
  Oito2WindowEdge.bottomRight => ResizeEdge.bottomRight,
};
