# Search

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

How the components that search (the command palette, autocomplete, selects, lists and trees, highlighted text) compare what the user types with their items. A search ignores case and accents: "acao" finds "Ação".

## Folded text

Two texts are compared by their folded forms.

Vectors: [conformance/search/fold.json](../conformance/search/fold.json)

**Input**

- `text`: the text.

**Output**

- `expected`: the folded text.

**Rules**

1. Each character MUST be replaced by its lower case, as defined in the [conventions](README.md#conventions).
2. The combining marks from U+0300 to U+036F MUST then be removed.
3. The letters of this table MUST then be replaced:

   | Letters | Replacement |
   |---|---|
   | à á â ã ä å ā ă ą | `a` |
   | ç ć č | `c` |
   | ď đ | `d` |
   | è é ê ë ē ę ě | `e` |
   | ğ | `g` |
   | ì í î ï ī ı | `i` |
   | ĺ ľ ł | `l` |
   | ñ ń ň | `n` |
   | ò ó ô õ ö ø ō ő | `o` |
   | ŕ ř | `r` |
   | ś š ş ș | `s` |
   | ť ţ ț | `t` |
   | ù ú û ü ū ů ű | `u` |
   | ý ÿ | `y` |
   | ź ż ž | `z` |
   | ß | `ss` |
   | æ | `ae` |
   | œ | `oe` |

4. Every other character MUST stay as it is, white space included. Letters of other alphabets and accented letters outside the table keep their accents, unless the accents are combining marks.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/collections/text_folding.dart`, `foldText`

## Matches in a text

The parts of a text that match a search, which highlighted text emphasizes.

Vectors: [conformance/search/highlight.json](../conformance/search/highlight.json)

**Input**

- `text`: the text searched.
- `query`: the search.
- `queries`: more searches, matched along with `query`.
- `splitWords`: whether each word of a search matches on its own; true by default.
- `ignoreCase`: whether case and accents are ignored; true by default.
- `wholeWords`: whether a term matches only whole words; false by default.
- `matchAll`: whether every match counts, or only the first of each term; true by default.

**Output**

- `expected`: the ranges of `text`, in order, each `[start, end]` with the end left out. Positions count Unicode code points from 0; an SDK whose strings count other units converts them.

**Rules**

1. With `ignoreCase`, the text and the searches MUST be compared by their [folded forms](#folded-text); without it, as they are.
2. With `splitWords`, the terms MUST be the words of each search, separated by white space; without it, each search, trimmed, is one term. Empty terms match nothing.
3. Every position where a term occurs is a match, matches that overlap included: "ana" matches "banana" twice.
4. With `wholeWords`, a match counts only when the characters right before and right after it are not letters or numbers (Unicode general categories `L` and `N`) or `_`.
5. Without `matchAll`, only the first match of each term that passes rule 4 counts.
6. With `ignoreCase`, a range MUST cover whole characters of `text`: a match that takes only one of the letters a character folds into covers that character ("stras" covers "Straß" in "Straße"), and combining marks that follow a matched character belong to it. Without `ignoreCase`, a range covers exactly the code points that match, so a combining mark counts only when the search has it.
7. Ranges that overlap or touch MUST be merged into one.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/widgets/highlighted_text.dart`, `Oito2HighlightedText.matches`

## Command search

The commands the command palette lists for a search, and their order.

Vectors: [conformance/search/rank-commands.json](../conformance/search/rank-commands.json)

**Input**

- `commands`: the commands the palette offers ([Shortcut dispatch](shortcuts.md#shortcut-dispatch) rule 6), in order, each with an `id`, a `label`, a `description` and a `group`, both of which may be null, and a list of `keywords`.
- `query`: the text of the search field.

**Output**

- `expected`: the ids of the commands found, best match first.

**Rules**

1. The words of the search are those of its [folded form](#folded-text), separated by white space. The texts of a command are compared folded too.
2. A command is found when each word occurs in its label, description, group or one of its keywords; the words MAY occur in different texts.
3. The commands found MUST be in this order: first those whose label starts with the first word of the search, then those whose label holds every word, then the rest.
4. Commands of the same rank keep the order they were given in. A search without words finds every command, in that order.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui/lib/src/shortcuts/command_palette.dart`, `showOito2CommandPalette`
