# Content

🌐 **Language:** English · [Português](../pt-br/content.md)

Interface text in OITO2 apps is short, direct and calm. The components ship their own texts, in English and Brazilian Portuguese, from the product's [text catalog](../../l10n/); an app writes the rest in the same voice.

## Voice

- **Short.** Labels are one to three words; messages one sentence. Cut "please", "successfully" and "simply".
- **Direct.** Address the user as "you" only when needed; say what happened and what to do next.
- **Calm.** No exclamation marks, no blame ("Invalid input" becomes "Enter a date such as 2026-12-31"), no jokes in errors.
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
| Ellipsis | Only on an item that asks for more input before acting | "Rename…" |

- Use the same word for the same thing everywhere (the catalog sets the words of the components).
- Write numbers as digits, with the units and formats below.

## Formats

Numbers, sizes and times are formatted by the SDKs with specified rules, so they read the same in every technology:

| What | Rule | Example (en) |
|---|---|---|
| Byte sizes | [Byte sizes](../../spec/format.md#byte-sizes) | 1.2 GB |
| Compact numbers | [Compact numbers](../../spec/format.md#compact-numbers) | 12K |
| Relative times | [Relative times](../../spec/format.md#relative-times) | 3 minutes ago |
| Dates and times | The locale's format, from the platform | |

## Languages

- The components speak **English** and **Brazilian Portuguese**; the app's locale picks the language, with a fallback to the same language in another region and then to English ([Locale fallback](../../spec/l10n.md#locale-fallback)).
- A label that the app passes to a component always wins over the catalog text.
- Write texts so they can grow: Portuguese is often 20 to 30 % longer than English, so don't size controls to the English text.
- Plurals and choices are part of the message (ICU), never built by joining pieces: "1 error in the form", "3 errors in the form".

## Changing the catalog

The component texts live in [`l10n/`](../../l10n/) and are generated into every token package. To add or change one, see [Changing a text](../../CONTRIBUTING.md#changing-a-text).
