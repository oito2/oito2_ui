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

import '../theme/extensions/shape_theme.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/contrast.dart';
import '../l10n/oito2_localizations.dart';
import '../theme/extensions/spacing_theme.dart';
import '../tokens/colors.dart';
import 'info.dart';
import 'progress.dart';
import 'widget_helpers.dart';

/// Where an [Oito2Toaster] stacks its toasts.
enum Oito2ToasterPlacement {
  /// The top start corner.
  topStart(AlignmentDirectional.topStart),

  /// The top center.
  top(AlignmentDirectional.topCenter),

  /// The top end corner.
  topEnd(AlignmentDirectional.topEnd),

  /// The bottom start corner.
  bottomStart(AlignmentDirectional.bottomStart),

  /// The bottom center.
  bottom(AlignmentDirectional.bottomCenter),

  /// The bottom end corner.
  bottomEnd(AlignmentDirectional.bottomEnd);

  const Oito2ToasterPlacement(this.alignment);

  /// The alignment of the stack in the toaster's area.
  final AlignmentDirectional alignment;

  /// Whether the stack sits at the top edge, so toasts enter from above
  /// and the oldest sits on top.
  bool get isTop => alignment.y < 0;
}

/// A short notification shown by an [Oito2Toaster].
@immutable
class Oito2Toast {
  /// Creates a toast.
  const Oito2Toast({
    required this.title,
    this.description,
    this.type,
    this.actionLabel,
    this.onAction,
    this.duration = const Duration(seconds: 4),
    this.loading = false,
    this.dismissible = true,
  });

  /// The message, shown in bold.
  final String title;

  /// Optional detail text shown below [title].
  final String? description;

  /// The kind of message, shown as a colored icon; none when null.
  final Oito2InfoType? type;

  /// The label of the action button; the button shows only when
  /// [onAction] is also set.
  final String? actionLabel;

  /// Called when the action button is pressed; the toast is then
  /// dismissed.
  final VoidCallback? onAction;

  /// How long the toast stays; it stays until dismissed when null. The
  /// time doesn't run while the pointer or the focus is on a toast.
  final Duration? duration;

  /// Whether the toast shows a spinner instead of an icon and stays
  /// until it is updated or dismissed.
  final bool loading;

  /// Whether the toast has a dismiss button and closes on Escape.
  final bool dismissible;
}

/// A reference to a toast passed to [Oito2ToasterState.show], used to
/// update or dismiss it.
class Oito2ToastHandle {
  Oito2ToastHandle._(this._toaster, this._entry);

  final Oito2ToasterState _toaster;
  final _ToastEntry _entry;

  /// Whether the toast is still shown or waiting to be shown.
  bool get isActive => !_entry.closing && _toaster._entries.contains(_entry);

  /// Replaces the toast's content and restarts its time; does nothing once
  /// the toast is dismissed.
  void update(Oito2Toast toast) => _toaster._update(_entry, toast);

  /// Dismisses the toast with its exit animation; does nothing when it is
  /// already dismissed.
  void dismiss() => _toaster._dismiss(_entry);
}

/// The mutable state of a toast in a toaster: its content, closing flag
/// and auto-dismiss timer.
class _ToastEntry {
  _ToastEntry(this.toast);

  static int _nextId = 0;

  final int id = _nextId++;
  Oito2Toast toast;
  bool closing = false;
  Duration? remaining;
  DateTime? startedAt;
  Timer? timer;

  /// Cancels the auto-dismiss timer, keeping the time it had left in
  /// [remaining].
  void stop() {
    final started = startedAt;
    if (timer != null && started != null && remaining != null) {
      remaining = remaining! - DateTime.now().difference(started);
    }
    timer?.cancel();
    timer = null;
    startedAt = null;
  }
}

/// Shows [Oito2Toast]s above [child], usually the whole app: wrap the
/// navigator in `MaterialApp.builder` with it, then call
/// `Oito2Toaster.of(context).show(...)`.
///
/// At most [maxVisible] toasts show at a time, the oldest nearest the
/// [placement] edge; newer ones wait for room. Each toast is announced
/// to assistive technologies, closes on Escape while focused, and its
/// time stops while the pointer or the focus is on the stack.
class Oito2Toaster extends StatefulWidget {
  /// Creates a toaster.
  ///
  /// Throws an [AssertionError] in debug builds when [maxVisible] is not
  /// positive.
  const Oito2Toaster({
    super.key,
    required this.child,
    this.placement = Oito2ToasterPlacement.bottom,
    this.maxVisible = 3,
    this.maxWidth = 420,
  }) : assert(maxVisible > 0);

  /// The content below the toasts.
  final Widget child;

  /// Where the toasts stack.
  final Oito2ToasterPlacement placement;

  /// The largest number of toasts shown at a time.
  final int maxVisible;

  /// The largest width of the toast stack, in logical pixels.
  final double maxWidth;

  /// Returns the state of the closest [Oito2Toaster] above [context].
  ///
  /// Throws an [AssertionError] in debug builds, and a [TypeError] in
  /// release builds, when there is none; see [maybeOf].
  static Oito2ToasterState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'No Oito2Toaster above this context.');
    return state!;
  }

  /// Returns the state of the closest [Oito2Toaster] above [context], or
  /// null when there is none.
  static Oito2ToasterState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<Oito2ToasterState>();

  @override
  State<Oito2Toaster> createState() => Oito2ToasterState();
}

/// The state of an [Oito2Toaster], which queues, shows and times the
/// toasts.
class Oito2ToasterState extends State<Oito2Toaster> {
  /// Creates the state of an [Oito2Toaster], with no toasts queued.
  Oito2ToasterState();

  final List<_ToastEntry> _entries = [];
  late final OverlayEntry _content = OverlayEntry(
    maintainState: true,
    builder: (_) => widget.child,
  );
  late final OverlayEntry _layer = OverlayEntry(builder: _buildLayer);
  bool _hovered = false;
  bool _focused = false;

  bool get _paused => _hovered || _focused;

  /// Queues [toast], shown at once when there is room, and returns a handle
  /// to update or dismiss it.
  Oito2ToastHandle show(Oito2Toast toast) {
    final entry = _ToastEntry(toast);
    _entries.add(entry);
    _layer.markNeedsBuild();
    _syncTimers();
    return Oito2ToastHandle._(this, entry);
  }

  /// Shows [loading] until [future] completes, then replaces it with the
  /// toast that [success] builds from the value or [error] builds from the
  /// error, and returns [future].
  ///
  /// The toast is not replaced when it was dismissed meanwhile. An error
  /// thrown by [success] or [error] is reported to [FlutterError.reportError].
  Future<T> promise<T>(
    Future<T> future, {
    required Oito2Toast loading,
    required Oito2Toast Function(T value) success,
    required Oito2Toast Function(Object error) error,
  }) {
    final handle = show(loading);
    // An error thrown by success or error is reported instead of escaping
    // as an unhandled asynchronous error.
    void report(Object exception, StackTrace stack) => FlutterError.reportError(
      FlutterErrorDetails(
        exception: exception,
        stack: stack,
        library: 'oito2_ui',
        context: ErrorDescription('while building a promise toast'),
      ),
    );
    future
        .then(
          (value) {
            if (mounted && handle.isActive) handle.update(success(value));
          },
          onError: (Object e) {
            if (mounted && handle.isActive) handle.update(error(e));
          },
        )
        .catchError((Object e, StackTrace stack) => report(e, stack));
    return future;
  }

  /// Dismisses every toast, shown or waiting.
  void dismissAll() {
    _close(_entries.where((entry) => !entry.closing).toList());
  }

  /// Replaces the content of [entry] and resets its time.
  void _update(_ToastEntry entry, Oito2Toast toast) {
    if (!_entries.contains(entry) || entry.closing) return;
    entry
      ..stop()
      ..toast = toast
      ..remaining = null;
    _refresh();
  }

  /// Starts closing [entry]; its view removes it after the exit animation.
  void _dismiss(_ToastEntry entry) {
    if (!_entries.contains(entry) || entry.closing) return;
    _close([entry]);
  }

  /// Marks [entries] as closing. Shown entries leave once their exit
  /// animation ends; waiting entries have no view to animate, so they are
  /// removed at once.
  void _close(List<_ToastEntry> entries) {
    final shown = _visible.toSet();
    for (final entry in entries) {
      entry
        ..stop()
        ..closing = true;
      if (!shown.contains(entry)) _entries.remove(entry);
    }
    _refresh();
  }

  /// Drops [entry] once its exit animation has finished.
  void _removed(_ToastEntry entry) {
    if (!mounted) return;
    _entries.remove(entry);
    _refresh();
  }

  /// Rebuilds the toast layer only; the app content doesn't change.
  void _refresh() {
    if (!mounted) return;
    _layer.markNeedsBuild();
    _syncTimers();
  }

  /// The entries that have room on screen, oldest first.
  List<_ToastEntry> get _visible =>
      _entries.take(widget.maxVisible).toList(growable: false);

  /// Runs the time of the visible toasts that have one, unless paused.
  void _syncTimers() {
    for (final entry in _visible) {
      final duration = entry.toast.duration;
      if (entry.closing || entry.toast.loading || duration == null) continue;
      entry.remaining ??= duration;
      if (_paused) {
        entry.stop();
      } else if (entry.timer == null) {
        entry
          ..startedAt = DateTime.now()
          ..timer = Timer(entry.remaining!, () => _dismiss(entry));
      }
    }
  }

  /// Records whether the pointer or the focus is on the stack, pausing or
  /// resuming the toast timers.
  void _setPaused({bool? hovered, bool? focused}) {
    _hovered = hovered ?? _hovered;
    _focused = focused ?? _focused;
    _syncTimers();
  }

  @override
  void didUpdateWidget(Oito2Toaster oldWidget) {
    super.didUpdateWidget(oldWidget);
    _content.markNeedsBuild();
    _layer.markNeedsBuild();
    _syncTimers();
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.timer?.cancel();
    }
    for (final entry in [_content, _layer]) {
      entry
        ..remove()
        ..dispose();
    }
    super.dispose();
  }

  /// Builds the overlay layer holding the stack of visible toasts.
  Widget _buildLayer(BuildContext context) {
    final placement = widget.placement;
    final visible = _visible;
    return SafeArea(
      child: Align(
        alignment: placement.alignment,
        child: Padding(
          padding: EdgeInsets.all(Oito2SpacingTheme.of(context).md),
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: Oito2Localizations.of(context).notifications,
            child: MouseRegion(
              onEnter: (_) => _setPaused(hovered: true),
              onExit: (_) => _setPaused(hovered: false),
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onFocusChange: (focused) => _setPaused(focused: focused),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: widget.maxWidth),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: switch (placement) {
                      Oito2ToasterPlacement.topStart ||
                      Oito2ToasterPlacement.bottomStart =>
                        CrossAxisAlignment.start,
                      Oito2ToasterPlacement.topEnd ||
                      Oito2ToasterPlacement.bottomEnd => CrossAxisAlignment.end,
                      _ => CrossAxisAlignment.center,
                    },
                    verticalDirection: placement.isTop
                        ? VerticalDirection.down
                        : VerticalDirection.up,
                    children: [
                      for (final entry in visible)
                        _ToastView(
                          key: ValueKey(entry.id),
                          toast: entry.toast,
                          closing: entry.closing,
                          fromTop: placement.isTop,
                          onDismiss: () => _dismiss(entry),
                          onRemoved: () => _removed(entry),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Overlay(initialEntries: [_content, _layer]);
  }
}

/// One animated toast: slides and fades in when shown, and out when
/// [closing] turns true, then calls [onRemoved].
class _ToastView extends StatefulWidget {
  const _ToastView({
    super.key,
    required this.toast,
    required this.closing,
    required this.fromTop,
    required this.onDismiss,
    required this.onRemoved,
  });

  final Oito2Toast toast;
  final bool closing;
  final bool fromTop;
  final VoidCallback onDismiss;
  final VoidCallback onRemoved;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _controller.duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 220);
    if (_controller.isDismissed && !widget.closing) _controller.forward();
  }

  @override
  void didUpdateWidget(_ToastView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.closing && !oldWidget.closing) {
      _controller.reverse().whenComplete(() {
        if (mounted) widget.onRemoved();
      });
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// The icon color of [type], taken from the status palette of the
  /// opposite brightness and raised to non-text contrast on the inverse
  /// surface.
  Color _typeColor(Oito2InfoType type, ColorScheme scheme) {
    final inverse = scheme.brightness == Brightness.light
        ? Brightness.dark
        : Brightness.light;
    final status = Oito2StatusPalette.of(inverse);
    final color = switch (type) {
      Oito2InfoType.information => status.info,
      Oito2InfoType.success => status.success,
      Oito2InfoType.warning => status.warning,
      Oito2InfoType.danger => status.error,
      Oito2InfoType.important => scheme.inversePrimary,
    };
    return Oito2Contrast.ensure(color, [
      scheme.inverseSurface,
    ], Oito2Contrast.nonTextAA);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final toast = widget.toast;
    final foreground = scheme.onInverseSurface;
    final actionColor = Oito2Contrast.ensure(scheme.inversePrimary, [
      scheme.inverseSurface,
    ], Oito2Contrast.textAA);
    final type = toast.type;
    final leading = toast.loading
        ? Oito2CircularProgressIndicator(size: 18, color: foreground)
        : type == null
        ? null
        : Icon(
            type.icon,
            size: 18,
            color: _typeColor(type, scheme),
            semanticLabel: type.labelIn(Oito2Localizations.of(context)),
          );
    final description = toast.description;

    Widget content = Material(
      color: scheme.inverseSurface,
      elevation: 6,
      shadowColor: scheme.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: Oito2ShapeTheme.of(context).mAll,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          Oito2SpacingTheme.of(context).lg,
          Oito2SpacingTheme.of(context).sm,
          Oito2SpacingTheme.of(context).sm,
          Oito2SpacingTheme.of(context).sm,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: foreground),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Oito2SpacingTheme.of(context).sm,
              children: [
                ?leading,
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: Oito2SpacingTheme.of(context).xs,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          toast.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (description != null)
                          Text(
                            description,
                            style: TextStyle(
                              color: foreground.withValues(alpha: 0.8),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (toast.actionLabel != null && toast.onAction != null)
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: actionColor),
                    onPressed: () {
                      toast.onAction!();
                      widget.onDismiss();
                    },
                    child: Text(toast.actionLabel!),
                  ),
                if (toast.dismissible)
                  IconButton(
                    tooltip: Oito2Localizations.of(context).dismiss,
                    color: foreground,
                    style: IconButton.styleFrom(
                      tapTargetSize: padsTapTargets(context)
                          ? MaterialTapTargetSize.padded
                          : MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: widget.onDismiss,
                    icon: const Icon(LucideIcons.x, size: 16),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    content = Semantics(
      container: true,
      liveRegion: true,
      child: CallbackShortcuts(
        bindings: {
          if (toast.dismissible)
            const SingleActivator(LogicalKeyboardKey.escape): widget.onDismiss,
        },
        child: content,
      ),
    );
    final curved = _curved;
    return SizeTransition(
      sizeFactor: curved,
      alignment: widget.fromTop ? Alignment.bottomCenter : Alignment.topCenter,
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: Offset(0, widget.fromTop ? -0.3 : 0.3),
            end: Offset.zero,
          ).animate(curved),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: Oito2SpacingTheme.of(context).xs,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
