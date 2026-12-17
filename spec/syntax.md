# Syntax highlighting

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

## Scope roles

Colors highlighted code with the syntax palette of the current color scheme. A highlighter splits code into runs of text, each tagged with a token scope in the highlight.js naming (such as `keyword`, `title.function` or `selector-tag`); this section maps every scope to one of the 11 palette roles, so that the same kind of token gets the same color in every SDK, whatever highlighter it uses.

Vectors: [conformance/syntax/scope-roles.json](../conformance/syntax/scope-roles.json)

**Input**

- `scope`: a highlight.js token scope.

**Output**

The palette role name, a string.

**Rules**

1. The palette MUST have these 11 roles, whose colors come from the syntax palette of the color scheme:

   | Role | Used for |
   |---|---|
   | `foreground` | Plain code text, and every scope without a role |
   | `comment` | Comments |
   | `keyword` | Keywords and control flow |
   | `string` | String literals |
   | `number` | Numeric literals |
   | `function` | Function and method names |
   | `type` | Type and class names |
   | `tag` | Markup tags |
   | `attribute` | Markup attributes, annotations and properties |
   | `constant` | Constants, booleans and enum values |
   | `invalid` | Invalid code and removed lines |

2. The scopes MUST map to roles by this table:

   | Scopes | Role |
   |---|---|
   | `comment`, `quote` | `comment` |
   | `keyword`, `doctag`, `template-tag`, `bullet` | `keyword` |
   | `string`, `regexp`, `regex`, `character`, `code`, `addition` | `string` |
   | `number` | `number` |
   | `title`, `title.function`, `title.function.invoke`, `function`, `function.dispatch` | `function` |
   | `type`, `built_in`, `title.class`, `title.class.inherited` | `type` |
   | `tag`, `name`, `selector-tag`, `section` | `tag` |
   | `attr`, `attribute`, `property`, `meta`, `selector-attr`, `selector-class`, `selector-id`, `selector-pseudo`, `template-variable`, `variable` | `attribute` |
   | `literal`, `symbol`, `char.escape`, `variable.constant`, `variable.language`, `link`, `label` | `constant` |
   | `deletion`, `delete` | `invalid` |

3. A scope MUST be looked up as a whole string, compared exactly. A compound scope (with dots) has a role only when it is listed itself, as `title.function` is: there is no fallback to a shorter prefix, so an unlisted compound scope such as `title.function.other` has no role, even though `title` has one.
4. A scope without a role, and text outside any token, MUST be drawn in the `foreground` color.
5. A run of text MUST take the role of the scope of the innermost token that directly holds it. The role of an enclosing token is not inherited: text directly inside an unlisted scope nested in a `string` token is drawn in `foreground`.
6. Text of the `comment` role MUST be italic. The scope `emphasis` MUST be italic and the scope `strong` bold (weight 700), both in the `foreground` color.
7. SDKs MUST highlight, by these names, the languages of `constants.languages`: `bash`, `c`, `cpp`, `csharp`, `css`, `dart`, `diff`, `dockerfile`, `gitignore`, `go`, `html`, `ini`, `java`, `javascript`, `json`, `kotlin`, `markdown`, `php`, `plaintext`, `python`, `rust`, `scss`, `shell`, `sql`, `swift`, `typescript`, `xml`, `yaml`. Language names MUST be matched in any letter case. Code in a language that is not registered MUST be shown unhighlighted, in the `foreground` color.
8. How code is split into tokens, and which scope each token gets, depends on the highlighter and its grammars and is not part of conformance: SDKs MAY use any highlighter (such as highlight.js grammars, syntect or shiki) as long as the scopes they produce, or translate to, are mapped by rules 2 to 5.

Reference implementation: oito2_ui_flutter, packages/oito2_ui_syntax/lib/src/highlighter_theme.dart, `Oito2HighlighterTheme.scopeRoles` and `Oito2HighlighterTheme.fromPalette` (languages in packages/oito2_ui_syntax/lib/src/highlighter.dart, `oito2DefaultLanguages`).
