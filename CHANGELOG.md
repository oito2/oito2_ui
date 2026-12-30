# Changelog

All notable changes to OITO2 UI (the design system: tokens, generator and token packages) are documented in this file. Each package also keeps its own changelog.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.10.0] - 2026-12-30

### Added

- Lists and collections in the specification (`spec/collections.md`): the order of the items of a list with groups (`collections/group-order`), how far Page Up and Page Down move (`collections/page-move`), what each click of a double click does, and how a list loads its items page by page, failures included.
- Forms in the specification (`spec/forms.md`, without vectors): when a field shows its error, where the focus goes after a submission with errors, and how several parts of an app with unsaved changes ask before the user leaves.
- Dragging a divider (`spec/layout.md`), with the `layout/divider-drag` suite: the divider of a paned view, of a splitter and of a table column follows the pointer, also after it reaches a limit.
- Tour card (`spec/widgets.md`), with the `widgets/tour-placement` suite: the card tries the four sides of its target, and is centered in the window without the arrow when it fits on none.
- Sideways scrolling (`spec/layout.md`): a strip that has reached its end leaves the vertical wheel to the page around it.
- Pagination: after a page is activated, the focus follows the button of that page.
- Adaptive components (`spec/adaptation.md`): the form a component takes for its width and the input (`adaptation/component-form`), the size of a sheet (`adaptation/sheet-size`), the largest widths of the panels over the page, and what each component does when its content does not fit. The sidebar becomes a drawer below 620 px and on touch.
- Reordering (`spec/collections.md`), with the `collections/reorder` suite: dragging and Alt with the arrow keys in lists and trees, and what is announced.
- Table columns (`spec/widgets.md`), with the `widgets/visible-columns` and `widgets/column-move` suites: hiding, moving, pinning and resetting the columns of a table.
- Error summary (`spec/forms.md`): the errors left in a form, each with a link to its field. The component catalog now lists it.
- Shortcuts: a key the focused widget handles does not reach the shortcuts, so Alt+Left and Alt+Right move a column or a tree item instead of going back and forward while one has the focus.
- Tokens for the widths of the components, in the `layout` group: `compactBreakpoint`, `drawerBreakpoint`, `drawerWidth`, `paginationCompactWidth`, `propertyListStackedWidth`, `commandSearchMinWidth`, `commandSearchMaxWidth`, `accountSwitcherCompactWidth`, `sheetWidth`, `sheetMaxWidth`, `sheetMinMargin`, `popoverMaxWidth`, `hoverCardMaxWidth`, `tourCardMaxWidth`, `toastMaxWidth`, `commandPaletteMaxWidth`, `shortcutsHelpMaxWidth` and `statusPageMaxWidth`.
- Tokens: `motion.delay.longPress` (500 ms) and `layout.columnResizeStep` (8 px), the distance the edge of a table column moves for each arrow key press.
- Text: `paste`, in English and Portuguese.

### Changed

- The specification describes the Flutter SDK 0.9.0, which implements spec 0.9, and lists its differences from spec 0.10.
- The component catalog links the new rules, and the guidelines say when the errors of a form show and what happens when saving fails.

### Fixed

- Matches in a text (`spec/search.md`): the text of rule 6 now says that a range takes the letters and combining marks around a match only when case and accents are ignored, as the `search/highlight` cases already expected.
- Guidelines: the action of a toast that repeats a failed action is "Retry", the word of the text catalog.
- The READMEs of the packages name the current version.

## [0.9.0] - 2026-12-28

### Added

- Dates and times in the specification (`spec/dates.md`), with the `dates/format-date`, `dates/parse-date`, `dates/format-time` and `dates/parse-time` suites: the compact, full and month and year formats, the 12-hour and 24-hour clocks, and how a date field and a time field read what the user types.
- Texts, in English and Portuguese, that the SDKs took from their toolkits: `back`, `search`, `clearText`, `copy`, `ok`, `cancel`, `previousPage`, `nextPage`, `previousMonth`, `nextMonth`, `today`, `enterDate`, `dateHint`, `invalidDate`, `dateOutOfRange`, `selectDate`, `enterTime`, `invalidTime`, `selectTime`, `timeAm` and `timePm`.
- Texts for dates: `monthName`, `weekdayName`, `weekdayShort`, `weekdayNarrow`, `monthYear` and `fullDate`, with the enums `Oito2Month` and `Oito2Weekday`.
- Shortcut dispatch: a command of an inner scope replaces the outer ones with its id, a disabled command lets its shortcut through, and the command palette lists the same commands the shortcuts run (rules 4 to 6 of `spec/shortcuts.md`), with cases in `shortcuts/dispatch`, whose commands gain an optional `enabled`.
- Search in the specification (`spec/search.md`), with the `search/fold`, `search/highlight` and `search/rank-commands` suites: texts compared without case and accents, the parts of a text that match, and which commands the command palette lists first.
- Rules, each with its suite, for behavior the SDKs already share: calendar week numbers (`dates/week-number`), stopwatch and countdown times (`format/duration`), the numbers a number field writes and reads (`format/number`, `format/parse-number`), hexadecimal colors (`color/format-hex`, `color/parse-hex`), the types a file upload accepts (`files/accept`), the items of a pagination (`widgets/pagination`) and the initials and color of an avatar (`widgets/avatar`).
- The `platform/system-settings` suite: the system settings composed from the environment, GSettings, configuration files and portal values of each Linux desktop, and from what the other platforms report.
- Tokens: `motion.delay.hoverCardOpen` (500 ms), `motion.delay.hoverCardClose` (300 ms), `motion.delay.toast` (4 s), `motion.delay.copied` (1.5 s) and `motion.delay.typeAhead` (600 ms).
- `format/bytes` cases that tell rounding the fraction part from rounding the whole value (1150 bytes read "1.1 kB"); the rule is unchanged.

### Changed

- Guidelines: what a menu button is, and when to use a split button or a popup menu button instead; the content page links the date and time formats.
- Guidelines: an en dash has spaces between two values that have their own format, such as dates or the ends of a slider, and none between plain numbers and between times; the motion and feedback pages give the waits of hover cards, toasts, copy buttons and searches by typing.
- System settings: a relative `XDG_CONFIG_HOME` should count as unset, files above 1 MiB as missing, and the portal may be read with one `ReadAll` call; the text scale is unknown where the platform has no such setting, and the COSMIC radius limits exclude 0.5 itself.
- The specification names the reference implementations of the focus rules and of the selection colors, and lists the differences of the Flutter SDK 0.8.1.

### Fixed

- The documentation of the `oito2_ui` crate no longer has broken links where a text names its arguments.

## [0.8.1] - 2026-12-26

### Added

- Texts: `labelledValue` ("{label}: {value}", a value read or shown with its name, such as a property list row or the password strength level), `valueRange` ("{start} – {end}", the two ends of a range slider) and `zoom` (the name of a zoom control), in English and Portuguese, with their `l10n/messages` cases. They replace texts the Flutter SDK built by hand; `labelledError` stays for errors.

### Changed

- Versioning policy: before 1.0.0, a patch release may also add texts that replace a text an SDK builds by hand, with their conformance cases, as long as no existing expected value changes.

## [0.8.0] - 2026-12-25

### Added

- Focus rules in the specification (`spec/focus.md`, without vectors): the keyboard modality (a navigation key turns the focus ring on, a pointer press turns it off, moving the pointer does not), text fields that show their focus border after a click, collection items (menu items, select and autocomplete options, command palette results, list, tree and virtual list items, table rows) that show the focus with the focus layer only and draw the ring only in high contrast, and controls and navigation items that keep the ring.
- Selection over any background (`spec/schemes.md`, Selection), with the `schemes/selection` suite: the selection, the selection with the keyboard focus (the focus layer composed over the quantized selection) and a text color for each, over the frame, the island, `colorScheme.surface`, `colorScheme.surfaceContainer` and the dialog of every base scheme and preset. A selected item also sets its label in the emphasis weight; a menu item has no selection color.
- Guidelines: item insets in dialogs and sheets (`spacing.md`, `s` radius) and in menus (`spacing.xs`, `s` radius), with the hover, focus and selection backgrounds clear of the surface edge.

### Changed

- Guidelines: accessibility and color describe when the focus ring shows, which items show only the focus layer, the selection of collections and the focus over the selection.

## [0.7.0] - 2026-12-22

### Added

- Visual identity: the README header (light and dark), the social preview, the OITO2 UI icon and the guide illustrations (layout, color, shape and spacing, typography, in English and Portuguese) in `docs/img/`. The illustrations replace the text diagram of the frame and islands layout. The `oito2_ui` crate shows the icon as its docs.rs logo and favicon.
- Color schemes: three `chrome` members, `selection` and `onSelection` (the selected item of a sidebar, navigation bar or rail, with its text at the text target, 7:1 in high contrast) and `islandOutline` (a 1 px island border in high contrast); rules 33 to 35 of `spec/schemes.md`, with the expected values in `schemes/base` and `schemes/presets`.
- Tokens: `layout.sidebarItemHeight` (36 px); the spacing guidelines name the sidebar as the exception to the control-height rows.
- Guidelines: the brand logo, wordmark and diagonal stripes only as images on brand screens (About, welcome, splash); status told apart by icon and word with the green, pink and orange accents; the neutrals named after the brand colors.

### Changed

- **Breaking:** the base syntax colors (`color.syntax.*`) use the brand palette: keywords purple `#6A3DF0`/`#A983FF`, strings green `#0FA358`/`#6ED66B`, numbers orange `#F2780F`/`#FFB547`, functions blue `#008CFF`, types cyan `#12C6EE`, constants pink `#EC2777`/`#FF73A6` (light/dark); comments, tags, attributes, invalid code and plain text keep their colors. The expected syntax colors of `schemes/base` change.
- The scale styles `titleLarge`, `titleMedium`, `bodyLarge`, `bodyMedium`, `bodySmall` and `labelSmall` take their size from `typography.fontSize.*` by reference; the values do not change.
- Version policy: before 1.0.0, a patch release MAY add a rule or conformance cases that fix a defect of the current minor, when no existing expected value changes.
- The README and the license section: the guide illustrations are CC BY-SA 4.0; the names and logos OITO2, OITO2 LABS and OITO2 UI are not licensed under either license.

### Fixed

- The `color.status.*.link` token and the color guidelines said links always take the info color; links follow the accent (`semantic.link`, as the specification already says), and the token is the link color where no accent applies.
- The description of `radius.*.full` named the search field, which takes the `s` radius; it names the command search button.

## [0.6.0] - 2026-12-21

### Added

- Tokens: the `layout` token group (navigation rail, sidebar and master-detail widths, the master-detail breakpoint and the pane resize step), the `opacity` group (disabled, state layers, scrim, inactive window), `size.iconSizeTouch`, `typography.codeLineHeight` and `motion.delay.tooltip`. The guidelines and `spec/layout.md` cite them; a new "States and opacity" section in the color guidelines.
- Text catalog: 14 texts for what the widgets wrote as fixed text: `jsonRoot`, `pageCounter`, `moreCountShort`, `labelledError`, `commandSearchLabel`, the color formats `colorFormatHex`, `colorFormatRgb`, `colorFormatHsl` and the one-letter channel labels `redShort`, `greenShort`, `blueShort`, `hueShort`, `saturationShort`, `lightnessShort`.
- Token files: `$deprecated` on a token or a group now marks the token as deprecated in every package (`@Deprecated` in Dart, `#[deprecated]` in Rust, `@deprecated` in the TypeScript declarations) and in the token reference.
- `oito2-ui-gen --check` also checks that the package versions equal the specification version, that `l10n/messages` has a case for every text in every locale, that every suite has exactly one `Vectors:` line in the specification, in the file its `spec` link points to, and that no generated file is left over.
- `Oito2StringsForwarder` in `oito2_ui_tokens`, generated with the text catalog: it forwards every text to another catalog. `strings` is now a reserved name for messages and placeholders.
- Shortcut dispatch rules in their own section of `spec/shortcuts.md`, with the new suite `shortcuts/dispatch`: a broken sequence starts over with the new chord, the innermost scope and then the first declared command win, and a repeating key triggers nothing.
- Conventions common to every rule in `spec/README.md`: binary64 numbers and rounding, 64-bit integers, white space, lower case and the Unicode version; and the source of each suite's vectors.
- Vectors for long passwords, for totals that reach a level limit and for `Σ` and `İ` (`password/strength`); for non-ASCII key names (`shortcuts/parse`); for digit keys (`shortcuts/event-key`); for large, tiny, tied, negative-zero and non-finite numbers and tag spellings (`format/compact-number`); for the 64-bit limits (`format/bytes`); for more locales (`widgets/week-schedule-day-order`); for negative numbers that round to zero (`widgets/sparkline`); and for ASCII-only case folding (`files/gitignore-match`).

### Changed

- Stability policy: adding a token, a text, a component, a rule, a suite or a case is a minor change before 1.0.0 too; a patch release only fixes.
- Clarified rules with no change to the vectors: the order of operations of the QR balance penalty; the bounds and the lookbehind of the password rules 12, 13 and 15; the key names of the shortcut syntax (ASCII letters only, `NumpadEnter` only in key events); the Material Color Utilities options of the tonal roles; locale tags and the words of a formatter; the grouping of byte sizes in other locales.

- Guidelines: the unsaved changes dialog orders its buttons Discard, Keep editing, Save, and a dialog with a destructive button opens with the focus on the safe choice; count badges and status badges are told apart, and a sidebar counter may show an uncapped total; the default shortcuts are reserved, and the SDK handles only the navigation keys itself; a shortcut that differs by platform is declared once per platform; the text-field rule for shortcuts and Esc; the search field takes the `s` radius, dialogs have no outline and MAY have no title bar, the field label gap follows the density; the 4 px grid applies to spacing and positions, with its exceptions listed; `controls.md` uses the catalog names, and the catalog lists 16 more components and links the rules of its components.
- Licenses: the specification (`spec/`) and the text catalog (`l10n/`) are CC BY-SA 4.0; the token files, the word lists and the conformance vectors are GPL-3.0-or-later.
- CI tests the Dart package with its oldest SDK and the Rust crate with its `rust-version`, and dry-runs both publishes; a release tag publishes only a commit on `main` on which CI passed.
- Generator: the names of messages, placeholders, enums, enum values and token groups are checked once against the reserved words of Dart, Rust and JavaScript and the names the packages already use; a negative duration and a negative exact value on a list plural are rejected. Template literals in the JavaScript texts escape every `$`, Dart strings escape control characters, and JSDoc comments escape `*/`; the generated files do not change.

### Changed in the rules (breaking)

- Password strength: only the first 128 characters are estimated (a longer password gets the level of its first 128); lower case is the simple mapping (`İ` becomes `i`), applied character by character to user inputs; a total no more than 10^-9 below a level limit reaches it. SDKs: cap the estimate and lowercase each character on its own.
- Keyboard shortcuts: in a text field, a first chord whose modifiers are Alt, or Control and Alt, with or without Shift, is not considered, unless its key is a function key; with Shift, a digit key is read as its digit (`Shift+1` on every layout); Meta is labelled `Win` on Windows. The `shortcuts/event-key` case for `!` on `Digit1` now expects `1`, and the two `windows` cases with Meta in `shortcuts/label` expect `Win`.
- `.gitignore` matching: `ignoreCase` folds ASCII letters only, as git does.
- Compact numbers: negative zero reads `0`; NaN, positive and negative infinity read `NaN`, `∞` and `-∞`; the rule covers absolute values below 10^18. Sparkline summaries: a number that rounds to zero reads `0`, without sign.
- Byte sizes: the input is a signed 64-bit integer whose absolute value is taken in binary64, so -2^63 reads `-9,223.4 PB`.
- Week schedule: a locale without week data takes Monday, the CLDR world default.

## [0.5.0] - 2026-12-18

### Added

- Guidelines in English (`docs/en/`) with a Brazilian Portuguese mirror (`docs/pt-br/`): principles; color, typography, shape, spacing and sizes, elevation and motion, and icons; the frame and islands layout, adaptation to pointer, touch and window width, accessibility and content; the component catalog with its status in each SDK; and names and versions, with the stability policy.
- Token reference, `docs/en/tokens.md`, generated by `oito2-ui-gen` from the token files and checked by `--check`.
- Layout rules in the specification (`spec/layout.md`), with conformance vectors: tap target size with touch input, navigation style by width and input, the master-detail breakpoint and the pane size limits (`layout/tap-target`, `layout/navigation-style`, `layout/master-detail`, `layout/pane-size`).
- Keyboard shortcut rules in the specification (`spec/shortcuts.md`), with conformance vectors: the shortcut syntax, matching with the platform's primary modifier, labels on each platform and the keys read from key events (`shortcuts/parse`, `shortcuts/match`, `shortcuts/label`, `shortcuts/event-key`).
- Guidelines for the user workflow (first launch, restoring state, undo instead of confirmation, saving, unsaved changes, closing, background work), feedback and dialogs (choosing a channel, dialog wording, button order and focus, notifications, badges) and choosing controls (which control for which choice, labels, disabled or hidden controls, menus and popovers, preferences).
- Guidelines for default keyboard shortcuts, typographic characters, truncation, window titles, and app names and descriptions.

### Changed

- The token files describe every token group, corner radius, spacing step and text style; the descriptions appear in the token reference and in the documentation comments of the three token packages.

## [0.4.0] - 2026-12-17

### Added

- Design tokens in the DTCG format (Design Tokens Format Module 2025.10) under `tokens/`: brand accents, neutral, status and base syntax colors for light and dark, corner radii per roundness, spacing per density, component sizes, typography and motion. The values are the ones the Flutter SDK 0.3 ships; motion is new.
- `oito2-ui-gen`, the token generator (Rust): validates the token files and writes the token packages; `--check` reports out-of-date generated files.
- `oito2_ui_tokens`, the tokens as pure Dart constants, with the texts (`Oito2Strings`) and the password word lists (`Oito2PasswordLists`), on pub.dev.
- Behavior specification (`spec/`) and conformance vectors (`conformance/`, spec 0.4.0): 31 suites taken from the Flutter SDK 0.3.1 — contrast, base schemes and theme presets, desktop environment and platform flags, fallback system settings, window button layouts and control style, byte sizes, compact numbers and relative times, password strength, QR codes, MIME icons, gitignore matching, syntax scope roles and widget rules. `oito2-ui-gen --check` validates them.
- Text catalog (`l10n/en.arb`, `l10n/pt-BR.arb`): the 207 texts of the widgets in English and Brazilian Portuguese, taken from the Flutter SDK 0.3.1, as ARB files with ICU messages, with the `l10n/messages` and `l10n/locale-fallback` suites and `spec/l10n.md`.
- Password word lists (`data/password/`): the 508 common passwords and 1341 common words of the password strength estimate.
- `oito2_ui`, the Rust crate, and `@oito2/ui`, the npm package (CSS custom properties and an ES module with TypeScript declarations), each with the tokens, the texts and the word lists, generated by `oito2-ui-gen`, on crates.io and npm.
- Release workflow: one annotated `vX.Y.Z` tag publishes the three packages through OIDC and creates the GitHub release.

[Unreleased]: https://github.com/oito2/oito2_ui/compare/v0.10.0...HEAD
[0.10.0]: https://github.com/oito2/oito2_ui/compare/v0.9.0...v0.10.0
[0.9.0]: https://github.com/oito2/oito2_ui/compare/v0.8.1...v0.9.0
[0.8.1]: https://github.com/oito2/oito2_ui/compare/v0.8.0...v0.8.1
[0.8.0]: https://github.com/oito2/oito2_ui/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/oito2/oito2_ui/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/oito2/oito2_ui/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/oito2/oito2_ui/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/oito2/oito2_ui/releases/tag/v0.4.0
