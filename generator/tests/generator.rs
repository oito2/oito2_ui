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

//! Tests of the DTCG reader and of the generated outputs.

use std::fs;
use std::path::{Path, PathBuf};

use oito2_ui_gen::dtcg::{TokenFile, TokenSet, TokenType, TokenValue};
use serde_json::Value;

fn repo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .expect("generator/ has a parent")
        .to_path_buf()
}

fn source_files() -> Vec<PathBuf> {
    let mut files: Vec<PathBuf> = fs::read_dir(repo_root().join("tokens"))
        .expect("tokens/ exists")
        .map(|e| e.expect("readable entry").path())
        .filter(|p| p.to_string_lossy().ends_with(".tokens.json"))
        .collect();
    files.sort();
    files
}

fn parse(text: &str) -> Result<TokenSet, String> {
    let file = TokenFile::parse("test.tokens.json", text).map_err(|e| e.to_string())?;
    TokenSet::new(vec![file]).map_err(|e| e.to_string())
}

#[test]
fn every_source_file_survives_a_round_trip() {
    let files = source_files();
    assert!(!files.is_empty());
    for path in files {
        let text = fs::read_to_string(&path).unwrap();
        let original: Value = serde_json::from_str(&text).unwrap();
        let name = path.file_name().unwrap().to_string_lossy();
        let parsed = TokenFile::parse(&name, &text).unwrap();
        assert_eq!(parsed.to_json(), original, "{name}");
        let again = TokenFile::parse(&name, &parsed.to_json().to_string()).unwrap();
        assert_eq!(again, parsed, "{name}");
    }
}

#[test]
fn committed_outputs_are_up_to_date() {
    let root = repo_root();
    let sources = oito2_ui_gen::load_sources(&root).unwrap();
    let outputs = oito2_ui_gen::outputs(&sources).unwrap();
    assert!(
        oito2_ui_gen::stale(&root, &outputs).is_empty(),
        "run oito2-ui-gen to regenerate the outputs"
    );
}

#[test]
fn types_are_inherited_from_groups() {
    let set = parse(
        r#"{"a": {"$type": "dimension", "b": {"c": {"$value": {"value": 4, "unit": "px"}}}}}"#,
    )
    .unwrap();
    let token = set.get("a.b.c").unwrap();
    assert_eq!(token.inherited_type, Some(TokenType::Dimension));
}

#[test]
fn references_take_the_type_of_their_target() {
    let set = parse(
        r##"{"c": {"$type": "color",
            "a": {"$value": {"colorSpace": "srgb", "components": [1, 0, 0], "hex": "#ff0000"}},
            "b": {"$value": "{c.a}"}}}"##,
    )
    .unwrap();
    let b = set.get("c.b").unwrap();
    assert_eq!(b.value, TokenValue::Alias("c.a".into()));
    assert_eq!(set.type_of(b).unwrap(), TokenType::Color);
    assert_eq!(set.resolve(b).unwrap().dotted(), "c.a");
}

#[test]
fn invalid_sources_are_rejected() {
    let cases = [
        (r#"{"a": {"b": {"$value": 1}}}"#, "no $type"),
        (
            r#"{"a": {"$type": "shadow", "b": {"$value": 1}}}"#,
            "unsupported $type",
        ),
        (
            r#"{"a": {"$type": "number", "b.c": {"$value": 1}}}"#,
            "must not contain",
        ),
        (
            r#"{"a": {"$type": "number", "b": {"$value": "{a.x}"}}}"#,
            "unknown token",
        ),
        (
            r#"{"a": {"$type": "number", "b": {"$value": "{a.c}"}, "c": {"$value": "{a.b}"}}}"#,
            "circular reference",
        ),
        (
            r#"{"a": {"$type": "dimension", "b": {"$value": {"value": 1, "unit": "rem"}}}}"#,
            "unsupported dimension unit",
        ),
        (
            r##"{"a": {"$type": "color", "b": {"$value": {"colorSpace": "srgb", "components": [1, 0, 0], "hex": "#00ff00"}}}}"##,
            "does not match",
        ),
        (
            r#"{"a": {"$type": "color", "b": {"$value": {"colorSpace": "srgb", "components": [2, 0, 0]}}}}"#,
            "between 0 and 1",
        ),
        (
            r#"{"a": {"$type": "cubicBezier", "b": {"$value": [1.5, 0, 0, 1]}}}"#,
            "between 0 and 1",
        ),
        (
            r#"{"a": {"$type": "fontWeight", "b": {"$value": "fat"}}}"#,
            "named weight",
        ),
        (
            r#"{"a": {"$type": "typography", "b": {"$value": {"fontFamily": "Inter"}}}}"#,
            "missing member",
        ),
        (
            r#"{"n": {"$type": "number", "x": {"$value": 1}},
                "a": {"$type": "dimension", "b": {"$value": "{n.x}"}}}"#,
            "but the token's type is dimension",
        ),
        (
            r#"{"n": {"$type": "number", "x": {"$value": 1}},
                "t": {"$type": "typography", "b": {"$value": {"fontFamily": "Inter",
                    "fontSize": "{n.x}", "fontWeight": 400,
                    "letterSpacing": {"value": 0, "unit": "px"}, "lineHeight": 1.2}}}}"#,
            "expected dimension",
        ),
        (
            r#"{"a": {"$type": "number", "b": {"$value": 1, "$unknown": 2}}}"#,
            "unsupported token property",
        ),
    ];
    for (text, expected) in cases {
        let error = parse(text).expect_err(text);
        assert!(
            error.contains(expected),
            "{text}\n  got: {error}\n  expected: {expected}"
        );
    }
}

#[test]
fn two_files_cannot_define_the_same_top_group() {
    let a = TokenFile::parse(
        "a.tokens.json",
        r#"{"x": {"$type": "number", "y": {"$value": 1}}}"#,
    )
    .unwrap();
    let b = TokenFile::parse(
        "b.tokens.json",
        r#"{"x": {"$type": "number", "z": {"$value": 2}}}"#,
    )
    .unwrap();
    let error = TokenSet::new(vec![a, b]).unwrap_err();
    assert!(error.to_string().contains("defined in both"));
}

#[test]
fn dart_output_uses_dart_literals() {
    let set = parse(
        r##"{"motion": {
            "d": {"$type": "duration", "slow": {"$value": {"value": 0.25, "unit": "s"}}},
            "e": {"$type": "cubicBezier", "std": {"$value": [0.2, 0, 0, 1]}}},
          "color": {"$type": "color",
            "half": {"$value": {"colorSpace": "srgb", "components": [0, 0, 0], "alpha": 0.5}},
            "same": {"$value": "{color.half}", "$description": "It's a reference."}}}"##,
    )
    .unwrap();
    let files = oito2_ui_gen::dart::generate(&set).unwrap();
    let library = &files[0].1;
    assert!(library.contains("static const Duration dSlow = Duration(milliseconds: 250);"));
    assert!(
        library
            .contains("static const Oito2CubicBezier eStd = Oito2CubicBezier(0.2, 0.0, 0.0, 1.0);")
    );
    assert!(library.contains("static const int half = 0x80000000;"));
    assert!(library.contains("static const int same = half;"));
    assert!(library.contains("/// It's a reference. Same as `color.half`"));
    let manifest = &files[1].1;
    assert!(manifest.contains("'color.same': Oito2ColorTokens.same,"));
}

#[test]
fn dart_literals_are_escaped_and_typed() {
    assert_eq!(oito2_ui_gen::dart::double(16.0), "16.0");
    assert_eq!(oito2_ui_gen::dart::double(-0.25), "-0.25");
    assert_eq!(
        oito2_ui_gen::dart::double(22.0 / 15.0),
        "1.4666666666666666"
    );
    assert_eq!(oito2_ui_gen::dart::string("it's $x"), r"'it\'s \$x'");
    assert_eq!(
        oito2_ui_gen::dart::string("a\nb\tc\u{1}"),
        r"'a\nb\tc\u{1}'"
    );
}

#[test]
fn names_that_are_not_dart_identifiers_are_rejected() {
    let set = parse(r#"{"a": {"$type": "number", "2x": {"$value": 1}}}"#).unwrap();
    let error = oito2_ui_gen::dart::generate(&set).unwrap_err();
    assert!(error.message.contains("Dart identifier"));
}

#[test]
fn token_group_names_are_checked() {
    use oito2_ui_gen::model::Group;
    let group = |name: &str| Group {
        name: name.to_string(),
        doc: String::new(),
        items: Vec::new(),
    };
    assert!(oito2_ui_gen::names::check_groups(&[group("color"), group("layout")]).is_ok());
    for (name, expected) in [
        ("static", "reserved word in Rust and JavaScript"),
        ("match", "reserved word in Rust"),
        ("forLocale", "export of the JavaScript modules"),
        ("Color", "lowerCamelCase identifier"),
        ("line-height", "lowerCamelCase identifier"),
    ] {
        let error = oito2_ui_gen::names::check_groups(&[group(name)]).unwrap_err();
        assert!(error.contains(expected), "{name}: {error}");
    }
}

#[test]
fn deprecated_tokens_are_marked_in_every_output() {
    let set = parse(
        r#"{"size": {"$type": "number",
            "old": {"$value": 1, "$deprecated": "Use size.current."},
            "current": {"$value": 2},
            "legacy": {"$deprecated": true,
                "a": {"$value": 3},
                "b": {"$value": 4, "$deprecated": false}}}}"#,
    )
    .unwrap();
    let groups = oito2_ui_gen::model::groups(&set).unwrap();
    let deprecated: Vec<_> = groups[0]
        .items
        .iter()
        .map(|i| (i.path.as_str(), i.deprecated.as_deref()))
        .collect();
    assert_eq!(
        deprecated,
        [
            ("size.old", Some("Use size.current.")),
            ("size.current", None),
            ("size.legacy.a", Some("")),
            ("size.legacy.b", None),
        ]
    );
    let dart = &oito2_ui_gen::dart::generate(&set).unwrap()[0].1;
    assert!(dart.contains("  @Deprecated('Use size.current.')\n  static const double old = 1.0;"));
    assert!(dart.contains("  @Deprecated('Deprecated.')\n  static const double legacyA = 3.0;"));
    let catalog = oito2_ui_gen::arb::Catalog::parse(&[(
        "en.arb".to_string(),
        r#"{"@@locale": "en", "hi": "Hi", "@hi": {"description": "A greeting."}}"#.to_string(),
    )])
    .unwrap();
    let words = oito2_ui_gen::words::WordLists::parse("a\n", "abcd\n").unwrap();
    let rust = oito2_ui_gen::rust::generate(&groups, &catalog, &words).unwrap();
    let tokens = &rust.iter().find(|(p, _)| p == "src/tokens.rs").unwrap().1;
    assert!(tokens.contains("#[allow(deprecated)]\npub mod size {"));
    assert!(tokens.contains("    #[deprecated(note = \"Use size.current.\")]\n    pub const OLD"));
    assert!(tokens.contains("    #[deprecated]\n    pub const LEGACY_A"));
    let npm = oito2_ui_gen::npm::generate(&groups, &catalog, &words).unwrap();
    let dts = &npm.iter().find(|(p, _)| p == "tokens.d.ts").unwrap().1;
    assert!(dts.contains("   * @deprecated Use size.current.\n   */\n  readonly old: number;"));
    let docs = &oito2_ui_gen::docs::generate(&groups)[0].1;
    assert!(docs.contains("**Deprecated:** Use size.current."));
}

#[test]
fn negative_durations_are_rejected() {
    let error = parse(
        r#"{"motion": {"$type": "duration", "back": {"$value": {"value": -1, "unit": "ms"}}}}"#,
    )
    .unwrap_err();
    assert!(error.to_string().contains("cannot be negative"), "{error}");
}
