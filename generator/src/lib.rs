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

//! `oito2-ui-gen` reads the OITO2 UI design tokens, written in the DTCG
//! format under `tokens/`, the text catalog under `l10n/` and the word
//! lists under `data/`, and generates the token packages from them.

pub mod arb;
pub mod conformance;
pub mod dart;
pub mod dart_l10n;
pub mod docs;
pub mod dtcg;
pub mod icu;
pub mod model;
pub mod names;
pub mod npm;
pub mod rust;
pub mod words;

use std::fs;
use std::path::{Path, PathBuf};

use arb::Catalog;
use dtcg::{TokenFile, TokenSet};
use words::WordLists;

/// Folder of the DTCG source files, relative to the repository root.
pub const TOKENS_DIR: &str = "tokens";

/// Folder of the Dart package, relative to the repository root.
pub const DART_PACKAGE_DIR: &str = "packages/dart/oito2_ui_tokens";

/// Folder of the Rust crate, relative to the repository root.
pub const RUST_PACKAGE_DIR: &str = "packages/rust/oito2_ui";

/// Folder of the npm package, relative to the repository root.
pub const NPM_PACKAGE_DIR: &str = "packages/npm/ui";

/// Folder of the text catalog, relative to the repository root.
pub const L10N_DIR: &str = "l10n";

/// Extension of the DTCG source files.
const EXTENSION: &str = ".tokens.json";

/// Reads every `*.tokens.json` file of `root/tokens`, in name order, and
/// joins them into one checked token set.
///
/// Returns a message naming the file and the token when a file cannot be
/// read or is not valid.
pub fn load(root: &Path) -> Result<TokenSet, String> {
    let dir = root.join(TOKENS_DIR);
    let entries = fs::read_dir(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    let mut paths: Vec<PathBuf> = entries
        .filter_map(|e| e.ok().map(|e| e.path()))
        .filter(|p| p.to_str().is_some_and(|s| s.ends_with(EXTENSION)))
        .collect();
    paths.sort();
    if paths.is_empty() {
        return Err(format!("{}: no {EXTENSION} files", dir.display()));
    }
    let mut files = Vec::new();
    for path in paths {
        let text = fs::read_to_string(&path).map_err(|e| format!("{}: {e}", path.display()))?;
        let name = path
            .file_name()
            .map(|n| n.to_string_lossy().into_owned())
            .unwrap_or_default();
        files.push(TokenFile::parse(&name, &text).map_err(|e| format!("{name}: {e}"))?);
    }
    TokenSet::new(files).map_err(|e| e.to_string())
}

/// Everything the generator reads.
#[derive(Debug, Clone)]
pub struct Sources {
    /// The design tokens.
    pub tokens: TokenSet,
    /// The text catalog.
    pub catalog: Catalog,
    /// The word lists of the password strength estimate.
    pub words: WordLists,
}

/// Reads every `*.arb` file of `root/l10n`, in name order, into one checked
/// catalog.
pub fn load_catalog(root: &Path) -> Result<Catalog, String> {
    let dir = root.join(L10N_DIR);
    let entries = fs::read_dir(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    let mut paths: Vec<PathBuf> = entries
        .filter_map(|e| e.ok().map(|e| e.path()))
        .filter(|p| p.extension().is_some_and(|e| e == "arb"))
        .collect();
    paths.sort();
    let mut files = Vec::new();
    for path in paths {
        let text = fs::read_to_string(&path).map_err(|e| format!("{}: {e}", path.display()))?;
        let name = path
            .file_name()
            .map(|n| n.to_string_lossy().into_owned())
            .unwrap_or_default();
        files.push((name, text));
    }
    Catalog::parse(&files).map_err(|e| format!("{L10N_DIR}/{e}"))
}

/// Reads the word lists of `root/data/password`.
pub fn load_words(root: &Path) -> Result<WordLists, String> {
    let read = |file: &str| {
        let path = root.join(words::DIR).join(file);
        fs::read_to_string(&path).map_err(|e| format!("{}: {e}", path.display()))
    };
    WordLists::parse(&read(words::COMMON_PASSWORDS)?, &read(words::COMMON_WORDS)?)
}

/// Reads the tokens, the text catalog and the word lists under `root`.
pub fn load_sources(root: &Path) -> Result<Sources, String> {
    Ok(Sources {
        tokens: load(root)?,
        catalog: load_catalog(root)?,
        words: load_words(root)?,
    })
}

/// Returns every generated file, as (path relative to the repository
/// root, content).
pub fn outputs(sources: &Sources) -> Result<Vec<(PathBuf, String)>, String> {
    names::check_catalog(&sources.catalog)?;
    names::check_groups(&model::groups(&sources.tokens).map_err(|e| e.to_string())?)?;
    let mut dart = dart::generate(&sources.tokens).map_err(|e| e.to_string())?;
    dart.extend(dart_l10n::generate(&sources.catalog, &sources.words)?);
    let groups = model::groups(&sources.tokens).map_err(|e| e.to_string())?;
    let rust = rust::generate(&groups, &sources.catalog, &sources.words)?;
    let npm = npm::generate(&groups, &sources.catalog, &sources.words)?;
    let mut out: Vec<(PathBuf, String)> = docs::generate(&groups)
        .into_iter()
        .map(|(path, content)| (PathBuf::from(path), content))
        .collect();
    for (dir, files) in [
        (DART_PACKAGE_DIR, dart),
        (RUST_PACKAGE_DIR, rust),
        (NPM_PACKAGE_DIR, npm),
    ] {
        out.extend(
            files
                .into_iter()
                .map(|(path, content)| (Path::new(dir).join(path), content)),
        );
    }
    Ok(out)
}

/// Returns the generated files under `root` whose content differs from
/// `outputs` (or that are missing).
pub fn stale(root: &Path, outputs: &[(PathBuf, String)]) -> Vec<PathBuf> {
    outputs
        .iter()
        .filter(|(path, content)| {
            fs::read_to_string(root.join(path)).ok().as_ref() != Some(content)
        })
        .map(|(path, _)| path.clone())
        .collect()
}

/// Writes `outputs` under `root`, creating folders as needed, and returns
/// the files that changed.
pub fn write(root: &Path, outputs: &[(PathBuf, String)]) -> Result<Vec<PathBuf>, String> {
    let changed = stale(root, outputs);
    for (path, content) in outputs {
        if !changed.contains(path) {
            continue;
        }
        let full = root.join(path);
        if let Some(parent) = full.parent() {
            fs::create_dir_all(parent).map_err(|e| format!("{}: {e}", parent.display()))?;
        }
        fs::write(&full, content).map_err(|e| format!("{}: {e}", full.display()))?;
    }
    Ok(changed)
}

/// The marker every generated file carries.
const GENERATED: &str = "GENERATED by oito2-ui-gen";

/// The manifests whose version MUST equal the specification version, as
/// (path relative to the repository root, line prefix before the version).
const VERSIONED: &[(&str, &str)] = &[
    ("generator/Cargo.toml", "version = \""),
    ("packages/rust/oito2_ui/Cargo.toml", "version = \""),
    ("packages/dart/oito2_ui_tokens/pubspec.yaml", "version: "),
    ("packages/npm/ui/package.json", "  \"version\": \""),
];

/// Checks that the generator and every token package carry the version
/// `spec`, read from the first line of each manifest that starts with its
/// prefix.
pub fn check_versions(root: &Path, spec: &str) -> Result<(), String> {
    for (file, prefix) in VERSIONED {
        let path = root.join(file);
        let text = fs::read_to_string(&path).map_err(|e| format!("{}: {e}", path.display()))?;
        let version = text
            .lines()
            .find_map(|l| l.strip_prefix(prefix))
            .map(|v| v.trim_end_matches([',', '"']).trim())
            .ok_or_else(|| format!("{file}: no version"))?;
        if version != spec {
            return Err(format!(
                "{file}: version {version} differs from the specification version {spec}"
            ));
        }
    }
    Ok(())
}

/// Checks that the `l10n/messages` suite has a case for every message of
/// the catalog in every locale.
pub fn check_text_vectors(root: &Path, catalog: &Catalog) -> Result<(), String> {
    let path = root.join("conformance/l10n/messages.json");
    let text = fs::read_to_string(&path).map_err(|e| format!("{}: {e}", path.display()))?;
    let suite: serde_json::Value =
        serde_json::from_str(&text).map_err(|e| format!("{}: {e}", path.display()))?;
    let mut covered = std::collections::BTreeSet::new();
    for case in suite["cases"].as_array().into_iter().flatten() {
        let input = &case["input"];
        if let (Some(locale), Some(message)) = (input["locale"].as_str(), input["message"].as_str())
        {
            covered.insert((locale.to_string(), message.to_string()));
        }
    }
    for locale in &catalog.locales {
        for message in &catalog.messages {
            if !covered.contains(&(locale.clone(), message.name.clone())) {
                return Err(format!(
                    "conformance/l10n/messages.json: no case for {:?} in {locale}",
                    message.name
                ));
            }
        }
    }
    Ok(())
}

/// Returns the files under the package folders and `docs/` that carry the
/// generated-file notice but that `outputs` no longer holds.
pub fn orphans(root: &Path, outputs: &[(PathBuf, String)]) -> Vec<PathBuf> {
    fn walk(root: &Path, dir: &Path, out: &mut Vec<PathBuf>) {
        let Ok(entries) = fs::read_dir(root.join(dir)) else {
            return;
        };
        for entry in entries.flatten() {
            let name = entry.file_name();
            let rel = dir.join(&name);
            let skip = name.to_string_lossy().starts_with('.')
                || matches!(name.to_str(), Some("node_modules" | "target" | "build"));
            match entry.file_type() {
                Ok(t) if t.is_dir() && !skip => walk(root, &rel, out),
                Ok(t) if t.is_file() => {
                    let small = entry.metadata().is_ok_and(|m| m.len() < 4 << 20);
                    if small
                        && fs::read_to_string(entry.path()).is_ok_and(|t| t.contains(GENERATED))
                    {
                        out.push(rel);
                    }
                }
                _ => {}
            }
        }
    }
    let mut found = Vec::new();
    for dir in [DART_PACKAGE_DIR, RUST_PACKAGE_DIR, NPM_PACKAGE_DIR, "docs"] {
        walk(root, Path::new(dir), &mut found);
    }
    found.sort();
    found
        .into_iter()
        .filter(|p| !outputs.iter().any(|(o, _)| o == p))
        .collect()
}
