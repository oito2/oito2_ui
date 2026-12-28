# Content

🌐 **Language:** English · [Português](../pt-br/content.md)

Interface text in OITO2 apps is short, direct and calm. The components ship their own texts, in English and Brazilian Portuguese, from the product's [text catalog](../../l10n/); an app writes the rest in the same voice.

## Voice

- **Short.** Labels are one to three words; messages one sentence. Cut "please", "successfully" and "simply".
- **Direct.** Address the user as "you" only when needed; say what happened and what to do next.
- **Calm.** No exclamation marks, no blame ("Invalid input" becomes "Enter a date such as 2026-12-31"), no jokes in errors. A generic text, such as "Invalid value" in the text catalog, is only the fallback of a field that can't say more.
- **Concrete.** Name the thing: "Delete 3 files?", not "Are you sure?".

## Style

| Element | Rule | Example |
|---|---|---|
| Buttons and menu items | A verb, sentence case | "Save", "Choose a file", "Move column right" |
| Titles and labels | Sentence case: only the first word and names capitalized | "Weekly schedule", "High contrast" |
| States | An adjective or past participle | "Offline", "Completed", "Weak" |
| Hints and placeholders | A fragment, no final period | "Search or run a command" |
| Messages and errors | A sentence, with a final period when it has more than one clause | "This field is required" |
| Confirmations | The action as the button, the consequence in the text | Text: "The 3 files will be deleted permanently." Button: "Delete" |
| Ellipsis | Only on an item that asks for more input before acting, or on a state in progress (see [Typographic characters](#typographic-characters)) | "Rename…" |

- Use the same word for the same thing everywhere (the catalog sets the words of the components).
- Write numbers as digits, with the units and formats below.

## Formats

Numbers, sizes and times are formatted by the SDKs with specified rules, so they read the same in every technology:

| What | Rule | Example (en) |
|---|---|---|
| Byte sizes | [Byte sizes](../../spec/format.md#byte-sizes) | 1.2 GB |
| Compact numbers | [Compact numbers](../../spec/format.md#compact-numbers) | 12.3K |
| Relative times | [Relative times](../../spec/format.md#relative-times) | 3 minutes ago |
| Numbers in a field | [Numbers in a field](../../spec/format.md#numbers-in-a-field) | 1,234.50 |
| Durations | [Durations](../../spec/format.md#durations) | 1:05 |
| Dates | [Date formats](../../spec/dates.md#date-formats) | 11/09/2026 |
| Times | [Time format](../../spec/dates.md#time-format), on the clock the system asks for | 9:30 PM |

## Languages

- The components speak **English** and **Brazilian Portuguese**; the app's locale picks the language, with a fallback to the same language in another region and then to English ([Locale fallback](../../spec/l10n.md#locale-fallback)).
- A label that the app passes to a component always wins over the catalog text.
- Write texts so they can grow: Portuguese is often 20 to 30 % longer than English, so don't size controls to the English text.
- Plurals and choices are part of the message (ICU), never built by joining pieces: "1 error in the form", "3 errors in the form".

## Typographic characters

Use the real characters, not their keyboard stand-ins:

| Character | Use | Not |
|---|---|---|
| … (ellipsis, U+2026) | A command that needs more input before it acts, such as "Open…", "Export…", "Rename…"; a state in progress, such as "Loading more…"; text cut short | `...` |
| “ ” and ‘ ’ (curly quotes) | Quoting names and words in messages; ’ as the apostrophe | `"` and `'` |
| – (en dash, U+2013) | Ranges. Without spaces between plain numbers and between times: "2020–2026", "pages 3–8", "9:00–10:30"; with spaces between two values that have their own format, such as dates or the ends of a slider: "11/09/2026 – 11/20/2026", "20% – 80%" | `-` |
| — (em dash, U+2014) | A break in a sentence, and between parts of a window title | `--` |
| × (U+00D7) | Dimensions and multiplication: "1280 × 800" | `x` |
| − (minus, U+2212) | Negative numbers in tables and charts | `-` |

- The ellipsis does not go on a command that acts at once, on a submenu item, or in a placeholder.
- In Portuguese, the same rules apply, with Brazilian conventions for quotes (“ ”) and decimal commas from the [formats](#formats).

## Truncation

- Text that doesn't fit is cut with an ellipsis, and the whole text is available in a tooltip or on focus.
- Cut file names and paths **in the middle**, so the end that tells them apart stays visible: "Annual report…final.pdf". Cut other text at the end.
- Labels, buttons and menu items MUST NOT be truncated at the default size and in either language; truncation is for content the app doesn't control, such as names and titles.

## Window titles

- A window that shows one document or item is titled with its name: "Annual report.pdf". A window of the whole app is titled with the app's name.
- When the title has more than one part, separate them with a spaced em dash, the most specific first: "Annual report.pdf — Editor".
- Never show the vendor, the version or a path in the title. Dialogs have no window title; their title is in the content.
- Set the title even when the window draws its own title bar: the system uses it in the task switcher and for assistive technologies.

## App name and description

The name and description show in app menus, launchers and stores. Write them so they read as one sentence: "*Name* is a *generic name* that helps you *description*."

| Field | Rule | Example |
|---|---|---|
| Name | The app's name only, without a descriptive word | "Lumen", not "Lumen Photo Editor" |
| Generic name | What kind of app it is, sentence case, without "app" or "program" | "Photo editor" |
| Description | What it helps to do: starts with a verb, sentence case, no final period, under about 60 characters | "Edit and organize your photos" |
| Keywords | Single words people search for, in each language the app supports | "photo; image; picture" |

## Changing the catalog

The component texts live in [`l10n/`](../../l10n/) and are generated into every token package. To add or change one, see [Changing a text](../../CONTRIBUTING.md#changing-a-text).
