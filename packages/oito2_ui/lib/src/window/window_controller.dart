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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'window_decoration.dart';
import 'window_resize_edges.dart';

/// The state of the native window, as shown by the title bar.
@immutable
class Oito2WindowState {
  /// Creates a window state.
  const Oito2WindowState({
    this.isMaximized = false,
    this.isFullScreen = false,
    this.isActive = true,
    this.canShowMenu = false,
    this.isServerDecorated = false,
  });

  /// Whether the window fills the work area.
  final bool isMaximized;

  /// Whether the window is in full-screen mode.
  final bool isFullScreen;

  /// Whether the window has the input focus.
  final bool isActive;

  /// Whether the platform can show the native window menu.
  final bool canShowMenu;

  /// Whether the system draws the title bar and the borders of the window
  /// (server-side decorations): the app's title bar then shows no window
  /// buttons and doesn't move the window, and the app draws no resize
  /// edges.
  final bool isServerDecorated;

  /// Returns a copy with the given fields replaced.
  Oito2WindowState copyWith({
    bool? isMaximized,
    bool? isFullScreen,
    bool? isActive,
    bool? canShowMenu,
    bool? isServerDecorated,
  }) {
    return Oito2WindowState(
      isMaximized: isMaximized ?? this.isMaximized,
      isFullScreen: isFullScreen ?? this.isFullScreen,
      isActive: isActive ?? this.isActive,
      canShowMenu: canShowMenu ?? this.canShowMenu,
      isServerDecorated: isServerDecorated ?? this.isServerDecorated,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Oito2WindowState &&
      other.isMaximized == isMaximized &&
      other.isFullScreen == isFullScreen &&
      other.isActive == isActive &&
      other.canShowMenu == canShowMenu &&
      other.isServerDecorated == isServerDecorated;

  @override
  int get hashCode => Object.hash(
    isMaximized,
    isFullScreen,
    isActive,
    canShowMenu,
    isServerDecorated,
  );

  @override
  String toString() =>
      'Oito2WindowState(isMaximized: $isMaximized, '
      'isFullScreen: $isFullScreen, isActive: $isActive, '
      'canShowMenu: $canShowMenu, isServerDecorated: $isServerDecorated)';
}

/// Controls the native window that hosts the app.
///
/// `oito2_ui` only defines this contract; the `oito2_ui_window` package
/// implements it on Linux, Windows and macOS.
abstract interface class Oito2WindowController {
  /// The current window state, updated as the window changes.
  ValueListenable<Oito2WindowState> get state;

  /// Minimizes the window.
  Future<void> minimize();

  /// Maximizes the window, or restores it when it is maximized.
  Future<void> toggleMaximize();

  /// Asks the window to close.
  Future<void> close();

  /// Starts moving the window with the pointer that is currently pressed.
  Future<void> startDrag();

  /// Shows the native window menu, when [Oito2WindowState.canShowMenu] is
  /// true.
  Future<void> showMenu();
}

/// Asked before the window closes; completes with whether the window may
/// close.
typedef Oito2WindowCloseHandler = Future<bool> Function();

/// A window controller that asks handlers before the window closes, such
/// as the handler of an `Oito2UnsavedChangesGuard` with unsaved changes.
///
/// While at least one handler is added, a request to close the window,
/// from the title bar, the keyboard or the window manager, waits for the
/// handlers, the last added first, and closes the window only when every
/// one of them completes with true. Without handlers the window closes as
/// usual.
///
/// An [Oito2WindowController] may also implement this interface; widgets
/// check for it with `is`.
abstract interface class Oito2WindowCloseGuard {
  /// Adds [handler], asked before the window closes.
  void addCloseHandler(Oito2WindowCloseHandler handler);

  /// Removes [handler], added by [addCloseHandler].
  void removeCloseHandler(Oito2WindowCloseHandler handler);
}

/// A window controller that opens the native window menu at a given point,
/// such as the point where the user pressed the title bar.
///
/// An [Oito2WindowController] may also implement this interface; an
/// `Oito2TitleBarGestureDetector` checks for it with `is` and calls
/// [showMenuAt] with the pointer position instead of
/// [Oito2WindowController.showMenu]. Without it the platform places the
/// menu itself, which on some window managers, such as GNOME on Wayland,
/// is not at the pointer.
abstract interface class Oito2WindowMenuAnchor {
  /// Shows the native window menu at [position], when
  /// [Oito2WindowState.canShowMenu] is true.
  ///
  /// [position] is in logical pixels from the top-left corner of the
  /// Flutter view, which is the window content: the `position` of a
  /// pointer event.
  Future<void> showMenuAt(Offset position);
}

/// A window controller that switches who draws the window's title bar and
/// borders while the app runs.
///
/// An [Oito2WindowController] may also implement this interface; an app
/// checks for it with `is`, for example to offer the choice in its
/// preferences. [Oito2WindowState.isServerDecorated] follows the
/// decoration in use.
abstract interface class Oito2WindowDecorator {
  /// The decoration mode the app asked for, [Oito2DecorationMode.auto]
  /// included.
  Oito2DecorationMode get decorationMode;

  /// Switches the window to the decoration [mode] gives on this desktop
  /// (see [Oito2DecorationMode.resolve]).
  Future<void> setDecorationMode(Oito2DecorationMode mode);
}

/// An edge or corner of the window, by its physical side: [left] is the
/// left side on screen in right-to-left layouts too.
enum Oito2WindowEdge {
  /// The top edge.
  top,

  /// The bottom edge.
  bottom,

  /// The left edge.
  left,

  /// The right edge.
  right,

  /// The top-left corner.
  topLeft,

  /// The top-right corner.
  topRight,

  /// The bottom-left corner.
  bottomLeft,

  /// The bottom-right corner.
  bottomRight,
}

/// A window controller whose window the app resizes from its edges, for
/// windows without native resize borders, such as a Linux window with a
/// hidden title bar.
///
/// An [Oito2WindowController] may also implement this interface; an
/// [Oito2WindowScope] checks for it with `is` and, when [needsResizeEdges]
/// is true, places resize edges around the app.
abstract interface class Oito2WindowResizer {
  /// Whether the app has to draw its own resize edges, because the window
  /// has no native ones.
  bool get needsResizeEdges;

  /// Starts resizing the window from [edge] with the pointer that is
  /// currently pressed.
  Future<void> startResize(Oito2WindowEdge edge);
}

/// Exposes an [Oito2WindowController] to the widgets below it.
///
/// Place it at the root of the app, above `MaterialApp`. When [controller]
/// is an [Oito2WindowResizer] whose [Oito2WindowResizer.needsResizeEdges]
/// is true and [resizeEdges] is true, the scope also places invisible
/// resize edges, with resize cursors, along the borders of [child]: a
/// 6-pixel band on each side and 16-pixel corners. Pressing one and
/// dragging resizes the window. The edges cover the outermost pixels of
/// the app, title bar included, and leave while the window is maximized,
/// in full-screen mode or decorated by the system
/// ([Oito2WindowState.isServerDecorated]).
///
/// With [decorationMode], when [controller] is an [Oito2WindowDecorator],
/// the scope switches the window to that mode whenever it differs from
/// the controller's, such as when the user changes it in an
/// `Oito2AppearancePanel`.
class Oito2WindowScope extends StatelessWidget {
  /// Creates a scope that provides [controller] to [child].
  const Oito2WindowScope({
    super.key,
    required this.controller,
    this.resizeEdges = true,
    this.decorationMode,
    required this.child,
  });

  /// The controller provided to descendant widgets, or null when the app
  /// doesn't control its window (for example on the web).
  final Oito2WindowController? controller;

  /// Whether to place resize edges around [child] when [controller] needs
  /// them; false leaves resizing to the app.
  final bool resizeEdges;

  /// The decoration mode to apply to a [controller] that is an
  /// [Oito2WindowDecorator]; null leaves the decorations to the
  /// controller.
  final Oito2DecorationMode? decorationMode;

  /// The app.
  final Widget child;

  /// Returns the controller of the closest enclosing [Oito2WindowScope], or
  /// null when there is none.
  static Oito2WindowController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_Oito2WindowScopeData>()
        ?.controller;
  }

  @override
  Widget build(BuildContext context) {
    var content = child;
    if (controller
        case final Oito2WindowController window &&
            final Oito2WindowResizer resizer
        when resizeEdges && resizer.needsResizeEdges) {
      content = Oito2WindowResizeEdges(
        state: window.state,
        resizer: resizer,
        child: child,
      );
    }
    // Always in the tree, so setting or clearing the mode keeps the
    // state of the app below.
    content = _DecorationModeApplier(
      decorator: switch (controller) {
        final Oito2WindowDecorator decorator => decorator,
        _ => null,
      },
      mode: decorationMode,
      child: content,
    );
    return _Oito2WindowScopeData(controller: controller, child: content);
  }
}

/// Switches [decorator] to [mode] when it is inserted and whenever [mode]
/// or [decorator] change, unless the decorator already uses [mode] or
/// either is null.
class _DecorationModeApplier extends StatefulWidget {
  const _DecorationModeApplier({
    required this.decorator,
    required this.mode,
    required this.child,
  });

  final Oito2WindowDecorator? decorator;
  final Oito2DecorationMode? mode;
  final Widget child;

  @override
  State<_DecorationModeApplier> createState() => _DecorationModeApplierState();
}

class _DecorationModeApplierState extends State<_DecorationModeApplier> {
  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void didUpdateWidget(_DecorationModeApplier oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode ||
        oldWidget.decorator != widget.decorator) {
      _apply();
    }
  }

  void _apply() {
    final decorator = widget.decorator;
    final mode = widget.mode;
    if (decorator != null && mode != null && decorator.decorationMode != mode) {
      unawaited(decorator.setDecorationMode(mode));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Provides the controller of an [Oito2WindowScope].
class _Oito2WindowScopeData extends InheritedWidget {
  const _Oito2WindowScopeData({required this.controller, required super.child});

  final Oito2WindowController? controller;

  @override
  bool updateShouldNotify(_Oito2WindowScopeData oldWidget) =>
      controller != oldWidget.controller;
}
