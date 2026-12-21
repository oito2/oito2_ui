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

//! Reads, validates and writes design token files in the DTCG format
//! (Design Tokens Format Module 2025.10).
//!
//! [`TokenFile::parse`] turns a file into a tree of groups and tokens with
//! typed values; [`TokenFile::to_json`] turns the tree back into JSON that
//! is equal to the input. [`TokenSet::new`] joins several files into one
//! namespace and checks the types and references across them.

use std::collections::{BTreeMap, HashSet};
use std::fmt;

use serde_json::{Map, Number, Value};

/// An error found in a token file, with the path of the offending node.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Error {
    /// Dot-separated path of the node, or the file name for file-level errors.
    pub path: String,
    /// What is wrong.
    pub message: String,
}

impl Error {
    fn new(path: impl Into<String>, message: impl Into<String>) -> Self {
        Self {
            path: path.into(),
            message: message.into(),
        }
    }
}

impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{}: {}", self.path, self.message)
    }
}

impl std::error::Error for Error {}

/// The token types this generator supports.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum TokenType {
    /// `color`, in the sRGB color space.
    Color,
    /// `dimension`, in pixels.
    Dimension,
    /// `duration`, in milliseconds or seconds.
    Duration,
    /// `cubicBezier`, four control-point coordinates.
    CubicBezier,
    /// `fontFamily`, one name or a list of names.
    FontFamily,
    /// `fontWeight`, a number from 1 to 1000 or a named weight.
    FontWeight,
    /// `number`, any JSON number.
    Number,
    /// `typography`, the composite text style.
    Typography,
}

impl TokenType {
    /// Returns the type named `name` in a `$type` property, or `None` when
    /// the generator does not support it.
    pub fn from_name(name: &str) -> Option<Self> {
        Some(match name {
            "color" => Self::Color,
            "dimension" => Self::Dimension,
            "duration" => Self::Duration,
            "cubicBezier" => Self::CubicBezier,
            "fontFamily" => Self::FontFamily,
            "fontWeight" => Self::FontWeight,
            "number" => Self::Number,
            "typography" => Self::Typography,
            _ => return None,
        })
    }

    /// Returns the name of this type as written in a `$type` property.
    pub fn name(self) -> &'static str {
        match self {
            Self::Color => "color",
            Self::Dimension => "dimension",
            Self::Duration => "duration",
            Self::CubicBezier => "cubicBezier",
            Self::FontFamily => "fontFamily",
            Self::FontWeight => "fontWeight",
            Self::Number => "number",
            Self::Typography => "typography",
        }
    }
}

/// An sRGB color value.
#[derive(Debug, Clone, PartialEq)]
pub struct Color {
    /// Red, green and blue, each from 0 to 1, as written in the file.
    pub components: [Number; 3],
    /// Opacity from 0 to 1, when the file gives one (1 otherwise).
    pub alpha: Option<Number>,
    /// The `#rrggbb` fallback, when the file gives one.
    pub hex: Option<String>,
}

impl Color {
    /// Returns the red, green, blue and alpha channels as bytes, each
    /// component rounded to the nearest of the 256 steps.
    pub fn rgba8(&self) -> [u8; 4] {
        let byte = |n: &Number| (n.as_f64().unwrap_or(0.0) * 255.0).round() as u8;
        let alpha = self.alpha.as_ref().map_or(255, byte);
        [
            byte(&self.components[0]),
            byte(&self.components[1]),
            byte(&self.components[2]),
            alpha,
        ]
    }
}

/// A measure with its unit, used by dimensions and durations.
#[derive(Debug, Clone, PartialEq)]
pub struct Measure {
    /// The amount, as written in the file.
    pub value: Number,
    /// The unit: `px` for dimensions, `ms` or `s` for durations.
    pub unit: String,
}

impl Measure {
    /// Returns the amount as a float.
    pub fn amount(&self) -> f64 {
        self.value.as_f64().unwrap_or(0.0)
    }

    /// Returns the amount in milliseconds, for a duration.
    pub fn milliseconds(&self) -> f64 {
        if self.unit == "s" {
            self.amount() * 1000.0
        } else {
            self.amount()
        }
    }
}

/// A font family value: one name or names in order of preference.
#[derive(Debug, Clone, PartialEq)]
pub enum FontFamily {
    /// A single family name.
    Single(String),
    /// Family names, most preferred first.
    List(Vec<String>),
}

/// A font weight value: a number, or one of the names the format defines.
#[derive(Debug, Clone, PartialEq)]
pub enum FontWeight {
    /// A weight from 1 to 1000.
    Numeric(Number),
    /// A named weight, such as `semi-bold`.
    Named(String),
}

impl FontWeight {
    /// Returns the weight as a number from 1 to 1000.
    pub fn numeric(&self) -> u16 {
        match self {
            Self::Numeric(n) => n.as_f64().unwrap_or(400.0).round() as u16,
            Self::Named(name) => named_weight(name).unwrap_or(400),
        }
    }
}

/// Returns the numeric weight of a named weight, or `None` for an unknown name.
fn named_weight(name: &str) -> Option<u16> {
    Some(match name {
        "thin" | "hairline" => 100,
        "extra-light" | "ultra-light" => 200,
        "light" => 300,
        "normal" | "regular" | "book" => 400,
        "medium" => 500,
        "semi-bold" | "demi-bold" => 600,
        "bold" => 700,
        "extra-bold" | "ultra-bold" => 800,
        "black" | "heavy" => 900,
        "extra-black" | "ultra-black" => 950,
        _ => return None,
    })
}

/// A member of a composite value: a literal value or a reference to a token.
#[derive(Debug, Clone, PartialEq)]
pub enum Part<T> {
    /// A literal value.
    Literal(T),
    /// A reference to the token at this dot-separated path.
    Alias(String),
}

/// A typography (composite text style) value.
#[derive(Debug, Clone, PartialEq)]
pub struct Typography {
    /// The font family.
    pub font_family: Part<FontFamily>,
    /// The font size, a dimension.
    pub font_size: Part<Measure>,
    /// The font weight.
    pub font_weight: Part<FontWeight>,
    /// Extra space between letters, a dimension.
    pub letter_spacing: Part<Measure>,
    /// The line height as a multiple of the font size.
    pub line_height: Part<Number>,
}

/// The value of a token.
#[derive(Debug, Clone, PartialEq)]
pub enum TokenValue {
    /// A reference to the token at this dot-separated path.
    Alias(String),
    /// A color.
    Color(Color),
    /// A dimension.
    Dimension(Measure),
    /// A duration.
    Duration(Measure),
    /// The control points `[x1, y1, x2, y2]` of a cubic Bézier curve.
    CubicBezier([Number; 4]),
    /// A font family.
    FontFamily(FontFamily),
    /// A font weight.
    FontWeight(FontWeight),
    /// A number.
    Number(Number),
    /// A text style.
    Typography(Box<Typography>),
}

/// The `$`-properties a group and a token have in common.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Meta {
    /// The `$description` text.
    pub description: Option<String>,
    /// The `$type` given on this node, if any.
    pub declared_type: Option<TokenType>,
    /// The `$deprecated` value: `true`, `false` or a reason.
    pub deprecated: Option<Value>,
    /// The `$extensions` object, kept as written.
    pub extensions: Option<Value>,
}

/// A token: a node with a `$value`.
#[derive(Debug, Clone, PartialEq)]
pub struct Token {
    /// The names from the file root to this token.
    pub path: Vec<String>,
    /// The token's own properties.
    pub meta: Meta,
    /// The type of the token, given on it or inherited from its groups;
    /// `None` only for a reference, which takes the type of its target.
    pub inherited_type: Option<TokenType>,
    /// The value.
    pub value: TokenValue,
}

impl Token {
    /// Returns the dot-separated path of this token.
    pub fn dotted(&self) -> String {
        self.path.join(".")
    }
}

/// A child of a group.
#[derive(Debug, Clone, PartialEq)]
pub enum Node {
    /// A nested group.
    Group(Group),
    /// A token.
    Token(Token),
}

/// A group: a node without a `$value`, holding tokens and other groups.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Group {
    /// The group's own properties.
    pub meta: Meta,
    /// The children, in file order.
    pub children: Vec<(String, Node)>,
}

/// One token file.
#[derive(Debug, Clone, PartialEq)]
pub struct TokenFile {
    /// The file name, used in error messages.
    pub name: String,
    /// The root group.
    pub root: Group,
}

impl TokenFile {
    /// Parses the JSON text of a token file named `name`.
    ///
    /// Returns an error for invalid JSON, invalid names, unsupported types
    /// or values that do not match their type. References are checked by
    /// [`TokenSet::new`], once every file is known.
    pub fn parse(name: &str, text: &str) -> Result<Self, Error> {
        let json: Value = serde_json::from_str(text)
            .map_err(|e| Error::new(name, format!("invalid JSON: {e}")))?;
        let Value::Object(map) = json else {
            return Err(Error::new(name, "the file must hold a JSON object"));
        };
        let root = parse_group(&map, &[], None)?;
        Ok(Self {
            name: name.to_string(),
            root,
        })
    }

    /// Returns the file as JSON, equal to the JSON it was parsed from.
    pub fn to_json(&self) -> Value {
        Value::Object(group_to_json(&self.root))
    }

    /// Returns every token of the file, in file order.
    pub fn tokens(&self) -> Vec<&Token> {
        let mut out = Vec::new();
        collect_tokens(&self.root, &mut out);
        out
    }
}

fn collect_tokens<'a>(group: &'a Group, out: &mut Vec<&'a Token>) {
    for (_, node) in &group.children {
        match node {
            Node::Group(g) => collect_tokens(g, out),
            Node::Token(t) => out.push(t),
        }
    }
}

/// Checks a token or group name against the format's rules.
fn check_name(name: &str, path: &str) -> Result<(), Error> {
    if name.is_empty() {
        return Err(Error::new(path, "empty name"));
    }
    if name.starts_with('$') {
        return Err(Error::new(path, format!("unknown property {name:?}")));
    }
    if name.contains(['{', '}', '.']) {
        return Err(Error::new(
            path,
            format!("name {name:?} must not contain '{{', '}}' or '.'"),
        ));
    }
    Ok(())
}

fn join(path: &[String]) -> String {
    path.join(".")
}

/// Reads the `$description`, `$type`, `$deprecated` and `$extensions`
/// properties of a node.
fn parse_meta(map: &Map<String, Value>, path: &str) -> Result<Meta, Error> {
    let mut meta = Meta::default();
    if let Some(v) = map.get("$description") {
        let Value::String(s) = v else {
            return Err(Error::new(path, "$description must be a string"));
        };
        meta.description = Some(s.clone());
    }
    if let Some(v) = map.get("$type") {
        let Value::String(s) = v else {
            return Err(Error::new(path, "$type must be a string"));
        };
        meta.declared_type = Some(
            TokenType::from_name(s)
                .ok_or_else(|| Error::new(path, format!("unsupported $type {s:?}")))?,
        );
    }
    if let Some(v) = map.get("$deprecated") {
        if !matches!(v, Value::Bool(_) | Value::String(_)) {
            return Err(Error::new(
                path,
                "$deprecated must be a boolean or a string",
            ));
        }
        meta.deprecated = Some(v.clone());
    }
    if let Some(v) = map.get("$extensions") {
        if !v.is_object() {
            return Err(Error::new(path, "$extensions must be an object"));
        }
        meta.extensions = Some(v.clone());
    }
    Ok(meta)
}

fn parse_group(
    map: &Map<String, Value>,
    path: &[String],
    inherited: Option<TokenType>,
) -> Result<Group, Error> {
    let here = join(path);
    for key in map.keys() {
        if key.starts_with('$')
            && !matches!(
                key.as_str(),
                "$description" | "$type" | "$deprecated" | "$extensions"
            )
        {
            return Err(Error::new(
                &here,
                format!("unsupported group property {key:?}"),
            ));
        }
    }
    let meta = parse_meta(map, &here)?;
    let inherited = meta.declared_type.or(inherited);
    let mut children = Vec::new();
    for (key, value) in map {
        if key.starts_with('$') {
            continue;
        }
        let mut child_path = path.to_vec();
        child_path.push(key.clone());
        check_name(key, &join(&child_path))?;
        let Value::Object(child) = value else {
            return Err(Error::new(
                join(&child_path),
                "a group or token must be a JSON object",
            ));
        };
        let node = if child.contains_key("$value") {
            Node::Token(parse_token(child, child_path, inherited)?)
        } else {
            Node::Group(parse_group(child, &child_path, inherited)?)
        };
        children.push((key.clone(), node));
    }
    Ok(Group { meta, children })
}

fn parse_token(
    map: &Map<String, Value>,
    path: Vec<String>,
    inherited: Option<TokenType>,
) -> Result<Token, Error> {
    let here = join(&path);
    for key in map.keys() {
        if !matches!(
            key.as_str(),
            "$value" | "$description" | "$type" | "$deprecated" | "$extensions"
        ) {
            return Err(Error::new(
                &here,
                format!("unsupported token property {key:?}"),
            ));
        }
    }
    let meta = parse_meta(map, &here)?;
    let ty = meta.declared_type.or(inherited);
    let raw = &map["$value"];
    let value = if let Some(target) = alias_of(raw) {
        TokenValue::Alias(target)
    } else {
        let ty = ty.ok_or_else(|| Error::new(&here, "no $type on the token or its groups"))?;
        parse_value(ty, raw, &here)?
    };
    Ok(Token {
        path,
        meta,
        inherited_type: ty,
        value,
    })
}

/// Returns the target path of a `{a.b.c}` reference, or `None` when the
/// value is not a reference.
fn alias_of(value: &Value) -> Option<String> {
    let s = value.as_str()?;
    let inner = s.strip_prefix('{')?.strip_suffix('}')?;
    if inner.is_empty() || inner.contains(['{', '}']) {
        return None;
    }
    Some(inner.to_string())
}

fn number_in(value: &Value, min: f64, max: f64, what: &str, path: &str) -> Result<Number, Error> {
    let Value::Number(n) = value else {
        return Err(Error::new(path, format!("{what} must be a number")));
    };
    let f = n.as_f64().unwrap_or(f64::NAN);
    if !(min..=max).contains(&f) {
        return Err(Error::new(
            path,
            format!("{what} must be between {min} and {max}"),
        ));
    }
    Ok(n.clone())
}

fn object<'a>(value: &'a Value, what: &str, path: &str) -> Result<&'a Map<String, Value>, Error> {
    value
        .as_object()
        .ok_or_else(|| Error::new(path, format!("a {what} value must be an object")))
}

fn only_keys(map: &Map<String, Value>, allowed: &[&str], path: &str) -> Result<(), Error> {
    for key in map.keys() {
        if !allowed.contains(&key.as_str()) {
            return Err(Error::new(path, format!("unexpected member {key:?}")));
        }
    }
    Ok(())
}

fn parse_color(value: &Value, path: &str) -> Result<Color, Error> {
    let map = object(value, "color", path)?;
    only_keys(map, &["colorSpace", "components", "alpha", "hex"], path)?;
    match map.get("colorSpace") {
        Some(Value::String(s)) if s == "srgb" => {}
        Some(Value::String(s)) => {
            return Err(Error::new(path, format!("unsupported colorSpace {s:?}")));
        }
        _ => return Err(Error::new(path, "colorSpace must be the string \"srgb\"")),
    }
    let Some(Value::Array(items)) = map.get("components") else {
        return Err(Error::new(path, "components must be an array"));
    };
    if items.len() != 3 {
        return Err(Error::new(path, "srgb components must have 3 numbers"));
    }
    let mut components = Vec::with_capacity(3);
    for item in items {
        components.push(number_in(item, 0.0, 1.0, "a component", path)?);
    }
    let alpha = match map.get("alpha") {
        Some(v) => Some(number_in(v, 0.0, 1.0, "alpha", path)?),
        None => None,
    };
    let hex = match map.get("hex") {
        Some(Value::String(s)) => Some(s.clone()),
        Some(_) => return Err(Error::new(path, "hex must be a string")),
        None => None,
    };
    let color = Color {
        components: [
            components[0].clone(),
            components[1].clone(),
            components[2].clone(),
        ],
        alpha,
        hex,
    };
    if let Some(hex) = &color.hex {
        let [r, g, b, _] = color.rgba8();
        let expected = format!("#{r:02x}{g:02x}{b:02x}");
        if hex.to_ascii_lowercase() != expected || hex.len() != 7 {
            return Err(Error::new(
                path,
                format!("hex {hex} does not match the components ({expected})"),
            ));
        }
    }
    Ok(color)
}

fn parse_measure(value: &Value, units: &[&str], what: &str, path: &str) -> Result<Measure, Error> {
    let map = object(value, what, path)?;
    only_keys(map, &["value", "unit"], path)?;
    let Some(Value::Number(n)) = map.get("value") else {
        return Err(Error::new(path, format!("a {what} needs a numeric value")));
    };
    let Some(Value::String(unit)) = map.get("unit") else {
        return Err(Error::new(path, format!("a {what} needs a unit")));
    };
    if !units.contains(&unit.as_str()) {
        return Err(Error::new(
            path,
            format!(
                "unsupported {what} unit {unit:?} (expected {})",
                units.join(" or ")
            ),
        ));
    }
    Ok(Measure {
        value: n.clone(),
        unit: unit.clone(),
    })
}

fn parse_font_family(value: &Value, path: &str) -> Result<FontFamily, Error> {
    match value {
        Value::String(s) if !s.is_empty() => Ok(FontFamily::Single(s.clone())),
        Value::Array(items) if !items.is_empty() => items
            .iter()
            .map(|i| match i {
                Value::String(s) if !s.is_empty() => Ok(s.clone()),
                _ => Err(Error::new(
                    path,
                    "font family names must be non-empty strings",
                )),
            })
            .collect::<Result<Vec<_>, _>>()
            .map(FontFamily::List),
        _ => Err(Error::new(
            path,
            "a fontFamily must be a name or a non-empty list of names",
        )),
    }
}

fn parse_font_weight(value: &Value, path: &str) -> Result<FontWeight, Error> {
    match value {
        Value::Number(_) => Ok(FontWeight::Numeric(number_in(
            value,
            1.0,
            1000.0,
            "a fontWeight",
            path,
        )?)),
        Value::String(s) if named_weight(s).is_some() => Ok(FontWeight::Named(s.clone())),
        _ => Err(Error::new(
            path,
            "a fontWeight must be a number from 1 to 1000 or a named weight",
        )),
    }
}

fn parse_part<T>(
    value: Option<&Value>,
    member: &str,
    path: &str,
    parse: impl FnOnce(&Value, &str) -> Result<T, Error>,
) -> Result<Part<T>, Error> {
    let value = value.ok_or_else(|| Error::new(path, format!("missing member {member:?}")))?;
    match alias_of(value) {
        Some(target) => Ok(Part::Alias(target)),
        None => Ok(Part::Literal(parse(value, &format!("{path} ({member})"))?)),
    }
}

fn parse_value(ty: TokenType, value: &Value, path: &str) -> Result<TokenValue, Error> {
    Ok(match ty {
        TokenType::Color => TokenValue::Color(parse_color(value, path)?),
        TokenType::Dimension => {
            TokenValue::Dimension(parse_measure(value, &["px"], "dimension", path)?)
        }
        TokenType::Duration => {
            let m = parse_measure(value, &["ms", "s"], "duration", path)?;
            if m.amount() < 0.0 {
                return Err(Error::new(path, "a duration cannot be negative"));
            }
            TokenValue::Duration(m)
        }
        TokenType::CubicBezier => {
            let Value::Array(items) = value else {
                return Err(Error::new(
                    path,
                    "a cubicBezier must be an array of 4 numbers",
                ));
            };
            if items.len() != 4 {
                return Err(Error::new(
                    path,
                    "a cubicBezier must be an array of 4 numbers",
                ));
            }
            let x1 = number_in(&items[0], 0.0, 1.0, "x1", path)?;
            let y1 = number_in(&items[1], f64::MIN, f64::MAX, "y1", path)?;
            let x2 = number_in(&items[2], 0.0, 1.0, "x2", path)?;
            let y2 = number_in(&items[3], f64::MIN, f64::MAX, "y2", path)?;
            TokenValue::CubicBezier([x1, y1, x2, y2])
        }
        TokenType::FontFamily => TokenValue::FontFamily(parse_font_family(value, path)?),
        TokenType::FontWeight => TokenValue::FontWeight(parse_font_weight(value, path)?),
        TokenType::Number => {
            TokenValue::Number(number_in(value, f64::MIN, f64::MAX, "a number", path)?)
        }
        TokenType::Typography => {
            let map = object(value, "typography", path)?;
            only_keys(
                map,
                &[
                    "fontFamily",
                    "fontSize",
                    "fontWeight",
                    "letterSpacing",
                    "lineHeight",
                ],
                path,
            )?;
            TokenValue::Typography(Box::new(Typography {
                font_family: parse_part(
                    map.get("fontFamily"),
                    "fontFamily",
                    path,
                    parse_font_family,
                )?,
                font_size: parse_part(map.get("fontSize"), "fontSize", path, |v, p| {
                    parse_measure(v, &["px"], "dimension", p)
                })?,
                font_weight: parse_part(
                    map.get("fontWeight"),
                    "fontWeight",
                    path,
                    parse_font_weight,
                )?,
                letter_spacing: parse_part(
                    map.get("letterSpacing"),
                    "letterSpacing",
                    path,
                    |v, p| parse_measure(v, &["px"], "dimension", p),
                )?,
                line_height: parse_part(map.get("lineHeight"), "lineHeight", path, |v, p| {
                    number_in(v, 0.0, f64::MAX, "lineHeight", p)
                })?,
            }))
        }
    })
}

// ---------------------------------------------------------------- writing

fn meta_to_json(meta: &Meta, out: &mut Map<String, Value>) {
    if let Some(d) = &meta.description {
        out.insert("$description".into(), Value::String(d.clone()));
    }
    if let Some(t) = meta.declared_type {
        out.insert("$type".into(), Value::String(t.name().into()));
    }
    if let Some(d) = &meta.deprecated {
        out.insert("$deprecated".into(), d.clone());
    }
    if let Some(e) = &meta.extensions {
        out.insert("$extensions".into(), e.clone());
    }
}

fn group_to_json(group: &Group) -> Map<String, Value> {
    let mut out = Map::new();
    meta_to_json(&group.meta, &mut out);
    for (name, node) in &group.children {
        let child = match node {
            Node::Group(g) => group_to_json(g),
            Node::Token(t) => {
                let mut m = Map::new();
                m.insert("$value".into(), value_to_json(&t.value));
                meta_to_json(&t.meta, &mut m);
                m
            }
        };
        out.insert(name.clone(), Value::Object(child));
    }
    out
}

fn alias_json(target: &str) -> Value {
    Value::String(format!("{{{target}}}"))
}

fn measure_json(m: &Measure) -> Value {
    let mut map = Map::new();
    map.insert("value".into(), Value::Number(m.value.clone()));
    map.insert("unit".into(), Value::String(m.unit.clone()));
    Value::Object(map)
}

fn family_json(f: &FontFamily) -> Value {
    match f {
        FontFamily::Single(s) => Value::String(s.clone()),
        FontFamily::List(l) => Value::Array(l.iter().cloned().map(Value::String).collect()),
    }
}

fn weight_json(w: &FontWeight) -> Value {
    match w {
        FontWeight::Numeric(n) => Value::Number(n.clone()),
        FontWeight::Named(s) => Value::String(s.clone()),
    }
}

fn part_json<T>(part: &Part<T>, literal: impl FnOnce(&T) -> Value) -> Value {
    match part {
        Part::Literal(v) => literal(v),
        Part::Alias(target) => alias_json(target),
    }
}

/// Returns the JSON form of a token value.
pub fn value_to_json(value: &TokenValue) -> Value {
    match value {
        TokenValue::Alias(target) => alias_json(target),
        TokenValue::Color(c) => {
            let mut map = Map::new();
            map.insert("colorSpace".into(), Value::String("srgb".into()));
            map.insert(
                "components".into(),
                Value::Array(c.components.iter().cloned().map(Value::Number).collect()),
            );
            if let Some(a) = &c.alpha {
                map.insert("alpha".into(), Value::Number(a.clone()));
            }
            if let Some(h) = &c.hex {
                map.insert("hex".into(), Value::String(h.clone()));
            }
            Value::Object(map)
        }
        TokenValue::Dimension(m) | TokenValue::Duration(m) => measure_json(m),
        TokenValue::CubicBezier(points) => {
            Value::Array(points.iter().cloned().map(Value::Number).collect())
        }
        TokenValue::FontFamily(f) => family_json(f),
        TokenValue::FontWeight(w) => weight_json(w),
        TokenValue::Number(n) => Value::Number(n.clone()),
        TokenValue::Typography(t) => {
            let mut map = Map::new();
            map.insert("fontFamily".into(), part_json(&t.font_family, family_json));
            map.insert("fontSize".into(), part_json(&t.font_size, measure_json));
            map.insert("fontWeight".into(), part_json(&t.font_weight, weight_json));
            map.insert(
                "letterSpacing".into(),
                part_json(&t.letter_spacing, measure_json),
            );
            map.insert(
                "lineHeight".into(),
                part_json(&t.line_height, |n| Value::Number(n.clone())),
            );
            Value::Object(map)
        }
    }
}

// ---------------------------------------------------------------- token set

/// Several token files sharing one namespace, with every reference checked.
#[derive(Debug, Clone)]
pub struct TokenSet {
    /// The files, in the order given.
    pub files: Vec<TokenFile>,
    index: BTreeMap<String, (usize, Vec<String>)>,
}

impl TokenSet {
    /// Joins `files` into one namespace.
    ///
    /// Returns an error when two files define the same top-level group,
    /// when a reference points at no token, when references form a cycle,
    /// or when a reference's target has a type other than the one needed.
    pub fn new(files: Vec<TokenFile>) -> Result<Self, Error> {
        let mut tops: BTreeMap<String, String> = BTreeMap::new();
        let mut index = BTreeMap::new();
        for (i, file) in files.iter().enumerate() {
            for (name, _) in &file.root.children {
                if let Some(other) = tops.insert(name.clone(), file.name.clone()) {
                    return Err(Error::new(
                        name,
                        format!("defined in both {other} and {}", file.name),
                    ));
                }
            }
            for token in file.tokens() {
                index.insert(token.dotted(), (i, token.path.clone()));
            }
        }
        let set = Self { files, index };
        for token in set.tokens() {
            set.check_token(token)?;
        }
        Ok(set)
    }

    /// Returns every token, file by file, in file order.
    pub fn tokens(&self) -> Vec<&Token> {
        self.files.iter().flat_map(|f| f.tokens()).collect()
    }

    /// Returns the token at the dot-separated `path`, if there is one.
    pub fn get(&self, path: &str) -> Option<&Token> {
        let (file, segments) = self.index.get(path)?;
        let mut group = &self.files[*file].root;
        let (last, parents) = segments.split_last()?;
        for name in parents {
            group = match group.children.iter().find(|(n, _)| n == name)? {
                (_, Node::Group(g)) => g,
                _ => return None,
            };
        }
        match group.children.iter().find(|(n, _)| n == last)? {
            (_, Node::Token(t)) => Some(t),
            _ => None,
        }
    }

    /// Follows references from `token` to the token that holds a literal
    /// value, and returns it.
    pub fn resolve<'a>(&'a self, token: &'a Token) -> Result<&'a Token, Error> {
        let mut seen = HashSet::new();
        let mut current = token;
        while let TokenValue::Alias(target) = &current.value {
            if !seen.insert(current.dotted()) {
                return Err(Error::new(token.dotted(), "circular reference"));
            }
            current = self.get(target).ok_or_else(|| {
                Error::new(
                    current.dotted(),
                    format!("reference to unknown token {{{target}}}"),
                )
            })?;
        }
        Ok(current)
    }

    /// Returns the type of a token, following references.
    pub fn type_of(&self, token: &Token) -> Result<TokenType, Error> {
        let target = self.resolve(token)?;
        target
            .inherited_type
            .ok_or_else(|| Error::new(target.dotted(), "no $type"))
    }

    /// Resolves the reference `target` found in `path` and checks that its
    /// type is `expected`.
    pub fn resolve_alias(
        &self,
        target: &str,
        expected: TokenType,
        path: &str,
    ) -> Result<&Token, Error> {
        let token = self
            .get(target)
            .ok_or_else(|| Error::new(path, format!("reference to unknown token {{{target}}}")))?;
        let resolved = self.resolve(token)?;
        let ty = self.type_of(resolved)?;
        if ty != expected {
            return Err(Error::new(
                path,
                format!(
                    "{{{target}}} is a {} token, expected {}",
                    ty.name(),
                    expected.name()
                ),
            ));
        }
        Ok(resolved)
    }

    fn check_token(&self, token: &Token) -> Result<(), Error> {
        let path = token.dotted();
        if let TokenValue::Alias(target) = &token.value {
            let resolved = self.resolve(token)?;
            let ty = self.type_of(resolved)?;
            if let Some(own) = token.inherited_type
                && own != ty
            {
                return Err(Error::new(
                    &path,
                    format!(
                        "{{{target}}} is a {} token, but the token's type is {}",
                        ty.name(),
                        own.name()
                    ),
                ));
            }
        }
        if let TokenValue::Typography(t) = &token.value {
            if let Part::Alias(a) = &t.font_family {
                self.resolve_alias(a, TokenType::FontFamily, &path)?;
            }
            if let Part::Alias(a) = &t.font_size {
                self.resolve_alias(a, TokenType::Dimension, &path)?;
            }
            if let Part::Alias(a) = &t.font_weight {
                self.resolve_alias(a, TokenType::FontWeight, &path)?;
            }
            if let Part::Alias(a) = &t.letter_spacing {
                self.resolve_alias(a, TokenType::Dimension, &path)?;
            }
            if let Part::Alias(a) = &t.line_height {
                self.resolve_alias(a, TokenType::Number, &path)?;
            }
        }
        Ok(())
    }
}
