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

//! The value types of the tokens.

/// A color in the sRGB space, with 8 bits per channel.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Color {
    /// Red, from 0 to 255.
    pub r: u8,
    /// Green, from 0 to 255.
    pub g: u8,
    /// Blue, from 0 to 255.
    pub b: u8,
    /// Opacity, from 0 (transparent) to 255 (opaque).
    pub a: u8,
}

impl Color {
    /// Returns the color of a `0xAARRGGBB` value.
    pub const fn from_argb(argb: u32) -> Self {
        let [a, r, g, b] = argb.to_be_bytes();
        Self { r, g, b, a }
    }

    /// Returns the color as a `0xAARRGGBB` value.
    pub const fn argb(self) -> u32 {
        u32::from_be_bytes([self.a, self.r, self.g, self.b])
    }

    /// Returns the channels as `[r, g, b, a]`.
    pub const fn rgba(self) -> [u8; 4] {
        [self.r, self.g, self.b, self.a]
    }
}

/// The control points of a cubic Bézier easing curve, from `(0, 0)` to
/// `(1, 1)`.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct CubicBezier {
    /// X of the first control point, from 0 to 1.
    pub x1: f64,
    /// Y of the first control point.
    pub y1: f64,
    /// X of the second control point, from 0 to 1.
    pub x2: f64,
    /// Y of the second control point.
    pub y2: f64,
}

impl CubicBezier {
    /// Returns the curve with control points `(x1, y1)` and `(x2, y2)`.
    pub const fn new(x1: f64, y1: f64, x2: f64, y2: f64) -> Self {
        Self { x1, y1, x2, y2 }
    }
}

/// A text style: sizes in logical pixels, the line height a multiple of the
/// font size.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct TextStyle {
    /// The font family name.
    pub font_family: &'static str,
    /// The font size.
    pub font_size: f64,
    /// The font weight, from 1 to 1000.
    pub font_weight: u16,
    /// Extra space between letters.
    pub letter_spacing: f64,
    /// The line height, as a multiple of the font size.
    pub line_height: f64,
}
