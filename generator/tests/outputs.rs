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

//! Tests of the Rust crate and npm package outputs.

use std::path::Path;

use oito2_ui_gen::arb::Catalog;
use oito2_ui_gen::model::{self, lower_camel, words};
use oito2_ui_gen::words::WordLists;

fn sources() -> oito2_ui_gen::Sources {
    oito2_ui_gen::load_sources(Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap()).unwrap()
}

fn file<'a>(files: &'a [(String, String)], path: &str) -> &'a str {
    &files
        .iter()
        .find(|(p, _)| p == path)
        .unwrap_or_else(|| panic!("no {path}"))
        .1
}

#[test]
fn names_split_into_words() {
    assert_eq!(
        words("surfaceContainerHigh"),
        ["surface", "container", "high"]
    );
    assert_eq!(words("roundM"), ["round", "m"]);
    assert_eq!(lower_camel(&words("on-surface")), "onSurface");
    assert_eq!(
        oito2_ui_gen::npm::property("color.neutral.light.onSurface"),
        "--oito2-color-neutral-light-on-surface"
    );
}

#[test]
fn repository_outputs_hold_each_kind_of_value() {
    let s = sources();
    let groups = model::groups(&s.tokens).unwrap();
    let rust = oito2_ui_gen::rust::generate(&groups, &s.catalog, &s.words).unwrap();
    let tokens = file(&rust, "src/tokens.rs");
    for expected in [
        "    pub const ACCENT_BLUE: Color = Color::from_argb(0xFF008CFF);",
        "    pub const STATUS_LIGHT_LINK: Color = STATUS_LIGHT_INFO;",
        "    pub const DURATION_FAST: Duration = Duration::from_millis(100);",
        "    pub const EASING_STANDARD: CubicBezier = CubicBezier::new(0.2, 0.0, 0.0, 1.0);",
        "        font_family: \"Inter\",",
    ] {
        assert!(tokens.contains(expected), "missing {expected:?}");
    }
    let l10n = file(&rust, "src/l10n.rs");
    assert!(l10n.contains(
        "            (Locale::PtBr, _, TimeUnit::Minute) => format!(\"há {count} minutos\"),"
    ));
    assert!(l10n.contains("            _ if language == \"pt\" => Self::PtBr,"));
    assert!(l10n.contains(
        "    /// Returns a time `count` `unit`s in the past, such as \"3 minutes ago\"."
    ));
    assert!(!l10n.contains("[count]"));
    assert!(l10n.contains("[`show_more`](Self::show_more)"));

    let npm = oito2_ui_gen::npm::generate(&groups, &s.catalog, &s.words).unwrap();
    let css = file(&npm, "tokens.css");
    for expected in [
        "  --oito2-color-accent-blue: #008cff;",
        "  --oito2-color-status-light-link: var(--oito2-color-status-light-info);",
        "  --oito2-motion-duration-fast: 100ms;",
        "  --oito2-motion-easing-standard: cubic-bezier(0.2, 0, 0, 1);",
        "  --oito2-typography-scale-body-medium: 400 14px/1.43 Inter;",
        "  --oito2-typography-font-family-fallback: Ubuntu, Cantarell, Roboto, \"Segoe UI\", \"SF Pro Text\", \"Noto Sans\";",
    ] {
        assert!(css.contains(expected), "missing {expected:?}");
    }
    let js = file(&npm, "l10n.js");
    assert!(js.contains("    if (count === 1 && unit === \"minute\") return \"há 1 minuto\";"));
    assert!(js.contains("  pageOf: (page, count) => `Page ${page} of ${count}`,"));
    assert!(file(&npm, "l10n.d.ts").contains("export type TimeUnit = \"second\" | \"minute\""));
}

#[test]
fn texts_escape_their_target_syntax() {
    let template = r#"{"@@locale": "en", "q": "A \"{x}\" `back` ${x} $'{'b'}' \\ end", "@q": {"description": "Quoting.", "placeholders": {"x": {"type": "String"}}}}"#;
    let catalog = Catalog::parse(&[("en.arb".to_string(), template.to_string())]).unwrap();
    let words = WordLists::parse("a\n", "abcd\n").unwrap();
    let s = sources();
    let groups = model::groups(&s.tokens).unwrap();
    let rust = oito2_ui_gen::rust::generate(&groups, &catalog, &words).unwrap();
    assert!(
        file(&rust, "src/l10n.rs")
            .contains(r#"Locale::En => format!("A \"{x}\" `back` ${x} ${{b}} \\ end"),"#)
    );
    let npm = oito2_ui_gen::npm::generate(&groups, &catalog, &words).unwrap();
    assert!(
        file(&npm, "l10n.js").contains(r#"  q: (x) => `A "${x}" \`back\` \$${x} \${b} \\ end`,"#)
    );
}

#[test]
fn token_reference_lists_every_token_with_its_names() {
    let s = sources();
    let groups = model::groups(&s.tokens).unwrap();
    let files = oito2_ui_gen::docs::generate(&groups);
    let reference = file(&files, "docs/en/tokens.md");
    let count: usize = groups.iter().map(|g| g.items.len()).sum();
    assert_eq!(reference.matches("\n| `").count(), count);
    for expected in [
        "| Rust, [`oito2_ui`](https://crates.io/crates/oito2_ui) | `tokens::color::ACCENT_BLUE` |",
        "| `color.status.light.link` | `{color.status.light.info}`: #006CC4 |",
        "| `motion.easing.standard` | cubic-bezier(0.2, 0, 0, 1) |",
        "Inter 400, 14 px, line height 1.43, letter spacing 0 px",
    ] {
        assert!(reference.contains(expected), "missing {expected:?}");
    }
}

/// A temporary folder, removed when dropped.
struct Temp(std::path::PathBuf);

impl Temp {
    fn new(name: &str) -> Self {
        let dir =
            std::env::temp_dir().join(format!("oito2-ui-gen-out-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        Temp(dir)
    }
}

impl Drop for Temp {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

#[test]
fn write_stale_and_orphans_follow_the_files_on_disk() {
    use std::path::PathBuf;
    let root = Temp::new("files");
    let outputs = vec![(
        PathBuf::from("docs/en/tokens.md"),
        "<!-- GENERATED by oito2-ui-gen -->\n".to_string(),
    )];
    assert_eq!(
        oito2_ui_gen::stale(&root.0, &outputs),
        [PathBuf::from("docs/en/tokens.md")]
    );
    let written = oito2_ui_gen::write(&root.0, &outputs).unwrap();
    assert_eq!(written.len(), 1);
    assert!(oito2_ui_gen::stale(&root.0, &outputs).is_empty());
    assert!(oito2_ui_gen::write(&root.0, &outputs).unwrap().is_empty());
    std::fs::write(
        root.0.join("docs/en/old.md"),
        "// GENERATED by oito2-ui-gen\n",
    )
    .unwrap();
    std::fs::write(root.0.join("docs/en/hand.md"), "# Written by hand\n").unwrap();
    assert_eq!(
        oito2_ui_gen::orphans(&root.0, &outputs),
        [PathBuf::from("docs/en/old.md")]
    );
}

#[test]
fn package_versions_must_follow_the_specification() {
    let repo = Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap();
    let index: serde_json::Value = serde_json::from_str(
        &std::fs::read_to_string(repo.join("conformance/index.json")).unwrap(),
    )
    .unwrap();
    let spec = index["spec"].as_str().unwrap();
    oito2_ui_gen::check_versions(repo, spec).unwrap();
    let error = oito2_ui_gen::check_versions(repo, "9.9.9").unwrap_err();
    assert!(
        error.contains("differs from the specification version 9.9.9"),
        "{error}"
    );
}

#[test]
fn every_text_has_a_vector_in_every_locale() {
    let repo = Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap();
    let s = sources();
    oito2_ui_gen::check_text_vectors(repo, &s.catalog).unwrap();
}
