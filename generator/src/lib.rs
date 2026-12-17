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
//! format under `tokens/`, and generates the token packages from them.

pub mod conformance;
pub mod dart;
pub mod dtcg;

use std::fs;
use std::path::{Path, PathBuf};

use dtcg::{TokenFile, TokenSet};

/// Folder of the DTCG source files, relative to the repository root.
pub const TOKENS_DIR: &str = "tokens";

/// Folder of the Dart package, relative to the repository root.
pub const DART_PACKAGE_DIR: &str = "packages/dart/oito2_ui_tokens";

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

/// Returns every generated file, as (path relative to the repository
/// root, content).
pub fn outputs(set: &TokenSet) -> Result<Vec<(PathBuf, String)>, String> {
    let dart = dart::generate(set).map_err(|e| e.to_string())?;
    Ok(dart
        .into_iter()
        .map(|(path, content)| (Path::new(DART_PACKAGE_DIR).join(path), content))
        .collect())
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
