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

//! Prints a few tokens and texts.

use oito2_ui::tokens::{color, motion, typography};
use oito2_ui::{Strings, TimeUnit};

fn main() {
    let accent = color::ACCENT_BLUE;
    println!("accent #{:08X} (ARGB)", accent.argb());
    let body = typography::SCALE_BODY_MEDIUM;
    println!(
        "{} {} px, line {} px",
        body.font_family,
        body.font_size,
        body.font_size * body.line_height
    );
    println!("fast transition: {:?}", motion::DURATION_FAST);
    for tag in ["en", "pt-BR"] {
        let texts = Strings::for_locale(tag);
        println!("{tag}: {}", texts.time_ago(3, TimeUnit::Minute));
    }
}
