# Names and versions

🌐 **Language:** English · [Português](../pt-br/names-and-versions.md)

## The product and its SDKs

**OITO2 UI** is the design system: these guidelines, the design tokens, the text catalog, the behavior specification and its conformance vectors. It lives in [`oito2/oito2_ui`](https://github.com/oito2/oito2_ui). Each SDK implements it for one technology:

| Repository | What it is |
|---|---|
| [`oito2/oito2_ui`](https://github.com/oito2/oito2_ui) | The product, and the token packages generated from it |
| [`oito2/oito2_ui_flutter`](https://github.com/oito2/oito2_ui_flutter) | OITO2 UI for Flutter |
| [`oito2/oito2_ui_platform`](https://github.com/oito2/oito2_ui_platform) | Rust: the pure core and the operating system integration (system settings, window) |
| [`oito2/oito2_ui_iced`](https://github.com/oito2/oito2_ui_iced) | OITO2 UI for Iced (Rust) |
| [`oito2/oito2_ui_svelte`](https://github.com/oito2/oito2_ui_svelte) | OITO2 UI for Svelte, with Tauri plugins |

## Package names

Names carry only technology names, never codenames. Each registry follows one rule:

- **pub.dev** has one dominant UI framework, so the Flutter SDK keeps the `oito2_ui` names, and the tokens take `oito2_ui_tokens`.
- **npm** and **crates.io** serve several frameworks, so the root name is the design system itself (the tokens), and every framework package carries the framework's name.

| Registry | Design system (tokens, texts, word lists) | SDK packages |
|---|---|---|
| pub.dev | [`oito2_ui_tokens`](https://pub.dev/packages/oito2_ui_tokens) | `oito2_ui`, `oito2_ui_window`, `oito2_ui_settings`, `oito2_ui_themes`, `oito2_ui_syntax`, `oito2_ui_code_editor`, `oito2_ui_extras`, `oito2_ui_files`, `oito2_ui_test_utils` (Flutter) |
| crates.io | [`oito2_ui`](https://crates.io/crates/oito2_ui) | `oito2_ui_core`, `oito2_ui_platform`; `oito2_ui_iced` and its companion crates `oito2_ui_iced_*` |
| npm | [`@oito2/ui`](https://www.npmjs.com/package/@oito2/ui) | `@oito2/ui-svelte` and its companion packages `@oito2/ui-svelte-*` |

The names of the Tauri plugins will be fixed with the Svelte SDK. Packages that are not published yet keep the names above when they are.

## Version numbers

- The **specification has its own version**, in [`conformance/index.json`](../../conformance/index.json). The current one is 0.10.
- The **token packages** (`oito2_ui_tokens`, `oito2_ui` crate, `@oito2/ui`) always carry the specification version: 0.10.x holds the tokens, texts and lists of spec 0.10. One tag of this repository publishes the three.
- **Until 1.0.0, an SDK's minor version is the minor version of the specification it implements**: Flutter 0.10.x, Iced 0.10.x and Svelte 0.10.x implement spec 0.10. Each SDK moves its patch version on its own, for its own fixes. An SDK released before this rule jumps, in its next release, to the minor version of the specification it implements: Flutter went from 0.3.1 to 0.8.1.
- **1.0.0 is a joint release**: the specification and the SDKs reach it together, when every SDK implements the whole specification.

An SDK states the specification version it implements in its README and runs the conformance vectors of that version, copied from the matching tag of this repository.

## Stability policy

### Before 1.0.0

- A **minor** release (0.4 → 0.5) adds tokens, texts, components, rules, conformance suites or cases, and MAY break compatibility: rename or remove a token, a text or a component, or change an expected value of the conformance vectors. Every breaking change is listed in the release's changelog, under its own heading, with what to do instead.
- A **patch** release (0.4.0 → 0.4.1) never breaks compatibility: it fixes a value or a behavior to match what the specification already says, or fixes the wording of a text. It MAY also add a rule, or conformance cases, that fix a defect of the current minor, and texts that replace a text an SDK builds by hand, with their conformance cases, as long as no existing expected value changes.
- **Fixes go to the latest minor only.** When 0.5 is out, 0.4 gets no more releases; update to the latest minor to get fixes, security fixes included.

### From 1.0.0

The product and every package follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html):

| Change | Version |
|---|---|
| Remove or rename a token, a text, a component or a public API; change a token's type; change an expected value of a conformance vector | Major |
| Add a token, a text, a component, a conformance suite or case; change a token's value as part of a design update | Minor |
| Fix a value or a behavior to match the specification; fix a text | Patch |

- **Deprecation first.** Nothing is removed in a major release without first being marked deprecated, with its replacement, for at least one minor release before. The changelog lists every deprecation.
- **Stable names.** Package names, token names and text keys don't change within a major version.
- **Supported versions.** Fixes, security fixes included, go to the latest minor of the latest major.

## Where changes are recorded

Every repository keeps a `CHANGELOG.md` in the [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format, and each package its own. The GitHub release of each version carries the same notes.
