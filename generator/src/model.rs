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

//! A language-neutral view of the token set for the Rust, JavaScript and
//! CSS outputs: tokens grouped by top-level group, each with its names,
//! its documentation text and its value with every reference resolved.

use crate::dtcg::{Error, FontFamily, Node, Part, Token, TokenSet, TokenType, TokenValue};

/// A resolved token value.
#[derive(Debug, Clone, PartialEq)]
pub enum Value {
    /// A color as `[r, g, b, a]` bytes.
    Color([u8; 4]),
    /// A dimension in pixels.
    Px(f64),
    /// A duration in milliseconds.
    Ms(f64),
    /// Cubic Bézier control points `[x1, y1, x2, y2]`.
    Bezier([f64; 4]),
    /// One font family name.
    Family(String),
    /// Font family names, most preferred first.
    Families(Vec<String>),
    /// A font weight from 1 to 1000.
    Weight(u16),
    /// A plain number.
    Number(f64),
    /// A text style.
    Text(TextStyle),
}

/// A resolved text style.
#[derive(Debug, Clone, PartialEq)]
pub struct TextStyle {
    /// Font family name.
    pub family: String,
    /// Font size in pixels.
    pub size: f64,
    /// Font weight.
    pub weight: u16,
    /// Letter spacing in pixels.
    pub letter_spacing: f64,
    /// Line height as a multiple of the font size.
    pub line_height: f64,
}

/// A token of a group.
#[derive(Debug, Clone, PartialEq)]
pub struct Item {
    /// The names below the top-level group.
    pub names: Vec<String>,
    /// The dot-separated path of the token.
    pub path: String,
    /// The documentation: the description, then the value or the target.
    pub doc: String,
    /// The description alone, ending with a period.
    pub description: String,
    /// The path of the referenced token, for a reference.
    pub alias: Option<String>,
    /// The deprecation reason, for a deprecated token: its `$deprecated`
    /// text, empty when it is `true` without a reason. Given on the token
    /// or inherited from its nearest group that gives it.
    pub deprecated: Option<String>,
    /// The value, references resolved.
    pub value: Value,
}

/// A top-level group and its tokens, in file order.
#[derive(Debug, Clone, PartialEq)]
pub struct Group {
    /// The group name.
    pub name: String,
    /// The group description.
    pub doc: String,
    /// The tokens.
    pub items: Vec<Item>,
}

/// Returns the groups of the set, in file order.
pub fn groups(set: &TokenSet) -> Result<Vec<Group>, Error> {
    let mut out = Vec::new();
    for file in &set.files {
        for (top, node) in &file.root.children {
            let Node::Group(group) = node else {
                return Err(Error {
                    path: top.clone(),
                    message: "top-level tokens are not supported; put them in a group".into(),
                });
            };
            let mut tokens = Vec::new();
            collect(group, deprecation(&group.meta, None), &mut tokens);
            let mut items = Vec::new();
            for (token, deprecated) in tokens {
                items.push(item(set, token, deprecated)?);
            }
            out.push(Group {
                name: top.clone(),
                doc: group
                    .meta
                    .description
                    .clone()
                    .unwrap_or_else(|| format!("The `{top}` tokens of OITO2 UI.")),
                items,
            });
        }
    }
    Ok(out)
}

/// Returns the deprecation that `meta` gives, or `inherited` when it gives
/// none: `$deprecated: false` clears an inherited deprecation.
fn deprecation(meta: &crate::dtcg::Meta, inherited: Option<String>) -> Option<String> {
    match &meta.deprecated {
        Some(serde_json::Value::Bool(true)) => Some(String::new()),
        Some(serde_json::Value::String(reason)) => Some(reason.clone()),
        Some(_) => None,
        None => inherited,
    }
}

fn collect<'a>(
    group: &'a crate::dtcg::Group,
    deprecated: Option<String>,
    out: &mut Vec<(&'a Token, Option<String>)>,
) {
    for (_, node) in &group.children {
        match node {
            Node::Group(g) => collect(g, deprecation(&g.meta, deprecated.clone()), out),
            Node::Token(t) => out.push((t, deprecation(&t.meta, deprecated.clone()))),
        }
    }
}

fn item(set: &TokenSet, token: &Token, deprecated: Option<String>) -> Result<Item, Error> {
    let path = token.dotted();
    let target = set.resolve(token)?;
    let value = resolved(set, target)?;
    let mut doc = token
        .meta
        .description
        .clone()
        .unwrap_or_else(|| format!("The `{path}` token."));
    if !doc.ends_with('.') {
        doc.push('.');
    }
    let description = doc.clone();
    let shown = shown(&value);
    let alias = match &token.value {
        TokenValue::Alias(a) => Some(a.clone()),
        _ => None,
    };
    match &alias {
        Some(a) if shown.is_empty() => doc.push_str(&format!(" Same as `{a}`.")),
        Some(a) => doc.push_str(&format!(" Same as `{a}`: {shown}.")),
        None if !shown.is_empty() => doc.push_str(&format!(" Value: {shown}.")),
        None => {}
    }
    match deprecated.as_deref() {
        Some("") => doc.push_str(" Deprecated."),
        Some(reason) => {
            doc.push_str(&format!(" Deprecated: {}", reason.trim()));
            if !reason.trim().ends_with('.') {
                doc.push('.');
            }
        }
        None => {}
    }
    Ok(Item {
        names: token.path[1..].to_vec(),
        path,
        doc,
        description,
        alias,
        deprecated,
        value,
    })
}

fn part<'a, T>(
    set: &'a TokenSet,
    part: &'a Part<T>,
    ty: TokenType,
    path: &str,
) -> Result<Result<&'a T, &'a TokenValue>, Error> {
    match part {
        Part::Literal(v) => Ok(Ok(v)),
        Part::Alias(a) => Ok(Err(&set.resolve_alias(a, ty, path)?.value)),
    }
}

/// Returns the value of a token that is not a reference.
fn resolved(set: &TokenSet, token: &Token) -> Result<Value, Error> {
    let path = token.dotted();
    let number = |n: &serde_json::Number| n.as_f64().unwrap_or(0.0);
    Ok(match &token.value {
        TokenValue::Alias(_) => unreachable!("references are resolved before"),
        TokenValue::Color(c) => Value::Color(c.rgba8()),
        TokenValue::Dimension(m) => Value::Px(m.amount()),
        TokenValue::Duration(m) => Value::Ms(m.milliseconds()),
        TokenValue::CubicBezier(p) => {
            Value::Bezier([number(&p[0]), number(&p[1]), number(&p[2]), number(&p[3])])
        }
        TokenValue::FontFamily(FontFamily::Single(s)) => Value::Family(s.clone()),
        TokenValue::FontFamily(FontFamily::List(l)) => Value::Families(l.clone()),
        TokenValue::FontWeight(w) => Value::Weight(w.numeric()),
        TokenValue::Number(n) => Value::Number(number(n)),
        TokenValue::Typography(t) => {
            let family = match part(set, &t.font_family, TokenType::FontFamily, &path)? {
                Ok(f) => f.clone(),
                Err(TokenValue::FontFamily(f)) => f.clone(),
                Err(_) => unreachable!("type checked"),
            };
            let FontFamily::Single(family) = family else {
                return Err(Error {
                    path,
                    message: "the fontFamily of a text style must be a single name".into(),
                });
            };
            let measure = |p: &Part<crate::dtcg::Measure>| -> Result<f64, Error> {
                Ok(match part(set, p, TokenType::Dimension, &path)? {
                    Ok(m) => m.amount(),
                    Err(TokenValue::Dimension(m)) => m.amount(),
                    Err(_) => unreachable!("type checked"),
                })
            };
            let weight = match part(set, &t.font_weight, TokenType::FontWeight, &path)? {
                Ok(w) => w.numeric(),
                Err(TokenValue::FontWeight(w)) => w.numeric(),
                Err(_) => unreachable!("type checked"),
            };
            let line_height = match part(set, &t.line_height, TokenType::Number, &path)? {
                Ok(n) => number(n),
                Err(TokenValue::Number(n)) => number(n),
                Err(_) => unreachable!("type checked"),
            };
            Value::Text(TextStyle {
                family,
                size: measure(&t.font_size)?,
                weight,
                letter_spacing: measure(&t.letter_spacing)?,
                line_height,
            })
        }
    })
}

/// Returns a short, human-readable form of a value for documentation.
pub fn shown(value: &Value) -> String {
    match value {
        Value::Color([r, g, b, a]) => {
            if *a == 255 {
                format!("#{r:02X}{g:02X}{b:02X}")
            } else {
                format!("#{r:02X}{g:02X}{b:02X} at {a}/255 opacity")
            }
        }
        Value::Px(v) => format!("{v} px"),
        Value::Ms(v) => format!("{v} ms"),
        Value::Bezier(p) => format!("cubic-bezier({}, {}, {}, {})", p[0], p[1], p[2], p[3]),
        Value::Family(s) => s.clone(),
        Value::Families(l) => l.join(", "),
        Value::Weight(w) => w.to_string(),
        Value::Number(n) => n.to_string(),
        Value::Text(_) => String::new(),
    }
}

/// Splits a camelCase name into lowercase words: `surfaceContainer` gives
/// `["surface", "container"]`, `fontSize2` gives `["font", "size2"]`.
pub fn words(name: &str) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    for c in name.chars() {
        if c.is_ascii_uppercase() || out.is_empty() || matches!(c, '-' | '_') {
            if matches!(c, '-' | '_') {
                out.push(String::new());
                continue;
            }
            out.push(String::new());
        }
        out.last_mut().expect("pushed").push(c.to_ascii_lowercase());
    }
    out.retain(|w| !w.is_empty());
    out
}

/// Returns the words of several names, in order.
pub fn path_words(names: &[String]) -> Vec<String> {
    names.iter().flat_map(|n| words(n)).collect()
}

/// Returns a lowerCamelCase name from words.
pub fn lower_camel(words: &[String]) -> String {
    let mut out = String::new();
    for (i, w) in words.iter().enumerate() {
        if i == 0 {
            out.push_str(w);
        } else {
            let mut chars = w.chars();
            if let Some(c) = chars.next() {
                out.push(c.to_ascii_uppercase());
                out.extend(chars);
            }
        }
    }
    out
}
