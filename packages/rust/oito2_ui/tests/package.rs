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

//! Tests of the generated constants, texts and word lists against the
//! source files and the conformance vectors.

mod support;

use std::collections::BTreeMap;

use oito2_ui::password_lists::{COMMON_PASSWORDS, COMMON_WORDS};
use oito2_ui::{Locale, Strings};

#[test]
fn constants_equal_the_source_tokens() {
    let expected = support::expected_tokens();
    let actual: BTreeMap<String, serde_json::Value> = support::token_manifest::tokens()
        .into_iter()
        .map(|(path, value)| (path.to_string(), value))
        .collect();
    assert_eq!(
        actual.keys().collect::<Vec<_>>(),
        expected.keys().collect::<Vec<_>>()
    );
    for (path, value) in &expected {
        assert_eq!(&actual[path], value, "{path}");
    }
}

#[test]
fn references_name_their_target() {
    use oito2_ui::tokens::color;
    assert_eq!(color::STATUS_LIGHT_LINK, color::STATUS_LIGHT_INFO);
    assert_eq!(color::STATUS_DARK_LINK, color::STATUS_DARK_INFO);
}

#[test]
fn messages_follow_the_conformance_vectors() {
    for case in support::cases("l10n/messages") {
        let input = &case["input"];
        let locale = input["locale"].as_str().unwrap();
        let strings = Strings::for_locale(locale);
        assert_eq!(strings.locale().tag(), locale);
        let message = input["message"].as_str().unwrap();
        let text =
            support::l10n_manifest::call(&strings, message, input["args"].as_object().unwrap())
                .unwrap_or_else(|| panic!("unknown message {message}"));
        assert_eq!(text, case["expected"].as_str().unwrap(), "{input}");
    }
}

#[test]
fn locales_fall_back_as_the_vectors_say() {
    for case in support::cases("l10n/locale-fallback") {
        let tag = case["input"]["locale"].as_str().unwrap();
        assert_eq!(
            Locale::resolve(tag).tag(),
            case["expected"].as_str().unwrap(),
            "{tag:?}"
        );
    }
    assert_eq!(Locale::ALL[0], Locale::resolve("xx"));
}

#[test]
fn word_lists_equal_their_data_files_and_are_sorted() {
    for (list, file) in [
        (COMMON_PASSWORDS, "data/password/common-passwords.txt"),
        (COMMON_WORDS, "data/password/common-words.txt"),
    ] {
        let lines: Vec<String> = support::read(file).lines().map(str::to_string).collect();
        assert_eq!(list, lines.as_slice(), "{file}");
        assert!(list.windows(2).all(|w| w[0] < w[1]), "{file} is sorted");
    }
}
