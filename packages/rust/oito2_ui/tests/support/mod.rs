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

//! Helpers of the package tests: the JSON form of each token type, the
//! readers of the conformance arguments and of the source files.

pub mod l10n_manifest;
pub mod token_manifest;

use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};
use std::time::Duration;

use oito2_ui::{Color, CubicBezier, TextStyle};
use serde_json::{Map, Value, json};

/// Returns the repository root.
pub fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("../../..")
}

/// Returns a file of the repository as text.
pub fn read(relative: &str) -> String {
    fs::read_to_string(root().join(relative)).unwrap_or_else(|e| panic!("{relative}: {e}"))
}

/// Returns the cases of a conformance suite.
pub fn cases(suite: &str) -> Vec<Value> {
    let value: Value = serde_json::from_str(&read(&format!("conformance/{suite}.json"))).unwrap();
    value["cases"].as_array().unwrap().clone()
}

/// The JSON form a constant is compared in.
pub trait Repr {
    /// Returns the JSON form.
    fn repr(&self) -> Value;
}

impl Repr for Color {
    fn repr(&self) -> Value {
        json!(format!(
            "#{:02x}{:02x}{:02x}{:02x}",
            self.r, self.g, self.b, self.a
        ))
    }
}

impl Repr for f64 {
    fn repr(&self) -> Value {
        json!(self)
    }
}

impl Repr for u16 {
    fn repr(&self) -> Value {
        json!(self)
    }
}

impl Repr for Duration {
    fn repr(&self) -> Value {
        json!(self.as_secs_f64() * 1000.0)
    }
}

impl Repr for CubicBezier {
    fn repr(&self) -> Value {
        json!([self.x1, self.y1, self.x2, self.y2])
    }
}

impl Repr for &str {
    fn repr(&self) -> Value {
        json!(self)
    }
}

impl Repr for &[&str] {
    fn repr(&self) -> Value {
        json!(self)
    }
}

impl Repr for TextStyle {
    fn repr(&self) -> Value {
        json!({
            "fontFamily": self.font_family,
            "fontSize": self.font_size,
            "fontWeight": self.font_weight,
            "letterSpacing": self.letter_spacing,
            "lineHeight": self.line_height,
        })
    }
}

/// Readers of conformance arguments.
pub mod args {
    use serde_json::{Map, Value};

    /// Returns an integer argument.
    pub fn int(a: &Map<String, Value>, name: &str) -> i64 {
        a[name].as_i64().unwrap()
    }

    /// Returns a string argument.
    pub fn text<'a>(a: &'a Map<String, Value>, name: &str) -> &'a str {
        a[name].as_str().unwrap()
    }

    /// Returns a list argument.
    pub fn list<'a>(a: &'a Map<String, Value>, name: &str) -> Vec<&'a str> {
        a[name]
            .as_array()
            .unwrap()
            .iter()
            .map(|v| v.as_str().unwrap())
            .collect()
    }
}

/// A source token: its type (given or inherited) and its raw value.
struct Source {
    ty: String,
    value: Value,
}

fn walk(
    node: &Map<String, Value>,
    path: &str,
    ty: Option<&str>,
    out: &mut BTreeMap<String, Source>,
) {
    let ty = node.get("$type").and_then(Value::as_str).or(ty);
    if let Some(value) = node.get("$value") {
        out.insert(
            path.to_string(),
            Source {
                ty: ty.unwrap_or_default().to_string(),
                value: value.clone(),
            },
        );
        return;
    }
    for (key, child) in node {
        if let (false, Value::Object(child)) = (key.starts_with('$'), child) {
            let next = if path.is_empty() {
                key.clone()
            } else {
                format!("{path}.{key}")
            };
            walk(child, &next, ty, out);
        }
    }
}

/// Reads every token of `tokens/`, in path order, and returns the JSON form
/// of each value with references resolved: the form [`Repr`] gives.
pub fn expected_tokens() -> BTreeMap<String, Value> {
    let mut files: Vec<PathBuf> = fs::read_dir(root().join("tokens"))
        .unwrap()
        .map(|e| e.unwrap().path())
        .filter(|p| p.to_string_lossy().ends_with(".tokens.json"))
        .collect();
    files.sort();
    let mut sources = BTreeMap::new();
    for file in files {
        let value: Value = serde_json::from_str(&fs::read_to_string(file).unwrap()).unwrap();
        walk(value.as_object().unwrap(), "", None, &mut sources);
    }
    let resolve = |value: &Value| -> (String, Value) {
        let mut value = value.clone();
        let mut ty = String::new();
        while let Some(target) = value
            .as_str()
            .and_then(|s| s.strip_prefix('{'))
            .and_then(|s| s.strip_suffix('}'))
        {
            let source = &sources[target];
            ty = source.ty.clone();
            value = source.value.clone();
        }
        (ty, value)
    };
    let form = |ty: &str, value: &Value| -> Value {
        match ty {
            "color" => {
                let hex = value["hex"].as_str().unwrap().to_lowercase();
                let alpha = value.get("alpha").and_then(Value::as_f64).unwrap_or(1.0);
                json!(format!("{hex}{:02x}", (alpha * 255.0).round() as u8))
            }
            "dimension" => json!(value["value"].as_f64().unwrap()),
            "duration" => {
                let amount = value["value"].as_f64().unwrap();
                json!(if value["unit"] == "s" {
                    amount * 1000.0
                } else {
                    amount
                })
            }
            "number" => json!(value.as_f64().unwrap()),
            "cubicBezier" => {
                json!(
                    value
                        .as_array()
                        .unwrap()
                        .iter()
                        .map(|n| n.as_f64().unwrap())
                        .collect::<Vec<_>>()
                )
            }
            _ => value.clone(),
        }
    };
    let mut out = BTreeMap::new();
    for (path, source) in &sources {
        let (target_ty, value) = resolve(&source.value);
        let is_reference = source.value.as_str().is_some_and(|s| s.starts_with('{'));
        let ty = if is_reference {
            target_ty
        } else {
            source.ty.clone()
        };
        let repr = if ty == "typography" {
            let part = |name: &str, ty: &str| {
                let (t, v) = resolve(&value[name]);
                form(if t.is_empty() { ty } else { &t }, &v)
            };
            json!({
                "fontFamily": part("fontFamily", "fontFamily"),
                "fontSize": part("fontSize", "dimension"),
                "fontWeight": part("fontWeight", "fontWeight"),
                "letterSpacing": part("letterSpacing", "dimension"),
                "lineHeight": part("lineHeight", "number"),
            })
        } else {
            form(&ty, &value)
        };
        out.insert(path.clone(), repr);
    }
    out
}
