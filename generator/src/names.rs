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

//! The names the generated Dart, Rust and JavaScript code cannot give to a
//! message, a placeholder, an enum, an enum value or a token group: the
//! reserved words of the three languages and the names the generator
//! already uses. Every source name is checked here before any output is
//! written.

use crate::arb::Catalog;
use crate::model::{Group, lower_camel, words};

/// Words that cannot name a Dart member, parameter or type.
pub const DART: &[&str] = &[
    "assert", "break", "case", "catch", "class", "const", "continue", "default", "do", "else",
    "enum", "extends", "false", "final", "finally", "for", "if", "in", "is", "new", "null",
    "rethrow", "return", "super", "switch", "this", "throw", "true", "try", "var", "void", "while",
    "with",
];

/// Words that cannot name a Rust item or variable.
pub const RUST: &[&str] = &[
    "abstract", "as", "async", "await", "become", "box", "break", "const", "continue", "crate",
    "do", "dyn", "else", "enum", "extern", "false", "final", "fn", "for", "gen", "if", "impl",
    "in", "let", "loop", "macro", "match", "mod", "move", "mut", "override", "priv", "pub", "ref",
    "return", "self", "static", "struct", "super", "trait", "true", "try", "type", "typeof",
    "unsafe", "unsized", "use", "virtual", "where", "while", "yield",
];

/// Words that cannot name a JavaScript binding or parameter.
pub const JS: &[&str] = &[
    "await",
    "break",
    "case",
    "catch",
    "class",
    "const",
    "continue",
    "debugger",
    "default",
    "delete",
    "do",
    "else",
    "enum",
    "export",
    "extends",
    "false",
    "finally",
    "for",
    "function",
    "if",
    "implements",
    "import",
    "in",
    "instanceof",
    "interface",
    "let",
    "new",
    "null",
    "package",
    "private",
    "protected",
    "public",
    "return",
    "static",
    "super",
    "switch",
    "this",
    "throw",
    "true",
    "try",
    "typeof",
    "var",
    "void",
    "while",
    "with",
    "yield",
];

/// Members every Dart catalog class has, which a message cannot name;
/// `strings` is the getter of the forwarder mixin.
pub const DART_CATALOG_MEMBERS: &[&str] = &[
    "localeName",
    "forLocale",
    "supportedLocales",
    "hashCode",
    "runtimeType",
    "toString",
    "noSuchMethod",
    "strings",
];

/// Methods of the Rust `Strings` type, which a message cannot name once
/// converted to snake case.
pub const RUST_CATALOG_METHODS: &[&str] = &["new", "locale", "for_locale"];

/// Members of every Dart enum, which an enum value cannot name.
pub const DART_ENUM_MEMBERS: &[&str] = &[
    "values",
    "index",
    "name",
    "hashCode",
    "runtimeType",
    "toString",
    "noSuchMethod",
];

/// Types the Rust crate and the TypeScript declarations define, which a
/// catalog enum cannot name once its `Oito2` prefix is dropped.
pub const GENERATED_TYPES: &[&str] = &["Locale", "Strings", "Color", "CubicBezier", "TextStyle"];

/// Exports of the JavaScript modules, which a token group cannot name.
pub const JS_EXPORTS: &[&str] = &[
    "forLocale",
    "supportedLocales",
    "commonPasswords",
    "commonWords",
    "tokens",
    "l10n",
];

/// Returns the languages in which `name` is a reserved word, joined with
/// " and ", or `None` when it is reserved in none.
pub fn reserved(name: &str) -> Option<String> {
    let langs: Vec<&str> = [("Dart", DART), ("Rust", RUST), ("JavaScript", JS)]
        .into_iter()
        .filter(|(_, words)| words.contains(&name))
        .map(|(lang, _)| lang)
        .collect();
    (!langs.is_empty()).then(|| langs.join(" and "))
}

/// Returns `name` in snake case, as the Rust output writes it.
pub fn snake(name: &str) -> String {
    words(name).join("_")
}

/// Checks every message, placeholder, enum and enum value of `catalog`.
pub fn check_catalog(catalog: &Catalog) -> Result<(), String> {
    for e in &catalog.enums {
        let short = e.name.strip_prefix("Oito2").unwrap_or(&e.name);
        if GENERATED_TYPES.contains(&short)
            || e.name.starts_with("Oito2Strings")
            || e.name == "Oito2PasswordLists"
            || e.name.ends_with("Tokens")
            || ["Oito2CubicBezier", "Oito2TextStyleToken"].contains(&e.name.as_str())
        {
            return Err(format!(
                "l10n: enum {:?} names a type the generator already writes",
                e.name
            ));
        }
        for (value, _) in &e.values {
            if let Some(langs) = reserved(value) {
                return Err(format!(
                    "l10n: value {value:?} of {:?} is a reserved word in {langs}",
                    e.name
                ));
            }
            if DART_ENUM_MEMBERS.contains(&value.as_str()) {
                return Err(format!(
                    "l10n: value {value:?} of {:?} is a member of every Dart enum",
                    e.name
                ));
            }
        }
    }
    for m in &catalog.messages {
        if let Some(langs) = reserved(&m.name).or_else(|| reserved(&snake(&m.name))) {
            return Err(format!(
                "l10n: message name {:?} is a reserved word in {langs}",
                m.name
            ));
        }
        if DART_CATALOG_MEMBERS.contains(&m.name.as_str())
            || RUST_CATALOG_METHODS.contains(&snake(&m.name).as_str())
        {
            return Err(format!(
                "l10n: message name {:?} is reserved by the generated catalog",
                m.name
            ));
        }
        for p in &m.placeholders {
            if let Some(langs) = reserved(&p.name) {
                return Err(format!(
                    "l10n: placeholder {:?} of {:?} is a reserved word in {langs}",
                    p.name, m.name
                ));
            }
            if p.name == "strings" {
                return Err(format!(
                    "l10n: placeholder {:?} of {:?} is reserved by the generated catalog",
                    p.name, m.name
                ));
            }
        }
    }
    Ok(())
}

/// Checks the name of every token group: a lowerCamelCase identifier that
/// is no reserved word and no export of the JavaScript modules.
pub fn check_groups(groups: &[Group]) -> Result<(), String> {
    for g in groups {
        let mut chars = g.name.chars();
        let valid = chars.next().is_some_and(|c| c.is_ascii_lowercase())
            && chars.all(|c| c.is_ascii_alphanumeric());
        if !valid {
            return Err(format!(
                "tokens: group {:?} must be a lowerCamelCase identifier",
                g.name
            ));
        }
        let js = lower_camel(&words(&g.name));
        if let Some(langs) = reserved(&g.name)
            .or_else(|| reserved(&snake(&g.name)))
            .or_else(|| reserved(&js))
        {
            return Err(format!(
                "tokens: group {:?} is a reserved word in {langs}",
                g.name
            ));
        }
        if JS_EXPORTS.contains(&js.as_str()) {
            return Err(format!(
                "tokens: group {:?} names an export of the JavaScript modules",
                g.name
            ));
        }
    }
    Ok(())
}
