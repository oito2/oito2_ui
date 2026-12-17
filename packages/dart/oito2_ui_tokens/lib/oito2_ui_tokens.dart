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

/// Design tokens of OITO2 UI as pure Dart constants: colors as `0xAARRGGBB`
/// integers, dimensions in logical pixels, durations, easing curves and
/// text styles; the texts of the widgets in English and Brazilian
/// Portuguese; and the word lists of the password strength estimate.
///
/// The constants are generated from the design system's DTCG source files,
/// each class holding one top-level token group; the texts from its text
/// catalog ([Oito2Strings]); the lists from its data files
/// ([Oito2PasswordLists]).
library;

export 'src/l10n.g.dart';
export 'src/password_lists.g.dart';
export 'src/tokens.g.dart';
export 'src/types.dart';
