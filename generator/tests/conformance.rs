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

//! Tests of the conformance vector checks.

use std::fs;
use std::path::{Path, PathBuf};

use oito2_ui_gen::conformance;

/// A temporary repository root, removed when dropped.
struct Root(PathBuf);

impl Root {
    fn new(name: &str) -> Self {
        let dir =
            std::env::temp_dir().join(format!("oito2-ui-gen-test-{name}-{}", std::process::id()));
        let _ = fs::remove_dir_all(&dir);
        fs::create_dir_all(dir.join("spec")).unwrap();
        fs::create_dir_all(dir.join("conformance/area")).unwrap();
        fs::write(
            dir.join("spec/area.md"),
            "# Area\n\n## Some rule\n\nVectors: [conformance/area/rule.json](../conformance/area/rule.json)\n\n```\n## Not a heading\n```\n",
        )
        .unwrap();
        Root(dir)
    }

    fn path(&self) -> &Path {
        &self.0
    }

    fn write(&self, relative: &str, text: &str) {
        fs::write(self.0.join(relative), text).unwrap();
    }
}

impl Drop for Root {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}

const INDEX: &str = r#"{"spec": "0.4.0", "source": {}, "suites": ["area/rule"]}"#;

fn suite(cases: &str) -> String {
    format!(
        r#"{{"suite": "area/rule", "spec": "spec/area.md#some-rule", "description": "A rule.", "cases": {cases}}}"#
    )
}

#[test]
fn repository_vectors_are_valid() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap();
    let summary = conformance::check(root).unwrap();
    assert!(summary.suites > 0 && summary.cases > 0);
}

#[test]
fn a_valid_suite_passes() {
    let root = Root::new("valid");
    root.write("conformance/index.json", INDEX);
    root.write(
        "conformance/area/rule.json",
        &suite(r#"[{"input": {"x": 1}, "expected": 2}, {"name": "zero", "input": {"x": 0}, "expected": null}]"#),
    );
    let summary = conformance::check(root.path()).unwrap();
    assert_eq!(
        (summary.spec.as_str(), summary.suites, summary.cases),
        ("0.4.0", 1, 2)
    );
}

#[test]
fn invalid_vectors_are_rejected() {
    let cases = [
        (INDEX, suite("[]"), "is empty"),
        (
            INDEX,
            suite(r#"[{"input": 1, "expected": 2}]"#),
            "\"input\" must be an object",
        ),
        (
            INDEX,
            suite(r#"[{"input": {}}]"#),
            "\"expected\" is missing",
        ),
        (
            INDEX,
            suite(r#"[{"input": {}, "expected": 1, "extra": 0}]"#),
            "unexpected member",
        ),
        (
            INDEX,
            suite(
                r#"[{"input": {"a": 1, "b": 2}, "expected": 1}, {"input": {"b": 2, "a": 1}, "expected": 1}]"#,
            ),
            "same input",
        ),
        (
            INDEX,
            suite(r#"[{"input": {}, "expected": 1}]"#).replace("#some-rule", "#missing"),
            "no such heading",
        ),
        (
            INDEX,
            suite(r#"[{"input": {}, "expected": 1}]"#).replace("#some-rule", "#not-a-heading"),
            "no such heading",
        ),
        (
            INDEX,
            suite(r#"[{"input": {}, "expected": 1}]"#).replace("\"area/rule\"", "\"area/other\""),
            "\"suite\" must be",
        ),
        (
            r#"{"spec": "0.4", "source": {}, "suites": ["area/rule"]}"#,
            suite(r#"[{"input": {}, "expected": 1}]"#),
            "MAJOR.MINOR.PATCH",
        ),
        (
            r#"{"spec": "0.4.0", "source": {}, "suites": []}"#,
            suite(r#"[{"input": {}, "expected": 1}]"#),
            "is not listed",
        ),
        (
            r#"{"spec": "0.4.0", "source": {}, "suites": ["area/rule", "area/gone"]}"#,
            suite(r#"[{"input": {}, "expected": 1}]"#),
            "does not exist",
        ),
        (
            INDEX,
            suite(r#"[{"input": {}, "expected": 1}]"#),
            "no Vectors line links",
        ),
    ];
    for (i, (index, text, expected)) in cases.into_iter().enumerate() {
        let root = Root::new(&format!("invalid-{i}"));
        if expected.contains("Vectors") {
            root.write("spec/area.md", "# Area\n\n## Some rule\n");
        }
        root.write("conformance/index.json", index);
        root.write("conformance/area/rule.json", &text);
        let error = conformance::check(root.path()).expect_err(&text);
        assert!(
            error.contains(expected),
            "case {i}: got {error:?}, expected {expected:?}"
        );
    }
}

#[test]
fn anchors_follow_markdown_headings() {
    assert_eq!(
        conformance::anchor(" Ensuring a contrast target "),
        "ensuring-a-contrast-target"
    );
    assert_eq!(
        conformance::anchor("GNOME button layout"),
        "gnome-button-layout"
    );
    assert_eq!(
        conformance::anchor("Foreground for a background (WCAG)"),
        "foreground-for-a-background-wcag"
    );
    let found = conformance::anchors(
        "# A\n\n## Rule\n\n## Rule\n\n~~~\n## Fenced\n```\n## Still fenced\n~~~\n\n## Rule\n",
    );
    for expected in ["a", "rule", "rule-1", "rule-2"] {
        assert!(found.contains(expected), "missing {expected}");
    }
    assert!(!found.contains("fenced") && !found.contains("still-fenced"));
}
