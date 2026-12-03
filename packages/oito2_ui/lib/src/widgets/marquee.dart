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

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'utilities.dart';
import 'widget_helpers.dart';

/// Scrolls [child] continuously when it is longer than the space it has,
/// such as a news ticker or a long song title.
///
/// The child moves toward the start (up when vertical), or the other way
/// with [reverse], at [speed] logical pixels per second, followed by a
/// copy after [gap]. With [pauseOnHover], it stops while the pointer or
/// the focus is on it. A tap or a click pauses it and another one resumes
/// it, and it takes the keyboard focus, where Enter or Space pause and
/// resume it too, so it can always be stopped. It stays still at its
/// start when animations are disabled. [fadeEdges] fades the content at
/// both ends. A child that fits doesn't move; while it fits or animations
/// are disabled, the marquee takes neither taps nor the focus. Assistive
/// technologies read the child once.
///
/// While it scrolls, [child] is built twice, side by side, so it must not
/// hold a [GlobalKey], and each copy keeps its own state: a plain child,
/// such as text or icons, fits best.
class Oito2Marquee extends StatefulWidget {
  /// Creates a marquee.
  ///
  /// Throws an [AssertionError] in debug mode when [speed] is not greater
  /// than zero.
  const Oito2Marquee({
    super.key,
    required this.child,
    this.axis = Axis.horizontal,
    this.reverse = false,
    this.speed = 40,
    this.gap = 32,
    this.pauseOnHover = true,
    this.fadeEdges = true,
    this.fadeExtent = 24,
  }) : assert(speed > 0);

  /// The scrolling content.
  final Widget child;

  /// The direction of the scroll.
  final Axis axis;

  /// Whether the content moves toward the end (down when vertical).
  final bool reverse;

  /// The speed in logical pixels per second.
  final double speed;

  /// The space between the content and its copy.
  final double gap;

  /// Whether the pointer or the focus stops the scroll while on the
  /// marquee; a tap, Enter or Space pause and resume it either way.
  final bool pauseOnHover;

  /// Whether the content fades at both ends.
  final bool fadeEdges;

  /// The length of the fades.
  final double fadeExtent;

  @override
  State<Oito2Marquee> createState() => _Oito2MarqueeState();
}

class _Oito2MarqueeState extends State<Oito2Marquee>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  Duration _last = Duration.zero;

  /// The scroll offset, updated every frame without rebuilding the strip.
  final _offset = ValueNotifier<double>(0);
  double _extent = 0;
  double _viewport = 0;
  bool _hovered = false;
  bool _focused = false;

  /// Whether a tap, Enter or Space paused the scroll.
  bool _paused = false;

  bool get _horizontal => widget.axis == Axis.horizontal;

  bool get _overflows => _extent > _viewport && _viewport > 0;

  bool get _shouldRun {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final paused = _paused || (widget.pauseOnHover && (_hovered || _focused));
    return _overflows && !reduced && !paused;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Oito2Marquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A change of pauseOnHover while hovered or focused starts or stops
    // the scroll at once.
    _sync();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _offset.dispose();
    super.dispose();
  }

  /// Starts or stops the ticker to match [_shouldRun], and resets the
  /// offset when the child fits or animations are disabled.
  void _sync() {
    if (_shouldRun && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!_shouldRun && _ticker.isActive) {
      _ticker.stop();
    }
    if (!_overflows ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _offset.value = 0;
    }
  }

  /// Advances the offset by the time elapsed since the previous frame,
  /// wrapping it at one content length plus the gap.
  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final period = _extent + widget.gap;
    _offset.value = (_offset.value + widget.speed * dt) % period;
  }

  /// Pauses a running scroll, or resumes a paused one.
  void _togglePause() => setState(() {
    _paused = !_paused;
    _sync();
  });

  /// Pauses or resumes the scroll on Enter or Space.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.enter &&
        key != LogicalKeyboardKey.numpadEnter &&
        key != LogicalKeyboardKey.space) {
      return KeyEventResult.ignored;
    }
    _togglePause();
    return KeyEventResult.handled;
  }

  /// Records the child's length along the axis and resyncs after the
  /// frame when it changes.
  void _onSize(Size size) {
    final extent = _horizontal ? size.width : size.height;
    if (extent == _extent) return;
    _extent = extent;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(_sync);
    });
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = _horizontal
            ? constraints.maxWidth
            : constraints.maxHeight;
        if (viewport != _viewport) {
          _viewport = viewport;
          SchedulerBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(_sync);
          });
        }
        final overflows = _overflows;
        final measured = SizeReporter(onSize: _onSize, child: widget.child);
        final strip = Flex(
          direction: widget.axis,
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            measured,
            if (overflows) ...[
              SizedBox(
                width: _horizontal ? widget.gap : null,
                height: _horizontal ? null : widget.gap,
              ),
              ExcludeSemantics(child: widget.child),
            ],
          ],
        );
        // Whether the strip moves toward negative offsets: toward the
        // reading start, or up when vertical, unless reversed.
        final towardNegative = _horizontal
            ? (rtl == widget.reverse)
            : !widget.reverse;
        final period = _extent + widget.gap;
        final startAligned = _horizontal && rtl && !overflows
            ? Alignment.centerRight
            : _horizontal
            ? Alignment.centerLeft
            : Alignment.topCenter;
        Widget content = UnconstrainedBox(
          constrainedAxis: _horizontal ? Axis.vertical : Axis.horizontal,
          alignment: startAligned,
          clipBehavior: Clip.hardEdge,
          child: ValueListenableBuilder<double>(
            valueListenable: _offset,
            child: strip,
            builder: (context, offset, strip) {
              final shift = !overflows
                  ? 0.0
                  : towardNegative
                  ? -offset
                  : offset - period;
              return Transform.translate(
                offset: _horizontal ? Offset(shift, 0) : Offset(0, shift),
                child: strip,
              );
            },
          ),
        );
        if (widget.fadeEdges && overflows && viewport.isFinite) {
          final stop = (widget.fadeExtent / viewport).clamp(0.0, 0.5);
          content = ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => LinearGradient(
              begin: _horizontal ? Alignment.centerLeft : Alignment.topCenter,
              end: _horizontal ? Alignment.centerRight : Alignment.bottomCenter,
              colors: const [
                Color(0x00000000),
                Color(0xFF000000),
                Color(0xFF000000),
                Color(0x00000000),
              ],
              stops: [0, stop, 1 - stop, 1],
            ).createShader(rect),
            child: content,
          );
        }
        // While the content can scroll, a tap, a click, Enter or Space
        // pause and resume it.
        final movable =
            overflows &&
            !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
        return MouseRegion(
          cursor: movable ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) => setState(() {
            _hovered = true;
            _sync();
          }),
          onExit: (_) => setState(() {
            _hovered = false;
            _sync();
          }),
          child: Oito2FocusBorder(
            borderRadius: Oito2ShapeTheme.of(context).sAll,
            child: Focus(
              canRequestFocus: movable,
              skipTraversal: !movable,
              onKeyEvent: _onKey,
              onFocusChange: (focused) => setState(() {
                _focused = focused;
                _sync();
              }),
              child: GestureDetector(
                behavior: movable
                    ? HitTestBehavior.opaque
                    : HitTestBehavior.deferToChild,
                excludeFromSemantics: true,
                onTap: movable ? _togglePause : null,
                child: content,
              ),
            ),
          ),
        );
      },
    );
  }
}
