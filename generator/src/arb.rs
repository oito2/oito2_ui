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

//! Reads the text catalog under `l10n/`: one ARB file per locale, with
//! messages in a subset of ICU MessageFormat.
//!
//! `en.arb` is the template: it holds every message with its metadata
//! (`@name` with a `description` and the `placeholders`) and the enums the
//! messages select on (`@@x-enums`). The other files hold only `@@locale`
//! and the same messages, translated.
//!
//! The message syntax: literal text, `{name}` for a placeholder,
//! `{name, plural, =1 {...} other {...}}` with exact values and a required
//! `other` arm, where `#` stands for the number, and
//! `{name, select, a {...} b {...}}` with one arm per value of the
//! placeholder's enum. An apostrophe quotes `{`, `}`, `#` (inside a plural
//! arm) or another apostrophe that follows it: `'{'` is a literal brace and
//! `''` a literal apostrophe; any other apostrophe is literal.

use std::collections::BTreeSet;

use serde_json::{Map, Value};

/// File name of the template locale.
pub const TEMPLATE: &str = "en.arb";

/// A part of a message.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Node {
    /// Literal text.
    Text(String),
    /// The value of a placeholder.
    Arg(String),
    /// The number of the innermost plural (`#`).
    Pound,
    /// A choice on a number (or the length of a list).
    Plural {
        /// The placeholder the choice reads.
        arg: String,
        /// Arms for exact values, in source order.
        exact: Vec<(i64, Vec<Node>)>,
        /// The `other` arm.
        other: Vec<Node>,
    },
    /// A choice on an enum value.
    Select {
        /// The placeholder the choice reads.
        arg: String,
        /// One arm per enum value, in source order.
        arms: Vec<(String, Vec<Node>)>,
    },
}

/// The type of a placeholder.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ArgType {
    /// An integer, written as decimal digits without grouping.
    Int,
    /// A string, written as is.
    String,
    /// A list of strings, written joined by the message `separator`; a
    /// plural on it counts its items.
    List {
        /// Name of the message that separates the items.
        separator: String,
    },
    /// A value of the named enum of `@@x-enums`; usable only in a select.
    Enum(String),
}

/// A placeholder of a message.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Placeholder {
    /// Name, as written in the message.
    pub name: String,
    /// Type.
    pub ty: ArgType,
}

/// An enum declared in `@@x-enums`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Enum {
    /// Name of the enum type.
    pub name: String,
    /// What the enum stands for.
    pub description: String,
    /// The values, each with its description, in source order.
    pub values: Vec<(String, String)>,
}

/// A message of the template, with its translations.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Message {
    /// Name, a lowerCamelCase identifier.
    pub name: String,
    /// What the message is for.
    pub description: String,
    /// Placeholders, in declaration order (the order of the arguments).
    pub placeholders: Vec<Placeholder>,
    /// The parsed text per locale, in the order of [`Catalog::locales`].
    pub texts: Vec<Vec<Node>>,
}

/// The checked text catalog.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Catalog {
    /// The locales: the template's first, then the others in file order.
    pub locales: Vec<String>,
    /// The enums.
    pub enums: Vec<Enum>,
    /// The messages, in template order.
    pub messages: Vec<Message>,
}

impl Catalog {
    /// Returns the placeholder named `name` of `message`.
    pub fn placeholder<'a>(message: &'a Message, name: &str) -> Option<&'a Placeholder> {
        message.placeholders.iter().find(|p| p.name == name)
    }

    /// Returns the message named `name`.
    pub fn message(&self, name: &str) -> Option<&Message> {
        self.messages.iter().find(|m| m.name == name)
    }

    /// Returns the catalog locale used for a requested BCP 47 tag: the tag
    /// itself (compared in lower case, `_` read as `-`), otherwise the first
    /// locale with the same language, otherwise the template.
    pub fn resolve_locale(&self, tag: &str) -> &str {
        let tag = tag.replace('_', "-").to_lowercase();
        let language = tag.split('-').next().unwrap_or_default();
        let language_of = |l: &str| l.split('-').next().unwrap_or_default().to_lowercase();
        self.locales
            .iter()
            .find(|l| l.to_lowercase() == tag)
            .or_else(|| self.locales.iter().find(|l| language_of(l) == language))
            .unwrap_or(&self.locales[0])
    }

    /// Reads the catalog from `(file name, text)` pairs, one per locale.
    /// The template (`en.arb`) must be among them.
    pub fn parse(files: &[(String, String)]) -> Result<Catalog, String> {
        let mut template = None;
        let mut others = Vec::new();
        for (name, text) in files {
            let value: Value =
                serde_json::from_str(text).map_err(|e| format!("{name}: invalid JSON: {e}"))?;
            let Value::Object(map) = value else {
                return Err(format!("{name}: must hold a JSON object"));
            };
            if name == TEMPLATE {
                template = Some((name.clone(), map));
            } else {
                others.push((name.clone(), map));
            }
        }
        let (template_name, template) = template.ok_or_else(|| format!("{TEMPLATE} is missing"))?;
        let mut catalog = read_template(&template_name, &template)?;
        for (name, map) in &others {
            read_translation(&mut catalog, name, map)?;
        }
        Ok(catalog)
    }
}

fn locale_of(file: &str, map: &Map<String, Value>) -> Result<String, String> {
    let locale = match map.get("@@locale") {
        Some(Value::String(s)) => s.clone(),
        _ => return Err(format!("{file}: \"@@locale\" must be a string")),
    };
    let valid = locale.split('-').enumerate().all(|(i, part)| match i {
        0 => (2..=3).contains(&part.len()) && part.chars().all(|c| c.is_ascii_lowercase()),
        _ => (2..=8).contains(&part.len()) && part.chars().all(|c| c.is_ascii_alphanumeric()),
    });
    if !valid {
        return Err(format!(
            "{file}: \"@@locale\" {locale:?} is not a BCP 47 tag such as pt-BR"
        ));
    }
    if file != format!("{locale}.arb") {
        return Err(format!("{file}: must be named {locale}.arb"));
    }
    Ok(locale)
}

/// Returns true when `name` is a lowerCamelCase identifier.
fn is_identifier(name: &str) -> bool {
    let mut chars = name.chars();
    chars.next().is_some_and(|c| c.is_ascii_lowercase()) && chars.all(|c| c.is_ascii_alphanumeric())
}

fn is_type_name(name: &str) -> bool {
    let mut chars = name.chars();
    chars.next().is_some_and(|c| c.is_ascii_uppercase()) && chars.all(|c| c.is_ascii_alphanumeric())
}

fn description(value: Option<&Value>, here: &str) -> Result<String, String> {
    match value {
        Some(Value::String(s)) if !s.trim().is_empty() => {
            Ok(s.split_whitespace().collect::<Vec<_>>().join(" "))
        }
        _ => Err(format!(
            "{here}: \"description\" must be a non-empty string"
        )),
    }
}

fn read_enums(file: &str, value: Option<&Value>) -> Result<Vec<Enum>, String> {
    let Some(value) = value else {
        return Ok(Vec::new());
    };
    let Value::Object(map) = value else {
        return Err(format!("{file}: \"@@x-enums\" must be an object"));
    };
    let mut enums = Vec::new();
    for (name, body) in map {
        let here = format!("{file}: enum {name}");
        if !is_type_name(name) {
            return Err(format!("{here}: the name must be UpperCamelCase"));
        }
        let Value::Object(body) = body else {
            return Err(format!("{here}: must be an object"));
        };
        for key in body.keys() {
            if !matches!(key.as_str(), "description" | "values") {
                return Err(format!("{here}: unexpected member {key:?}"));
            }
        }
        let description = description(body.get("description"), &here)?;
        let Some(Value::Object(values)) = body.get("values") else {
            return Err(format!(
                "{here}: \"values\" must be an object of value: description"
            ));
        };
        if values.is_empty() {
            return Err(format!("{here}: \"values\" is empty"));
        }
        let mut out = Vec::new();
        for (value, doc) in values {
            if !is_identifier(value) {
                return Err(format!("{here}: value {value:?} must be lowerCamelCase"));
            }
            out.push((
                value.clone(),
                self::description(Some(doc), &format!("{here}.{value}"))?,
            ));
        }
        enums.push(Enum {
            name: name.clone(),
            description,
            values: out,
        });
    }
    Ok(enums)
}

fn read_placeholders(
    here: &str,
    value: Option<&Value>,
    enums: &[Enum],
) -> Result<Vec<Placeholder>, String> {
    let Some(value) = value else {
        return Ok(Vec::new());
    };
    let Value::Object(map) = value else {
        return Err(format!("{here}: \"placeholders\" must be an object"));
    };
    let mut out = Vec::new();
    for (name, body) in map {
        let here = format!("{here}: placeholder {name}");
        if !is_identifier(name) {
            return Err(format!("{here}: the name must be lowerCamelCase"));
        }
        let Value::Object(body) = body else {
            return Err(format!("{here}: must be an object"));
        };
        for key in body.keys() {
            if !matches!(
                key.as_str(),
                "type" | "description" | "example" | "x-separator"
            ) {
                return Err(format!("{here}: unexpected member {key:?}"));
            }
        }
        let ty = match body.get("type").and_then(Value::as_str) {
            Some("int") => ArgType::Int,
            Some("String") => ArgType::String,
            Some("List<String>") => match body.get("x-separator").and_then(Value::as_str) {
                Some(sep) => ArgType::List {
                    separator: sep.to_string(),
                },
                None => return Err(format!("{here}: a List<String> needs \"x-separator\"")),
            },
            Some(t) if enums.iter().any(|e| e.name == t) => ArgType::Enum(t.to_string()),
            Some(t) => {
                return Err(format!(
                    "{here}: unsupported type {t:?} (int, String, List<String> or an enum of @@x-enums)"
                ));
            }
            None => return Err(format!("{here}: \"type\" is missing")),
        };
        if body.contains_key("x-separator") && !matches!(ty, ArgType::List { .. }) {
            return Err(format!(
                "{here}: \"x-separator\" applies only to List<String>"
            ));
        }
        out.push(Placeholder {
            name: name.clone(),
            ty,
        });
    }
    Ok(out)
}

fn read_template(file: &str, map: &Map<String, Value>) -> Result<Catalog, String> {
    let locale = locale_of(file, map)?;
    let enums = read_enums(file, map.get("@@x-enums"))?;
    let mut messages: Vec<Message> = Vec::new();
    for (key, value) in map {
        if key.starts_with("@@") {
            if !matches!(key.as_str(), "@@locale" | "@@x-enums") {
                return Err(format!("{file}: unexpected member {key:?}"));
            }
            continue;
        }
        if let Some(name) = key.strip_prefix('@') {
            if !map.contains_key(name) {
                return Err(format!(
                    "{file}: {key} describes a message that does not exist"
                ));
            }
            continue;
        }
        let here = format!("{file}: {key}");
        if !is_identifier(key) {
            return Err(format!("{here}: the name must be lowerCamelCase"));
        }
        let Some(Value::Object(meta)) = map.get(&format!("@{key}")) else {
            return Err(format!("{here}: \"@{key}\" with a description is missing"));
        };
        for k in meta.keys() {
            if !matches!(k.as_str(), "description" | "placeholders") {
                return Err(format!("{here}: unexpected member {k:?} in @{key}"));
            }
        }
        let description = description(meta.get("description"), &here)?;
        let placeholders = read_placeholders(&here, meta.get("placeholders"), &enums)?;
        let Value::String(text) = value else {
            return Err(format!("{here}: must be a string"));
        };
        messages.push(Message {
            name: key.clone(),
            description,
            placeholders,
            texts: Vec::new(),
        });
        let index = messages.len() - 1;
        let nodes = parse_message(text).map_err(|e| format!("{here}: {e}"))?;
        messages[index].texts.push(nodes);
    }
    let catalog = Catalog {
        locales: vec![locale],
        enums,
        messages,
    };
    for message in &catalog.messages {
        check_message(&catalog, message, 0, file)?;
        for p in &message.placeholders {
            if let ArgType::List { separator } = &p.ty {
                match catalog.message(separator) {
                    Some(m) if m.placeholders.is_empty() => {}
                    _ => {
                        return Err(format!(
                            "{file}: {}: placeholder {}: \"x-separator\" {separator:?} must name a message without placeholders",
                            message.name, p.name
                        ));
                    }
                }
            }
        }
    }
    Ok(catalog)
}

fn read_translation(
    catalog: &mut Catalog,
    file: &str,
    map: &Map<String, Value>,
) -> Result<(), String> {
    let locale = locale_of(file, map)?;
    if catalog.locales.contains(&locale) {
        return Err(format!("{file}: locale {locale} is defined twice"));
    }
    for key in map.keys() {
        if key == "@@locale" {
            continue;
        }
        if key.starts_with('@') {
            return Err(format!(
                "{file}: {key}: metadata belongs in {TEMPLATE} only"
            ));
        }
        if catalog.message(key).is_none() {
            return Err(format!("{file}: {key}: not a message of {TEMPLATE}"));
        }
    }
    catalog.locales.push(locale);
    let index = catalog.locales.len() - 1;
    for i in 0..catalog.messages.len() {
        let name = catalog.messages[i].name.clone();
        let here = format!("{file}: {name}");
        let text = match map.get(&name) {
            Some(Value::String(s)) => s,
            Some(_) => return Err(format!("{here}: must be a string")),
            None => return Err(format!("{here}: missing translation")),
        };
        let nodes = parse_message(text).map_err(|e| format!("{here}: {e}"))?;
        catalog.messages[i].texts.push(nodes);
        let message = catalog.messages[i].clone();
        check_message(catalog, &message, index, file)?;
    }
    Ok(())
}

/// Checks the text of `message` for the locale at `index`: every
/// placeholder is known and used, plurals read numbers or lists, selects
/// read enums and cover each value once, `#` appears only in a plural.
fn check_message(
    catalog: &Catalog,
    message: &Message,
    index: usize,
    file: &str,
) -> Result<(), String> {
    let here = format!("{file}: {}", message.name);
    let mut used = BTreeSet::new();
    check_nodes(catalog, message, &message.texts[index], &mut used, &here)?;
    for p in &message.placeholders {
        if !used.contains(p.name.as_str()) {
            return Err(format!("{here}: placeholder {} is not used", p.name));
        }
    }
    Ok(())
}

fn check_nodes<'a>(
    catalog: &Catalog,
    message: &Message,
    nodes: &'a [Node],
    used: &mut BTreeSet<&'a str>,
    here: &str,
) -> Result<(), String> {
    for node in nodes {
        match node {
            Node::Text(_) | Node::Pound => {}
            Node::Arg(name) => {
                let p = Catalog::placeholder(message, name)
                    .ok_or_else(|| format!("{here}: unknown placeholder {{{name}}}"))?;
                if let ArgType::Enum(e) = &p.ty {
                    return Err(format!("{here}: {{{name}}} is a {e}; use it in a select"));
                }
                used.insert(name);
            }
            Node::Plural { arg, exact, other } => {
                let p = Catalog::placeholder(message, arg)
                    .ok_or_else(|| format!("{here}: unknown placeholder {{{arg}}}"))?;
                if !matches!(p.ty, ArgType::Int | ArgType::List { .. }) {
                    return Err(format!(
                        "{here}: plural on {arg}, which is not an int or a List<String>"
                    ));
                }
                used.insert(arg);
                let mut seen = BTreeSet::new();
                for (value, arm) in exact {
                    if !seen.insert(*value) {
                        return Err(format!("{here}: plural on {arg} repeats ={value}"));
                    }
                    if *value < 0 && matches!(p.ty, ArgType::List { .. }) {
                        return Err(format!(
                            "{here}: plural on {arg} has ={value}, but a list has no negative length"
                        ));
                    }
                    check_nodes(catalog, message, arm, used, here)?;
                }
                check_nodes(catalog, message, other, used, here)?;
            }
            Node::Select { arg, arms } => {
                let p = Catalog::placeholder(message, arg)
                    .ok_or_else(|| format!("{here}: unknown placeholder {{{arg}}}"))?;
                let ArgType::Enum(e) = &p.ty else {
                    return Err(format!("{here}: select on {arg}, which is not an enum"));
                };
                used.insert(arg);
                let values: Vec<&str> = catalog
                    .enums
                    .iter()
                    .find(|x| &x.name == e)
                    .map(|x| x.values.iter().map(|(v, _)| v.as_str()).collect())
                    .unwrap_or_default();
                let mut keys: Vec<&str> = arms.iter().map(|(k, _)| k.as_str()).collect();
                keys.sort_unstable();
                let mut expected = values.clone();
                expected.sort_unstable();
                if keys != expected {
                    return Err(format!(
                        "{here}: select on {arg} must have one arm for each {e} value: {}",
                        values.join(", ")
                    ));
                }
                for (_, arm) in arms {
                    check_nodes(catalog, message, arm, used, here)?;
                }
            }
        }
    }
    Ok(())
}

/// Parses an ICU message of the supported subset.
pub fn parse_message(text: &str) -> Result<Vec<Node>, String> {
    let chars: Vec<char> = text.chars().collect();
    let mut parser = Parser { chars, pos: 0 };
    let nodes = parser.nodes(false, false)?;
    if parser.pos < parser.chars.len() {
        return Err(format!("unexpected '}}' at character {}", parser.pos + 1));
    }
    Ok(nodes)
}

struct Parser {
    chars: Vec<char>,
    pos: usize,
}

impl Parser {
    fn peek(&self) -> Option<char> {
        self.chars.get(self.pos).copied()
    }

    /// Reads nodes up to an unmatched `}` (left unread) or the end.
    fn nodes(&mut self, in_plural: bool, nested: bool) -> Result<Vec<Node>, String> {
        let mut out = Vec::new();
        let mut text = String::new();
        while let Some(c) = self.peek() {
            match c {
                '\'' => {
                    let next = self.chars.get(self.pos + 1).copied();
                    if next == Some('\'') {
                        text.push('\'');
                        self.pos += 2;
                    } else if next.is_some_and(|n| n == '{' || n == '}' || (in_plural && n == '#'))
                    {
                        self.pos += 1;
                        loop {
                            match self.peek() {
                                None => return Err("unterminated quote".to_string()),
                                Some('\'') if self.chars.get(self.pos + 1) == Some(&'\'') => {
                                    text.push('\'');
                                    self.pos += 2;
                                }
                                Some('\'') => {
                                    self.pos += 1;
                                    break;
                                }
                                Some(q) => {
                                    text.push(q);
                                    self.pos += 1;
                                }
                            }
                        }
                    } else {
                        text.push('\'');
                        self.pos += 1;
                    }
                }
                '#' if in_plural => {
                    if !text.is_empty() {
                        out.push(Node::Text(std::mem::take(&mut text)));
                    }
                    out.push(Node::Pound);
                    self.pos += 1;
                }
                '{' => {
                    if !text.is_empty() {
                        out.push(Node::Text(std::mem::take(&mut text)));
                    }
                    self.pos += 1;
                    out.push(self.argument(in_plural)?);
                }
                '}' if nested => break,
                '}' => return Err(format!("unexpected '}}' at character {}", self.pos + 1)),
                _ => {
                    text.push(c);
                    self.pos += 1;
                }
            }
        }
        if !text.is_empty() {
            out.push(Node::Text(text));
        }
        Ok(out)
    }

    fn skip_spaces(&mut self) {
        while self.peek().is_some_and(char::is_whitespace) {
            self.pos += 1;
        }
    }

    fn word(&mut self) -> String {
        let mut s = String::new();
        while let Some(c) = self.peek() {
            if c.is_whitespace() || matches!(c, '{' | '}' | ',') {
                break;
            }
            s.push(c);
            self.pos += 1;
        }
        s
    }

    fn expect(&mut self, c: char) -> Result<(), String> {
        self.skip_spaces();
        if self.peek() == Some(c) {
            self.pos += 1;
            Ok(())
        } else {
            Err(format!("expected '{c}' at character {}", self.pos + 1))
        }
    }

    /// Reads an argument after its `{`, up to and including its `}`.
    fn argument(&mut self, in_plural: bool) -> Result<Node, String> {
        self.skip_spaces();
        let name = self.word();
        if !is_identifier(&name) {
            return Err(format!("invalid placeholder name {name:?}"));
        }
        self.skip_spaces();
        if self.peek() == Some('}') {
            self.pos += 1;
            return Ok(Node::Arg(name));
        }
        self.expect(',')?;
        self.skip_spaces();
        let kind = self.word();
        self.expect(',')?;
        match kind.as_str() {
            "plural" => {
                let mut exact = Vec::new();
                let mut other = None;
                loop {
                    self.skip_spaces();
                    if self.peek() == Some('}') {
                        self.pos += 1;
                        break;
                    }
                    let key = self.word();
                    self.expect('{')?;
                    let arm = self.nodes(true, true)?;
                    self.expect('}')?;
                    if key == "other" {
                        if other.is_some() {
                            return Err(format!("plural on {name} repeats other"));
                        }
                        other = Some(arm);
                    } else if let Some(n) =
                        key.strip_prefix('=').and_then(|n| n.parse::<i64>().ok())
                    {
                        exact.push((n, arm));
                    } else {
                        return Err(format!(
                            "plural on {name}: unsupported arm {key:?} (use =N or other)"
                        ));
                    }
                }
                let other = other.ok_or_else(|| format!("plural on {name} has no other arm"))?;
                Ok(Node::Plural {
                    arg: name,
                    exact,
                    other,
                })
            }
            "select" => {
                let mut arms: Vec<(String, Vec<Node>)> = Vec::new();
                loop {
                    self.skip_spaces();
                    if self.peek() == Some('}') {
                        self.pos += 1;
                        break;
                    }
                    let key = self.word();
                    if !is_identifier(&key) {
                        return Err(format!("select on {name}: invalid arm {key:?}"));
                    }
                    if arms.iter().any(|(k, _)| *k == key) {
                        return Err(format!("select on {name} repeats {key}"));
                    }
                    self.expect('{')?;
                    let arm = self.nodes(in_plural, true)?;
                    self.expect('}')?;
                    arms.push((key, arm));
                }
                if arms.is_empty() {
                    return Err(format!("select on {name} has no arms"));
                }
                Ok(Node::Select { arg: name, arms })
            }
            _ => Err(format!(
                "unsupported argument type {kind:?} (use plural or select)"
            )),
        }
    }
}

/// Returns the text of `nodes` for the given placeholder values.
///
/// `values` gives each placeholder as JSON: a number, a string, an array of
/// strings or an enum value name. `separator` returns the text of a list's
/// separator message.
pub fn render(
    message: &Message,
    nodes: &[Node],
    values: &Map<String, Value>,
    separator: &dyn Fn(&str) -> String,
) -> Result<String, String> {
    let mut out = String::new();
    render_into(message, nodes, values, separator, None, &mut out)?;
    Ok(out)
}

fn number_of(value: &Value) -> Option<i64> {
    match value {
        Value::Number(n) => n.as_i64(),
        Value::Array(a) => i64::try_from(a.len()).ok(),
        _ => None,
    }
}

fn render_into(
    message: &Message,
    nodes: &[Node],
    values: &Map<String, Value>,
    separator: &dyn Fn(&str) -> String,
    pound: Option<i64>,
    out: &mut String,
) -> Result<(), String> {
    let get = |name: &str| {
        values
            .get(name)
            .ok_or_else(|| format!("{}: no value for {name}", message.name))
    };
    for node in nodes {
        match node {
            Node::Text(t) => out.push_str(t),
            Node::Pound => out.push_str(&pound.unwrap_or_default().to_string()),
            Node::Arg(name) => {
                let value = get(name)?;
                let p =
                    Catalog::placeholder(message, name).ok_or_else(|| format!("unknown {name}"))?;
                match (&p.ty, value) {
                    (ArgType::Int, Value::Number(n)) => out.push_str(&n.to_string()),
                    (ArgType::String, Value::String(s)) => out.push_str(s),
                    (ArgType::List { separator: sep }, Value::Array(items)) => {
                        let items: Vec<&str> = items.iter().filter_map(Value::as_str).collect();
                        out.push_str(&items.join(&separator(sep)));
                    }
                    _ => return Err(format!("{}: wrong value for {name}", message.name)),
                }
            }
            Node::Plural { arg, exact, other } => {
                let n = number_of(get(arg)?)
                    .ok_or_else(|| format!("{}: {arg} is not a number", message.name))?;
                let arm = exact
                    .iter()
                    .find(|(v, _)| *v == n)
                    .map_or(other, |(_, a)| a);
                render_into(message, arm, values, separator, Some(n), out)?;
            }
            Node::Select { arg, arms } => {
                let v = get(arg)?
                    .as_str()
                    .ok_or_else(|| format!("{}: {arg} is not an enum value", message.name))?;
                let (_, arm) = arms
                    .iter()
                    .find(|(k, _)| k == v)
                    .ok_or_else(|| format!("{}: {v:?} is not a value of {arg}", message.name))?;
                render_into(message, arm, values, separator, pound, out)?;
            }
        }
    }
    Ok(())
}
