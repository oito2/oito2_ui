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

//! Tests of the text catalog reader, the word lists and their Dart output.

use std::fs;
use std::path::Path;

use oito2_ui_gen::arb::{Catalog, Node, parse_message, render};
use oito2_ui_gen::words::{WordLists, read_list};
use serde_json::Value;

fn root() -> &'static Path {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap()
}

fn suite(name: &str) -> Vec<Value> {
    let text = fs::read_to_string(root().join(format!("conformance/{name}.json"))).unwrap();
    let value: Value = serde_json::from_str(&text).unwrap();
    value["cases"].as_array().unwrap().clone()
}

#[test]
fn catalog_renders_every_message_vector() {
    let catalog = oito2_ui_gen::load_catalog(root()).unwrap();
    let cases = suite("l10n/messages");
    for case in &cases {
        let input = &case["input"];
        let locale = input["locale"].as_str().unwrap();
        let index = catalog.locales.iter().position(|l| l == locale).unwrap();
        let message = catalog.message(input["message"].as_str().unwrap()).unwrap();
        let separator = |name: &str| {
            let sep = catalog.message(name).unwrap();
            render(sep, &sep.texts[index], &Default::default(), &|_| {
                String::new()
            })
            .unwrap()
        };
        let text = render(
            message,
            &message.texts[index],
            input["args"].as_object().unwrap(),
            &separator,
        )
        .unwrap();
        assert_eq!(text, case["expected"].as_str().unwrap(), "{input}");
    }
    for message in &catalog.messages {
        for locale in &catalog.locales {
            assert!(
                cases
                    .iter()
                    .any(|c| c["input"]["message"] == message.name.as_str()
                        && c["input"]["locale"] == locale.as_str()),
                "no vector for {} in {locale}",
                message.name
            );
        }
    }
}

#[test]
fn locale_fallback_follows_the_vectors() {
    let catalog = oito2_ui_gen::load_catalog(root()).unwrap();
    for case in suite("l10n/locale-fallback") {
        let tag = case["input"]["locale"].as_str().unwrap();
        assert_eq!(
            catalog.resolve_locale(tag),
            case["expected"].as_str().unwrap(),
            "{tag}"
        );
    }
}

#[test]
fn messages_parse_into_nodes() {
    assert_eq!(
        parse_message("Couldn't copy '{x}' it''s").unwrap(),
        vec![Node::Text("Couldn't copy {x} it's".into())]
    );
    assert_eq!(
        parse_message("{n, plural, =1 {one #} other {'#' {n}}}").unwrap(),
        vec![Node::Plural {
            arg: "n".into(),
            exact: vec![(1, vec![Node::Text("one ".into()), Node::Pound])],
            other: vec![Node::Text("# ".into()), Node::Arg("n".into())],
        }]
    );
    assert_eq!(parse_message("#").unwrap(), vec![Node::Text("#".into())]);
    for (text, error) in [
        ("{n, plural, =1 {a}}", "no other arm"),
        ("{n, plural, one {a} other {b}}", "unsupported arm"),
        ("{n, number}", "expected ','"),
        ("{n, date, short}", "unsupported argument type"),
        ("a } b", "unexpected '}'"),
        ("{Bad}", "invalid placeholder name"),
        ("'{ never closed", "unterminated quote"),
        ("{n, select, a {x} a {y}}", "repeats a"),
    ] {
        let got = parse_message(text).expect_err(text);
        assert!(got.contains(error), "{text}: got {got:?}");
    }
}

const TEMPLATE: &str = r#"{
  "@@locale": "en",
  "@@x-enums": {"Unit": {"description": "Units.", "values": {"day": "Days.", "week": "Weeks."}}},
  "hello": "Hello",
  "@hello": {"description": "A greeting."},
  "ago": "{count, plural, =1 {1 {unit, select, day {day} week {week}}} other {# {unit, select, day {days} week {weeks}}}} ago",
  "@ago": {"description": "A past time.", "placeholders": {"count": {"type": "int"}, "unit": {"type": "Unit"}}},
  "keys": "{keys, plural, =1 {key {keys}} other {keys {keys}}}",
  "@keys": {"description": "Keys.", "placeholders": {"keys": {"type": "List<String>", "x-separator": "or"}}},
  "or": " or ",
  "@or": {"description": "Between keys."}
}"#;

const PT: &str = r#"{"@@locale": "pt-BR", "hello": "Olá", "ago": "há {count, plural, =1 {1 {unit, select, day {dia} week {semana}}} other {# {unit, select, day {dias} week {semanas}}}}", "keys": "{keys, plural, =1 {tecla {keys}} other {teclas {keys}}}", "or": " ou "}"#;

fn files(template: &str, pt: &str) -> Vec<(String, String)> {
    vec![
        ("en.arb".to_string(), template.to_string()),
        ("pt-BR.arb".to_string(), pt.to_string()),
    ]
}

#[test]
fn a_small_catalog_generates_dart() {
    let catalog = Catalog::parse(&files(TEMPLATE, PT)).unwrap();
    assert_eq!(catalog.locales, ["en", "pt-BR"]);
    assert_eq!(catalog.resolve_locale("pt_pt"), "pt-BR");
    let words = WordLists::parse("123456\nabc\n", "casa\nhouse\n").unwrap();
    let out = oito2_ui_gen::dart_l10n::generate(&catalog, &words).unwrap();
    let library = &out
        .iter()
        .find(|(p, _)| p == "lib/src/l10n.g.dart")
        .unwrap()
        .1;
    for expected in [
        "enum Unit {",
        "  String ago(int count, Unit unit);",
        "  String ago(int count, Unit unit) => switch ((count, unit)) {",
        "    (1, Unit.day) => '1 day ago',",
        "    (_, Unit.week) => '$count weeks ago',",
        "    (_, Unit.week) => 'há $count semanas',",
        "  String keys(List<String> keys) => switch (keys.length) {",
        "    _ => 'teclas ${keys.join(or)}',",
        "      _ when language == 'pt' => const Oito2StringsPtBr(),",
        "final class Oito2StringsPtBr extends Oito2Strings {",
        "abstract mixin class Oito2StringsForwarder implements Oito2Strings {",
        "  String get localeName => strings.localeName;",
        "  String ago(int count, Unit unit) => strings.ago(count, unit);",
        "  String get hello => strings.hello;",
    ] {
        assert!(library.contains(expected), "missing {expected:?}");
    }
    let lists = &out
        .iter()
        .find(|(p, _)| p == "lib/src/password_lists.g.dart")
        .unwrap()
        .1;
    assert!(lists.contains("    '123456',\n    'abc',\n"));
    let manifest = &out
        .iter()
        .find(|(p, _)| p == "test/src/l10n_manifest.g.dart")
        .unwrap()
        .1;
    assert!(manifest.contains("  'ago': (s, a) =>"));
}

#[test]
fn reserved_names_are_rejected() {
    let cases = [
        (
            TEMPLATE
                .replace("\"hello\"", "\"strings\"")
                .replace("@hello", "@strings"),
            PT.replace("\"hello\"", "\"strings\""),
            "message name \"strings\" is reserved",
        ),
        (
            TEMPLATE
                .replace("{keys", "{strings")
                .replace("\"keys\": {\"type\"", "\"strings\": {\"type\""),
            PT.replace("{keys", "{strings"),
            "placeholder \"strings\" of \"keys\" is reserved",
        ),
        (
            TEMPLATE
                .replace("{count", "{default")
                .replace("\"count\": {\"type\"", "\"default\": {\"type\""),
            PT.replace("{count", "{default"),
            "placeholder \"default\" of \"ago\" is a reserved word in Dart and JavaScript",
        ),
        (
            TEMPLATE
                .replace("\"hello\"", "\"match\"")
                .replace("@hello", "@match"),
            PT.replace("\"hello\"", "\"match\""),
            "message name \"match\" is a reserved word in Rust",
        ),
        (
            TEMPLATE
                .replace("\"hello\"", "\"locale\"")
                .replace("@hello", "@locale"),
            PT.replace("\"hello\"", "\"locale\""),
            "message name \"locale\" is reserved by the generated catalog",
        ),
        (
            TEMPLATE
                .replace("\"week\": \"Weeks.\"", "\"values\": \"Weeks.\"")
                .replace("week {week}", "values {week}")
                .replace("week {weeks}", "values {weeks}"),
            PT.replace("week {semana}", "values {semana}")
                .replace("week {semanas}", "values {semanas}"),
            "value \"values\" of \"Unit\" is a member of every Dart enum",
        ),
        (
            TEMPLATE.replace("\"Unit\"", "\"Oito2Locale\""),
            PT.to_string(),
            "enum \"Oito2Locale\" names a type the generator already writes",
        ),
    ];
    for (i, (template, pt, expected)) in cases.iter().enumerate() {
        let catalog = Catalog::parse(&files(template, pt)).unwrap();
        let error = oito2_ui_gen::names::check_catalog(&catalog)
            .expect_err(&format!("case {i} should fail with {expected:?}"));
        assert!(
            error.contains(expected),
            "case {i}: got {error:?}, expected {expected:?}"
        );
    }
}

#[test]
fn invalid_catalogs_are_rejected() {
    let cases = [
        (
            TEMPLATE.replace("\"@hello\": {\"description\": \"A greeting.\"},", ""),
            PT.to_string(),
            "\"@hello\" with a description is missing",
        ),
        (
            TEMPLATE.to_string(),
            PT.replace("\"hello\": \"Olá\", ", ""),
            "missing translation",
        ),
        (
            TEMPLATE.to_string(),
            PT.replace("\"hello\": \"Olá\"", "\"hello\": \"Olá\", \"extra\": \"x\""),
            "not a message of en.arb",
        ),
        (
            TEMPLATE.to_string(),
            PT.replace("\"hello\": \"Olá\"", "\"hello\": \"Olá\", \"@hello\": {}"),
            "metadata belongs in en.arb",
        ),
        (
            TEMPLATE.to_string(),
            PT.replace("pt-BR", "pt-PT"),
            "must be named pt-PT.arb",
        ),
        (
            TEMPLATE.replace("\"Hello\"", "\"Hello {name}\""),
            PT.to_string(),
            "unknown placeholder {name}",
        ),
        (
            TEMPLATE.to_string(),
            PT.replace("{unit, select, day {dia} week {semana}}", "dia")
                .replace("{unit, select, day {dias} week {semanas}}", "dias"),
            "placeholder unit is not used",
        ),
        (
            TEMPLATE.replace("day {day} week {week}", "day {day}"),
            PT.to_string(),
            "one arm for each Unit value",
        ),
        (
            TEMPLATE.replace("\"type\": \"Unit\"", "\"type\": \"double\""),
            PT.to_string(),
            "unsupported type",
        ),
        (
            TEMPLATE.replace("\"x-separator\": \"or\"", "\"x-separator\": \"hello2\""),
            PT.to_string(),
            "must name a message without placeholders",
        ),
        (
            TEMPLATE.replace("\"Hello\"", "\"{count, plural, other {x}}\""),
            PT.to_string(),
            "unknown placeholder {count}",
        ),
        (
            TEMPLATE
                .replace("\"Hello\"", "\"# Hello\"")
                .replace("\"Hello\"", "\"x\""),
            PT.replace("\"Olá\"", "\"{hello}\""),
            "unknown placeholder {hello}",
        ),
        (
            TEMPLATE.replace(
                "{keys, plural, =1 {key {keys}}",
                "{keys, plural, =-1 {none} =1 {key {keys}}",
            ),
            PT.to_string(),
            "a list has no negative length",
        ),
    ];
    for (i, (template, pt, expected)) in cases.iter().enumerate() {
        let error = Catalog::parse(&files(template, pt))
            .expect_err(&format!("case {i} should fail with {expected:?}"));
        assert!(
            error.contains(expected),
            "case {i}: got {error:?}, expected {expected:?}"
        );
    }
}

#[test]
fn word_lists_are_checked() {
    assert_eq!(
        read_list("f", "abcd\nefgh\n", true).unwrap(),
        ["abcd", "efgh"]
    );
    for (text, words, expected) in [
        ("abcd\nabcd\n", true, "repeated or out of order"),
        ("efgh\nabcd\n", true, "repeated or out of order"),
        ("abc\n", true, "four or more letters"),
        ("casá\n", true, "four or more letters"),
        ("Abc1\n", false, "lowercase ASCII without spaces"),
        ("a b\n", false, "lowercase ASCII without spaces"),
        ("abcd", true, "must end with a newline"),
        ("\n", false, "lowercase ASCII without spaces"),
    ] {
        let error = read_list("f", text, words).expect_err(text);
        assert!(error.contains(expected), "{text:?}: got {error:?}");
    }
}

#[test]
fn icu_messages_flatten_into_every_combination() {
    use oito2_ui_gen::icu::{Choice, Part, choices, combinations, flatten, selectors};
    let catalog = Catalog::parse(&files(TEMPLATE, PT)).unwrap();
    let message = catalog.message("ago").unwrap();
    let nodes = &message.texts[0];
    let mut args = Vec::new();
    selectors(nodes, &mut args);
    assert_eq!(args, ["count", "unit"]);
    let all: Vec<Vec<Choice>> = args
        .iter()
        .map(|a| {
            choices(
                &catalog,
                message,
                a,
                message.texts.iter().map(Vec::as_slice),
            )
        })
        .collect();
    assert_eq!(all[0], [Choice::Exact(1), Choice::Other]);
    let combos = combinations(&all);
    assert_eq!(combos.len(), 4);
    assert_eq!(combos[1], [Choice::Exact(1), Choice::Value("week".into())]);
    let text = |parts: Vec<Part>| -> String {
        parts
            .iter()
            .map(|p| match p {
                Part::Text(t) => t.clone(),
                Part::Arg(a) => format!("<{a}>"),
                Part::Count(a) => format!("#{a}"),
            })
            .collect()
    };
    assert_eq!(text(flatten(nodes, &args, &combos[1])), "1 week ago");
    assert_eq!(text(flatten(nodes, &args, &combos[2])), "#count days ago");
    assert_eq!(
        text(flatten(&message.texts[1], &args, &combos[3])),
        "há #count semanas"
    );
}
