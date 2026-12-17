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

//! Reads the word lists of the password strength estimate under
//! `data/password/`: one entry per line, sorted, without repetitions.

/// Folder of the word lists, relative to the repository root.
pub const DIR: &str = "data/password";

/// File of the very common passwords.
pub const COMMON_PASSWORDS: &str = "common-passwords.txt";

/// File of the common words.
pub const COMMON_WORDS: &str = "common-words.txt";

/// The checked word lists.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct WordLists {
    /// Very common passwords: lowercase ASCII without spaces.
    pub common_passwords: Vec<String>,
    /// Common words: four or more letters from `a` to `z`.
    pub common_words: Vec<String>,
}

/// Reads the entries of a list file, checking that every line is a valid
/// word (`words`) or common password, and that the entries are sorted and
/// unique.
pub fn read_list(file: &str, text: &str, words: bool) -> Result<Vec<String>, String> {
    let Some(body) = text.strip_suffix('\n') else {
        return Err(format!("{file}: must end with a newline"));
    };
    let mut out: Vec<String> = Vec::new();
    for (i, line) in body.split('\n').enumerate() {
        let here = format!("{file}:{}", i + 1);
        let valid = if words {
            line.len() >= 4 && line.chars().all(|c| c.is_ascii_lowercase())
        } else {
            !line.is_empty()
                && line
                    .chars()
                    .all(|c| c.is_ascii_graphic() && !c.is_ascii_uppercase())
        };
        if !valid {
            return Err(format!(
                "{here}: {line:?} must be {}",
                if words {
                    "four or more letters from a to z"
                } else {
                    "lowercase ASCII without spaces"
                }
            ));
        }
        if let Some(last) = out.last()
            && last.as_str() >= line
        {
            return Err(format!(
                "{here}: {line:?} is repeated or out of order (the list is sorted)"
            ));
        }
        out.push(line.to_string());
    }
    Ok(out)
}

impl WordLists {
    /// Reads both lists from the texts of their files.
    pub fn parse(common_passwords: &str, common_words: &str) -> Result<WordLists, String> {
        Ok(WordLists {
            common_passwords: read_list(
                &format!("{DIR}/{COMMON_PASSWORDS}"),
                common_passwords,
                false,
            )?,
            common_words: read_list(&format!("{DIR}/{COMMON_WORDS}"), common_words, true)?,
        })
    }
}
