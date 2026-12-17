# Contributing to OITO2 UI

🌐 **Language:** English · [Português](docs/pt-br/contribuindo.md)

Thanks for considering a contribution. This document covers how to build and check the project, how to change a token, and what a pull request needs.

By participating in this project you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Before you start

For anything beyond a small fix (a new token group, a new token type, a change to the generated API, a new dependency), open an issue first to discuss it. Token values are shared by every OITO2 UI SDK, so a value change affects all of them.

## Development setup

Requirements:

- [rustup](https://rustup.rs/); the generator pins its Rust version in [`generator/rust-toolchain.toml`](generator/rust-toolchain.toml), and rustup installs it on first use.
- [Dart SDK](https://dart.dev/get-dart) 3.13 or later.

```bash
git clone https://github.com/oito2/oito2_ui
cd oito2_ui
```

Run the same checks CI runs before opening a pull request:

```bash
# Generator
cd generator
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo run --locked -- --check --root ..
cd ..

# Dart token package
cd packages/dart/oito2_ui_tokens
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs them on every push and pull request against `main`.

## Changing a token

1. Edit the DTCG files in [`tokens/`](tokens/) (format: [Design Tokens Format Module 2025.10](https://www.designtokens.org/tr/2025.10/format/)). They are the only source: never edit a generated file by hand.
2. Regenerate the packages from the repository root:

   ```bash
   cargo run --manifest-path generator/Cargo.toml
   ```

3. Commit the token files and the regenerated files together. CI fails when a generated file is out of date.

What the generator accepts:

| Type | Value |
|---|---|
| `color` | `colorSpace` `srgb`, three `components` from 0 to 1, optional `alpha`; `hex` (`#rrggbb`), when present, must match the components |
| `dimension` | `{ "value": <number>, "unit": "px" }` |
| `duration` | `{ "value": <number>, "unit": "ms" \| "s" }` |
| `cubicBezier` | `[x1, y1, x2, y2]`, x values from 0 to 1 |
| `fontFamily` | a name, or a list of names |
| `fontWeight` | a number from 1 to 1000, or a named weight such as `semi-bold` |
| `number` | any number |
| `typography` | `fontFamily` (a single name), `fontSize`, `fontWeight`, `letterSpacing`, `lineHeight` (a multiple of the font size) |

Every token has a `$type`, on itself or on a group above it. A value may be a reference to another token of the same type (`"{color.status.light.info}"`). Token and group names become Dart identifiers, so they use letters and digits and start with a letter. Each top-level group becomes one Dart class (`color` → `Oito2ColorTokens`), and the rest of the path becomes the constant name in lower camel case (`color.accent.blue` → `Oito2ColorTokens.accentBlue`).

## Changing a text

The texts live in [`l10n/`](l10n/): `en.arb` is the template, with each message's description and placeholders, and `pt-BR.arb` holds the translations (format in [`spec/l10n.md`](spec/l10n.md)). To add or change a text:

1. Edit the message in both files; a new message also needs its `@name` entry in `en.arb`, with a `description` and its `placeholders`.
2. Add or update its cases in `conformance/l10n/messages.json`, one per locale at least.
3. Regenerate the packages from the repository root with `cargo run --manifest-path generator/Cargo.toml`, then run the checks above.

The password word lists in [`data/password/`](data/password/) follow the same flow: one entry per line, sorted; the generator rejects repeated, unsorted or invalid entries.

## Changing a rule

The behavior rules live in [`spec/`](spec/), and their conformance vectors in [`conformance/`](conformance/) (format in [`spec/README.md`](spec/README.md)). A rule change updates both in the same pull request: the text of the rule and the cases that show it. Every suite is listed in `conformance/index.json`; `oito2-ui-gen --check` validates the suites and their links to the spec. A changed expected value is a behavior change for every SDK: say so in the pull request and in `CHANGELOG.md`.

## Source files

Every hand-written Rust and Dart file starts with the GPL-3.0 notice used in the existing files ("Copyright (C) 2026  OITO2"). Generated files carry a "generated, do not edit" line instead.

## Commit messages

Write a concise summary line explaining why the change was made; the diff already shows what changed. Keep related changes in a single commit.

## Documentation

Root documents (README, CONTRIBUTING, CODE_OF_CONDUCT) are in English at the root, with Portuguese mirrors in [`docs/pt-br/`](docs/pt-br/) (`leiame.md`, `contribuindo.md`, `codigo-de-conduta.md`); update both languages in the same pull request.

Add an entry under `[Unreleased]` in [`CHANGELOG.md`](CHANGELOG.md) for every user-facing change, and in the package's own `CHANGELOG.md` when a package changes. The changelogs follow [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and are kept in English only.

## Pull requests

- Describe what changed and why; link the issue it addresses.
- Keep the pull request scoped to one change.
- A maintainer reviews it and merges once CI is green.

## Releases

Nothing has been published yet. The packages will be published from GitHub Actions on a tag push, through OIDC (no registry tokens in the repository); release tags are protected by a ruleset that lets only repository admins create, move or delete them.

## Reporting bugs and security issues

Open a [GitHub issue](https://github.com/oito2/oito2_ui/issues) for bugs and feature requests. Report security vulnerabilities privately, never in an issue: use **Security → Report a vulnerability** on the repository page.

## License

By contributing, you agree that your code contributions are licensed under the [GNU General Public License v3.0](LICENSE), and your contributions to the guidelines under `docs/` under [CC BY-SA 4.0](docs/LICENSE).
