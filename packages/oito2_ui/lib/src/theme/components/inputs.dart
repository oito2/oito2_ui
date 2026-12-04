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

import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../tokens/geometry.dart';
import 'component_context.dart';

/// Returns the theme of input fields: a soft `surfaceContainerHigh` fill,
/// a 1-pixel `outline` border that reaches 3:1 against the surface, a
/// 2-pixel focus border in the text-safe primary tone and error borders
/// and messages in the text-safe error tone. While the pointer is over an
/// enabled field that isn't focused, a translucent halo of that tone (the
/// error tone on an error) surrounds the border.
///
/// The borders come from one [WidgetStateInputBorder] in `border`; the
/// per-state border fields are left null so that it applies.
///
/// A single-line field is [ComponentThemeContext.controlHeight] tall, the
/// height of the buttons, with or without prefix and suffix icons: the
/// vertical padding centers one line of `bodyLarge` text in that height,
/// net of the platform's visual density adjustment, and the icon boxes
/// are as wide as the field is tall, with no minimum height. Helper and
/// error text are laid out below that height.
InputDecorationThemeData buildInputDecorationTheme(ComponentThemeContext c) {
  HaloOutlineInputBorder border(Color color, {double width = 1, Color? halo}) =>
      HaloOutlineInputBorder(
        borderRadius: c.shape.sAll,
        borderSide: BorderSide(color: color, width: width),
        halo: halo == null
            ? BorderSide.none
            : BorderSide(
                color: ComponentThemeContext.fade(halo, 0.16),
                width: HaloOutlineInputBorder.haloWidth,
              ),
      );
  final error = c.semantic.errorText;
  final height = c.controlHeight;
  final iconBox = BoxConstraints(minWidth: height);
  return InputDecorationThemeData(
    filled: true,
    fillColor: c.scheme.surfaceContainerHigh,
    isDense: true,
    contentPadding: EdgeInsets.symmetric(
      horizontal: Oito2Spacing.md,
      vertical:
          (height -
              inputLineHeight(c) -
              c.platform.visualDensity.baseSizeAdjustment.dy) /
          2,
    ),
    prefixIconConstraints: iconBox,
    suffixIconConstraints: iconBox,
    // One border resolved by state, so hovering can add the halo.
    border: WidgetStateInputBorder.resolveWith((states) {
      final hasError = states.contains(WidgetState.error);
      if (states.contains(WidgetState.disabled)) {
        return hasError
            ? border(error)
            : border(ComponentThemeContext.fade(c.scheme.onSurface, 0.12));
      }
      if (states.contains(WidgetState.focused)) {
        return border(
          hasError ? error : c.indicator,
          width: Oito2Sizes.focusBorderWidth,
        );
      }
      final hovered = states.contains(WidgetState.hovered);
      return hasError
          ? border(error, halo: hovered ? error : null)
          : border(c.scheme.outline, halo: hovered ? c.indicator : null);
    }),
    hintStyle: c.textTheme.bodyMedium?.copyWith(
      color: c.scheme.onSurfaceVariant,
    ),
    labelStyle: c.textTheme.bodyMedium?.copyWith(
      color: c.scheme.onSurfaceVariant,
    ),
    floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
      final color = states.contains(WidgetState.error)
          ? error
          : states.contains(WidgetState.focused)
          ? c.indicator
          : c.scheme.onSurfaceVariant;
      return (c.textTheme.bodyMedium ?? const TextStyle()).copyWith(
        color: color,
      );
    }),
    helperStyle: c.textTheme.bodySmall?.copyWith(
      color: c.scheme.onSurfaceVariant,
    ),
    errorStyle: c.textTheme.bodySmall?.copyWith(color: error),
    prefixIconColor: c.scheme.onSurfaceVariant,
    suffixIconColor: c.scheme.onSurfaceVariant,
  );
}

/// Returns the height of one line of input text: the `bodyLarge` font size
/// times its line height, which is what `TextField` uses by default. Sizes
/// and heights missing from the text theme come from the `englishLike2021`
/// geometry that `Theme.of` merges in at run time.
double inputLineHeight(ComponentThemeContext c) {
  final style = c.textTheme.bodyLarge;
  final geometry = Typography.englishLike2021.bodyLarge!;
  final fontSize = style?.fontSize ?? geometry.fontSize!;
  return fontSize * (style?.height ?? geometry.height!);
}

/// Returns the theme of text selection: the primary fill at 35% alpha,
/// with the cursor and handles in the text-safe primary tone.
TextSelectionThemeData buildTextSelectionTheme(ComponentThemeContext c) {
  return TextSelectionThemeData(
    selectionColor: ComponentThemeContext.fade(c.scheme.primary, 0.35),
    cursorColor: c.indicator,
    selectionHandleColor: c.indicator,
  );
}

/// Returns the theme of search bars, such as the one of
/// `SearchAnchor.bar`, with the look of the input fields: the control
/// height, the `s` radius, the `surfaceContainerHigh` fill, a 1-pixel
/// `outline` border and a 2-pixel border in the text-safe primary tone
/// while focused.
SearchBarThemeData buildSearchBarTheme(ComponentThemeContext c) {
  final height = c.controlHeight;
  return SearchBarThemeData(
    elevation: const WidgetStatePropertyAll(0),
    backgroundColor: WidgetStatePropertyAll(c.scheme.surfaceContainerHigh),
    shadowColor: const WidgetStatePropertyAll(Colors.transparent),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    side: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? BorderSide(color: c.indicator, width: Oito2Sizes.focusBorderWidth)
          : BorderSide(color: c.scheme.outline),
    ),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: c.shape.sAll),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: Oito2Spacing.sm),
    ),
    textStyle: WidgetStatePropertyAll(c.textTheme.bodyLarge),
    hintStyle: WidgetStatePropertyAll(
      c.textTheme.bodyMedium?.copyWith(color: c.scheme.onSurfaceVariant),
    ),
    constraints: BoxConstraints(
      minWidth: 240,
      maxWidth: 800,
      minHeight: height,
      maxHeight: height,
    ),
  );
}

/// Returns the theme of dropdown menus: [inputDecorationTheme] for the
/// anchor field and [menuStyle] for the list.
DropdownMenuThemeData buildDropdownMenuTheme(
  ComponentThemeContext c,
  InputDecorationThemeData inputDecorationTheme,
  MenuStyle menuStyle,
) {
  return DropdownMenuThemeData(
    inputDecorationTheme: inputDecorationTheme,
    menuStyle: menuStyle,
    textStyle: c.textTheme.bodyMedium,
  );
}

/// An [OutlineInputBorder] that can draw a [halo] around its outside, as
/// the input theme does while the pointer is over a field.
///
/// The halo is [halo] wide and drawn outside the border rectangle, with
/// corners that follow the border radius; it interpolates with other
/// outline borders, so it fades in and out with the state changes of the
/// field.
class HaloOutlineInputBorder extends OutlineInputBorder {
  /// Creates an outline border with an optional [halo].
  const HaloOutlineInputBorder({
    super.borderSide,
    super.borderRadius,
    super.gapPadding,
    this.halo = BorderSide.none,
  });

  /// The width of the hover halo of the input theme, in logical pixels.
  static const double haloWidth = 3;

  /// The color and width of the ring drawn outside the border; none draws
  /// nothing.
  final BorderSide halo;

  @override
  HaloOutlineInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
    BorderSide? halo,
  }) => HaloOutlineInputBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
    gapPadding: gapPadding ?? this.gapPadding,
    halo: halo ?? this.halo,
  );

  /// Returns the halo of [border], or an invisible one of this halo's
  /// color for an outline border without one.
  BorderSide _haloOf(OutlineInputBorder border) =>
      border is HaloOutlineInputBorder
      ? border.halo
      : BorderSide(color: halo.color.withValues(alpha: 0), width: 0);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is OutlineInputBorder) {
      return HaloOutlineInputBorder(
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
        borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
        gapPadding: lerpDouble(a.gapPadding, gapPadding, t)!,
        halo: BorderSide.lerp(_haloOf(a), halo, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is OutlineInputBorder) {
      return HaloOutlineInputBorder(
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
        borderRadius: BorderRadius.lerp(borderRadius, b.borderRadius, t)!,
        gapPadding: lerpDouble(gapPadding, b.gapPadding, t)!,
        halo: BorderSide.lerp(halo, _haloOf(b), t),
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (halo.style != BorderStyle.none && halo.width > 0) {
      canvas.drawRRect(
        borderRadius.toRRect(rect).inflate(halo.width / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = halo.width
          ..color = halo.color,
      );
    }
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HaloOutlineInputBorder &&
      other.borderSide == borderSide &&
      other.borderRadius == borderRadius &&
      other.gapPadding == gapPadding &&
      other.halo == halo;

  @override
  int get hashCode => Object.hash(borderSide, borderRadius, gapPadding, halo);
}
