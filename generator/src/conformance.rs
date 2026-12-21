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

//! Checks the conformance vectors under `conformance/`.
//!
//! `conformance/index.json` names the spec version and lists every suite.
//! Each suite file holds a `suite` id equal to its path, a `spec` link to
//! the section of `spec/` that defines the rule, a `description`, an
//! optional `tolerance` for floating-point comparisons, optional
//! `constants` and a non-empty list of `cases`, each with an `input`, an
//! `expected` value and an optional `name`.

use std::collections::{BTreeSet, HashSet};
use std::fs;
use std::path::{Path, PathBuf};

use serde_json::{Map, Value};

/// Folder of the conformance vectors, relative to the repository root.
pub const DIR: &str = "conformance";

/// Name of the index file inside [`DIR`].
pub const INDEX: &str = "index.json";

/// A summary of the checked vectors.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Summary {
    /// The spec version named by the index.
    pub spec: String,
    /// Number of suites.
    pub suites: usize,
    /// Number of cases across all suites.
    pub cases: usize,
}

fn read_json(path: &Path) -> Result<Value, String> {
    let text = fs::read_to_string(path).map_err(|e| format!("{}: {e}", path.display()))?;
    serde_json::from_str(&text).map_err(|e| format!("{}: invalid JSON: {e}", path.display()))
}

/// Returns the suite ids of the JSON files under `dir` (paths relative to
/// `dir`, without the `.json` extension, with `/` separators), except the
/// index.
fn suite_files(dir: &Path) -> Result<BTreeSet<String>, String> {
    let mut out = BTreeSet::new();
    let mut stack = vec![dir.to_path_buf()];
    while let Some(current) = stack.pop() {
        let entries = fs::read_dir(&current).map_err(|e| format!("{}: {e}", current.display()))?;
        for entry in entries {
            let path = entry.map_err(|e| e.to_string())?.path();
            if path.is_dir() {
                stack.push(path);
                continue;
            }
            let Ok(relative) = path.strip_prefix(dir) else {
                continue;
            };
            let relative = relative.to_string_lossy().replace('\\', "/");
            if relative == INDEX {
                continue;
            }
            match relative.strip_suffix(".json") {
                Some(id) => {
                    out.insert(id.to_string());
                }
                None => return Err(format!("{}: not a JSON file", path.display())),
            }
        }
    }
    Ok(out)
}

/// Returns the anchor a Markdown heading gets: lower case, letters, digits,
/// spaces, hyphens and underscores kept, spaces turned into hyphens.
pub fn anchor(heading: &str) -> String {
    heading
        .trim()
        .to_lowercase()
        .chars()
        .filter(|c| c.is_alphanumeric() || matches!(c, ' ' | '-' | '_'))
        .map(|c| if c == ' ' { '-' } else { c })
        .collect()
}

/// Returns the anchors of every ATX heading of a Markdown text, outside
/// code blocks fenced with backticks or tildes. A heading whose anchor
/// was already taken gets `-1`, `-2` and so on, as GitHub writes them.
pub fn anchors(markdown: &str) -> HashSet<String> {
    let mut out = HashSet::new();
    let mut fence: Option<&str> = None;
    for line in markdown.lines() {
        let trimmed = line.trim_start();
        let marker = ["```", "~~~"].into_iter().find(|m| trimmed.starts_with(m));
        match (fence, marker) {
            (None, Some(m)) => {
                fence = Some(m);
                continue;
            }
            (Some(open), Some(m)) if open == m => {
                fence = None;
                continue;
            }
            _ => {}
        }
        if fence.is_some() {
            continue;
        }
        let hashes = line.chars().take_while(|&c| c == '#').count();
        if (1..=6).contains(&hashes) && line[hashes..].starts_with(' ') {
            let base = anchor(&line[hashes..]);
            let mut name = base.clone();
            let mut n = 0;
            while out.contains(&name) {
                n += 1;
                name = format!("{base}-{n}");
            }
            out.insert(name);
        }
    }
    out
}

/// Returns the suites the `Vectors:` lines of the specification link to,
/// each with the spec file that holds the line.
fn vector_links(root: &Path) -> Result<Vec<(String, String)>, String> {
    let dir = root.join("spec");
    let entries = fs::read_dir(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    let mut files: Vec<PathBuf> = entries
        .filter_map(|e| e.ok().map(|e| e.path()))
        .filter(|p| p.extension().is_some_and(|e| e == "md"))
        .collect();
    files.sort();
    let mut out = Vec::new();
    for path in files {
        let text = fs::read_to_string(&path).map_err(|e| format!("{}: {e}", path.display()))?;
        let file = format!(
            "spec/{}",
            path.file_name().unwrap_or_default().to_string_lossy()
        );
        for line in text.lines() {
            let Some(rest) = line.strip_prefix("Vectors: [") else {
                continue;
            };
            let Some(id) = rest
                .split(']')
                .next()
                .and_then(|l| l.strip_prefix("conformance/"))
                .and_then(|l| l.strip_suffix(".json"))
            else {
                return Err(format!("{file}: malformed Vectors line {line:?}"));
            };
            out.push((id.to_string(), file.clone()));
        }
    }
    Ok(out)
}

fn check_spec_link(root: &Path, link: &str, here: &str) -> Result<(), String> {
    let (file, fragment) = link
        .split_once('#')
        .ok_or_else(|| format!("{here}: spec link {link:?} needs a #section"))?;
    if !file.starts_with("spec/") || !file.ends_with(".md") {
        return Err(format!(
            "{here}: spec link {link:?} must point to spec/*.md"
        ));
    }
    let path: PathBuf = root.join(file);
    let text = fs::read_to_string(&path)
        .map_err(|e| format!("{here}: spec link {link:?}: {}: {e}", path.display()))?;
    if !anchors(&text).contains(fragment) {
        return Err(format!(
            "{here}: spec link {link:?}: no such heading in {file}"
        ));
    }
    Ok(())
}

fn check_suite(root: &Path, id: &str, value: &Value) -> Result<usize, String> {
    let here = format!("{DIR}/{id}.json");
    let Value::Object(map) = value else {
        return Err(format!("{here}: must hold a JSON object"));
    };
    for key in map.keys() {
        if !matches!(
            key.as_str(),
            "suite" | "spec" | "description" | "tolerance" | "constants" | "cases"
        ) {
            return Err(format!("{here}: unexpected member {key:?}"));
        }
    }
    match map.get("suite") {
        Some(Value::String(s)) if s == id => {}
        _ => return Err(format!("{here}: \"suite\" must be {id:?}")),
    }
    match map.get("spec") {
        Some(Value::String(link)) => check_spec_link(root, link, &here)?,
        _ => {
            return Err(format!(
                "{here}: \"spec\" must be a link to spec/*.md#section"
            ));
        }
    }
    match map.get("description") {
        Some(Value::String(s)) if !s.trim().is_empty() => {}
        _ => {
            return Err(format!(
                "{here}: \"description\" must be a non-empty string"
            ));
        }
    }
    if let Some(t) = map.get("tolerance")
        && !t.as_f64().is_some_and(|t| t > 0.0)
    {
        return Err(format!("{here}: \"tolerance\" must be a positive number"));
    }
    if let Some(c) = map.get("constants")
        && !c.is_object()
    {
        return Err(format!("{here}: \"constants\" must be an object"));
    }
    let Some(Value::Array(cases)) = map.get("cases") else {
        return Err(format!("{here}: \"cases\" must be an array"));
    };
    if cases.is_empty() {
        return Err(format!("{here}: \"cases\" is empty"));
    }
    let mut seen = HashSet::new();
    for (i, case) in cases.iter().enumerate() {
        check_case(case, &format!("{here}: case {i}"), &mut seen)?;
    }
    Ok(cases.len())
}

fn check_case(case: &Value, here: &str, seen: &mut HashSet<String>) -> Result<(), String> {
    let Value::Object(map) = case else {
        return Err(format!("{here}: must be an object"));
    };
    for key in map.keys() {
        if !matches!(key.as_str(), "name" | "input" | "expected") {
            return Err(format!("{here}: unexpected member {key:?}"));
        }
    }
    if let Some(name) = map.get("name")
        && !name.as_str().is_some_and(|s| !s.trim().is_empty())
    {
        return Err(format!("{here}: \"name\" must be a non-empty string"));
    }
    let Some(input) = map.get("input").and_then(Value::as_object) else {
        return Err(format!("{here}: \"input\" must be an object"));
    };
    if !map.contains_key("expected") {
        return Err(format!("{here}: \"expected\" is missing"));
    }
    if !seen.insert(canonical(input)) {
        return Err(format!("{here}: the same input appears in another case"));
    }
    Ok(())
}

/// Returns a text form of `map` that does not depend on key order.
fn canonical(map: &Map<String, Value>) -> String {
    fn sorted(value: &Value) -> Value {
        match value {
            Value::Object(m) => {
                let mut keys: Vec<&String> = m.keys().collect();
                keys.sort();
                Value::Object(
                    keys.into_iter()
                        .map(|k| (k.clone(), sorted(&m[k])))
                        .collect(),
                )
            }
            Value::Array(a) => Value::Array(a.iter().map(sorted).collect()),
            other => other.clone(),
        }
    }
    sorted(&Value::Object(map.clone())).to_string()
}

/// Checks the index and every suite under `root/conformance`.
///
/// Returns a message naming the file and the problem when the index does
/// not list exactly the suite files present, or when a suite is not valid.
pub fn check(root: &Path) -> Result<Summary, String> {
    let dir = root.join(DIR);
    let index_path = dir.join(INDEX);
    let index = read_json(&index_path)?;
    let here = format!("{DIR}/{INDEX}");
    let Value::Object(index) = index else {
        return Err(format!("{here}: must hold a JSON object"));
    };
    for key in index.keys() {
        if !matches!(key.as_str(), "spec" | "source" | "suites") {
            return Err(format!("{here}: unexpected member {key:?}"));
        }
    }
    let spec = match index.get("spec") {
        Some(Value::String(s)) if is_version(s) => s.clone(),
        _ => {
            return Err(format!(
                "{here}: \"spec\" must be a MAJOR.MINOR.PATCH version"
            ));
        }
    };
    if !index.get("source").is_some_and(Value::is_object) {
        return Err(format!("{here}: \"source\" must be an object"));
    }
    let Some(Value::Array(listed)) = index.get("suites") else {
        return Err(format!("{here}: \"suites\" must be an array of suite ids"));
    };
    let mut listed_ids = BTreeSet::new();
    for item in listed {
        let Some(id) = item.as_str() else {
            return Err(format!("{here}: \"suites\" must hold strings"));
        };
        if !listed_ids.insert(id.to_string()) {
            return Err(format!("{here}: suite {id:?} listed twice"));
        }
    }
    let present = suite_files(&dir)?;
    if let Some(missing) = listed_ids.difference(&present).next() {
        return Err(format!(
            "{here}: lists {missing:?}, but {DIR}/{missing}.json does not exist"
        ));
    }
    if let Some(extra) = present.difference(&listed_ids).next() {
        return Err(format!("{DIR}/{extra}.json is not listed in {here}"));
    }
    let links = vector_links(root)?;
    let mut linked = BTreeSet::new();
    for (id, file) in &links {
        if !listed_ids.contains(id) {
            return Err(format!(
                "{file}: Vectors links {id:?}, which {here} does not list"
            ));
        }
        if !linked.insert(id.clone()) {
            return Err(format!(
                "{file}: suite {id:?} has more than one Vectors line"
            ));
        }
    }
    if let Some(unlinked) = listed_ids.difference(&linked).next() {
        return Err(format!("spec: no Vectors line links {unlinked:?}"));
    }
    let mut cases = 0;
    for id in &listed_ids {
        let value = read_json(&dir.join(format!("{id}.json")))?;
        cases += check_suite(root, id, &value)?;
        let spec_file = value
            .get("spec")
            .and_then(Value::as_str)
            .and_then(|l| l.split_once('#'))
            .map(|(f, _)| f);
        let link_file = links.iter().find(|(l, _)| l == id).map(|(_, f)| f.as_str());
        if spec_file != link_file {
            return Err(format!(
                "{DIR}/{id}.json: \"spec\" points to {spec_file:?}, but its Vectors line is in {link_file:?}"
            ));
        }
    }
    Ok(Summary {
        spec,
        suites: listed_ids.len(),
        cases,
    })
}

fn is_version(s: &str) -> bool {
    let parts: Vec<&str> = s.split('.').collect();
    parts.len() == 3
        && parts
            .iter()
            .all(|p| !p.is_empty() && p.chars().all(|c| c.is_ascii_digit()))
}
