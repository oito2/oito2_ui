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

//! Command-line entry point of `oito2-ui-gen`.

use std::path::PathBuf;
use std::process::ExitCode;

const USAGE: &str = "\
Usage: oito2-ui-gen [--check] [--root <dir>]

Reads the DTCG token files in <dir>/tokens, the text catalog in
<dir>/l10n and the word lists in <dir>/data, and writes the generated
token packages under <dir>/packages. Checks the conformance vectors in
<dir>/conformance, their links to <dir>/spec, the text vectors and
the package versions, and refuses generated files it no longer writes.

Options:
  --check       Write nothing; exit with status 1 when a generated file
                is missing or out of date.
  --root <dir>  Repository root (default: the current directory).
  -h, --help    Show this help.
  -V, --version Show the version.
";

fn main() -> ExitCode {
    let mut check = false;
    let mut root = PathBuf::from(".");
    let mut args = std::env::args().skip(1);
    while let Some(arg) = args.next() {
        match arg.as_str() {
            "--check" => check = true,
            "--root" => match args.next() {
                Some(dir) => root = PathBuf::from(dir),
                None => return usage_error("--root needs a directory"),
            },
            "-h" | "--help" => {
                print!("{USAGE}");
                return ExitCode::SUCCESS;
            }
            "-V" | "--version" => {
                println!("oito2-ui-gen {}", env!("CARGO_PKG_VERSION"));
                return ExitCode::SUCCESS;
            }
            other => return usage_error(&format!("unknown argument {other:?}")),
        }
    }

    let result = oito2_ui_gen::load_sources(&root).and_then(|s| oito2_ui_gen::outputs(&s));
    let outputs = match result {
        Ok(outputs) => outputs,
        Err(message) => {
            eprintln!("error: {message}");
            return ExitCode::FAILURE;
        }
    };
    let checked = oito2_ui_gen::conformance::check(&root).and_then(|summary| {
        oito2_ui_gen::check_versions(&root, &summary.spec)?;
        oito2_ui_gen::load_catalog(&root)
            .and_then(|c| oito2_ui_gen::check_text_vectors(&root, &c))?;
        Ok(summary)
    });
    match checked {
        Ok(summary) => println!(
            "conformance: spec {}, {} suites, {} cases",
            summary.spec, summary.suites, summary.cases
        ),
        Err(message) => {
            eprintln!("error: {message}");
            return ExitCode::FAILURE;
        }
    }

    let orphans = oito2_ui_gen::orphans(&root, &outputs);
    if !orphans.is_empty() {
        for path in &orphans {
            eprintln!("no longer generated: {}", path.display());
        }
        eprintln!("delete these files or generate them again");
        return ExitCode::FAILURE;
    }

    if check {
        let stale = oito2_ui_gen::stale(&root, &outputs);
        if stale.is_empty() {
            println!("{} generated files are up to date", outputs.len());
            return ExitCode::SUCCESS;
        }
        for path in &stale {
            eprintln!("out of date: {}", path.display());
        }
        eprintln!("run oito2-ui-gen to regenerate them");
        return ExitCode::FAILURE;
    }

    match oito2_ui_gen::write(&root, &outputs) {
        Ok(changed) => {
            for path in &changed {
                println!("wrote {}", path.display());
            }
            if changed.is_empty() {
                println!("{} generated files are up to date", outputs.len());
            }
            ExitCode::SUCCESS
        }
        Err(message) => {
            eprintln!("error: {message}");
            ExitCode::FAILURE
        }
    }
}

fn usage_error(message: &str) -> ExitCode {
    eprintln!("error: {message}\n\n{USAGE}");
    ExitCode::from(2)
}
