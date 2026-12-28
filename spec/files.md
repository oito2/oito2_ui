# Files

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

## MIME type icons

Picks the icon of a file from its MIME type, as a freedesktop icon name such as `x-office-document` or `image-x-generic`, so that a file list shows the same icon in every SDK. The names are those of the freedesktop Icon Naming Specification, plus `application-x-generic`, `package-x-generic`, `text-x-script`, `text-x-generic-template` and the `x-office-*-template` names that icon themes widely share.

Vectors: [conformance/files/mime-icon.json](../conformance/files/mime-icon.json)

**Input**

- `mimeType`: the MIME type, a string that may hold parameters, surrounding spaces and any letter case, or be empty or malformed.

**Output**

The icon name, a string.

**Rules**

1. The MIME type MUST be normalized: keep the text before the first `;` (parameters are dropped), remove leading and trailing whitespace, and lowercase it. So `Text/HTML; charset=utf-8` becomes `text/html`.
2. The **type** is the text before the first `/` and the **subtype** the text after it; without a `/`, the type is the whole text and the subtype is empty. The **bare subtype** is the subtype without a leading `x-`. The type is a **template** when the subtype contains `template`.
3. The first of the following steps that applies decides the icon.
4. An exact type of this table MUST give its icon:

   | MIME type | Icon |
   |---|---|
   | `inode/directory`, `inode/mount-point` | `folder` |
   | `text/html`, `application/xhtml+xml` | `text-html` |
   | `application/pdf`, `application/rtf`, `text/rtf`, `application/msword`, `application/epub+zip` | `x-office-document` |
   | `text/csv`, `text/tab-separated-values` | `x-office-spreadsheet` |
   | `text/calendar`, `application/ics` | `x-office-calendar` |
   | `text/vcard`, `text/x-vcard`, `text/directory` | `x-office-address-book` |
   | `image/vnd.dxf` | `x-office-drawing` |
   | `application/json`, `application/xml`, `application/yaml`, `application/toml`, `application/sql` | `text-x-generic` |
   | `application/zip`, `application/gzip`, `application/vnd.rar`, `application/java-archive`, `application/vnd.debian.binary-package`, `application/vnd.android.package-archive`, `application/vnd.flatpak`, `application/vnd.snap`, `application/zstd` | `package-x-generic` |
   | `application/vnd.ms-fontobject` | `font-x-generic` |
   | `application/vnd.microsoft.portable-executable`, `application/vnd.appimage` | `application-x-executable` |

5. Office formats MUST be recognized by the subtype, whatever the type, checked in this order; a template gives the `-template` icon:

   | Subtype test | Icon | Template icon |
   |---|---|---|
   | contains `spreadsheet` or `ms-excel`, or starts with `vnd.sun.xml.calc` | `x-office-spreadsheet` | `x-office-spreadsheet-template` |
   | contains `presentation` or `ms-powerpoint`, or starts with `vnd.sun.xml.impress` | `x-office-presentation` | `x-office-presentation-template` |
   | contains `wordprocessing`, `opendocument.text` or `ms-word`, or starts with `vnd.sun.xml.writer` | `x-office-document` | `x-office-document-template` |
   | contains `opendocument.graphics` or `visio`, or starts with `vnd.sun.xml.draw` | `x-office-drawing` | `x-office-drawing-template` |

6. For the types `application` and `text`: a bare subtype in the script set MUST give `text-x-script`; otherwise a subtype ending with `+json` or `+xml` MUST give `text-x-generic`. The script set is `awk`, `bat`, `csh`, `ecmascript`, `fish`, `javascript`, `ksh`, `lua`, `perl`, `php`, `powershell`, `python`, `python3`, `r`, `ruby`, `sh`, `shellscript`, `tcl`, `zsh`.
7. For the type `application`: a bare subtype in the archive set MUST give `package-x-generic`; otherwise one in the executable set MUST give `application-x-executable`; otherwise a bare subtype starting with `font-` MUST give `font-x-generic`.
   - Archive set: `7z-compressed`, `ace-compressed`, `archive`, `arj`, `bzip`, `bzip2`, `bzip-compressed-tar`, `bzip2-compressed-tar`, `compress`, `compressed-tar`, `cpio`, `gtar`, `gzip`, `lha`, `lz4`, `lzip`, `lzma`, `lzma-compressed-tar`, `rar`, `rar-compressed`, `redhat-package-manager`, `rpm`, `stuffit`, `tar`, `tarz`, `xz`, `xz-compressed-tar`, `zip`, `zip-compressed`, `zstd-compressed-tar`.
   - Executable set: `dosexec`, `elf`, `executable`, `mach-binary`, `ms-dos-executable`, `msdownload`, `msi`, `pie-executable`, `sharedlib`.
8. Otherwise the type MUST give its generic icon:

   | Type | Icon |
   |---|---|
   | `audio` | `audio-x-generic` |
   | `font` | `font-x-generic` |
   | `image` | `image-x-generic` |
   | `text` | `text-x-generic`, or `text-x-generic-template` for a template |
   | `video` | `video-x-generic` |
   | anything else, an empty or malformed type included | `application-x-generic` |

9. Examples that MUST hold: `application/octet-stream`, `inode/symlink`, `model/gltf+json` and an empty string give `application-x-generic`; `text/x-shellscript` gives `text-x-script`; `audio/x-template` gives `audio-x-generic` (only text types have a generic template icon).

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/icons/freedesktop_icons.dart, `Oito2FreedesktopIcons.forMimeType`.

## Trailing spaces

Removes the trailing spaces of a gitignore line, keeping a space escaped with a backslash, as the git gitignore format does. It is the first step of reading every rule (see [Gitignore matching](#gitignore-matching)).

Vectors: [conformance/files/gitignore-trim.json](../conformance/files/gitignore-trim.json)

**Input**

- `line`: one line of a gitignore text, without its line feed.

**Output**

The line without its trailing spaces, a string.

**Rules**

1. A single carriage return (U+000D) at the end of the line MUST be removed first.
2. Then, while the line ends with a space (U+0020): count the backslashes right before that space. When the count is odd, the space is escaped and the removal MUST stop; otherwise the space MUST be removed and the check repeats.
3. Only spaces are removed: a trailing tab or other whitespace MUST be kept. Leading spaces MUST be kept.
4. The backslashes themselves are kept; escapes are interpreted later, by the pattern. So `escaped\ ` and `escaped\  ` both give `escaped\ `, `double\\ ` gives `double\\`, `triple\\\ ` is kept whole, `crlf \r` gives `crlf`, and a line of spaces gives an empty string.

Reference implementation: oito2_ui_flutter, packages/oito2_ui_syntax/lib/src/gitignore_matcher.dart, `Oito2GitignoreRule.trimTrailingSpaces`.

## Gitignore matching

Reads the rules of a gitignore text and tells, for a path relative to the gitignore file's directory, which rule decides it and whether it is ignored, following the git gitignore format.

Vectors: [conformance/files/gitignore-match.json](../conformance/files/gitignore-match.json)

**Input**

- `text`: the gitignore text.
- `ignoreCase`: whether letters match in any case, as with git's `core.ignoreCase`.
- `paths`: the paths asked about, each with `path` (slash-separated, relative to the gitignore file's directory) and `isDirectory`.

**Output**

- `rules`: the rules read from the text, in order, each with:
  - `line`: the line of the rule, counted from 1;
  - `pattern`: the line as written, after [trailing spaces](#trailing-spaces) are removed;
  - `negated`: whether the rule starts with `!`;
  - `directoryOnly`: whether the rule ends with `/`;
  - `anchored`: whether the rule is relative to the gitignore file's directory;
  - `isValid`: whether the pattern is well formed.
- `paths`: one result per path asked about, in order, each with:
  - `path`: the path as asked;
  - `isIgnored`: whether the path is ignored;
  - `match`: the deciding rule, or `null` when no rule matches, with `line`, `pattern` and `negated` of that rule and `path`, the path the rule matched (see rule 25).

Strings are compared as sequences of UTF-16 code units throughout this section: "a character" of a pattern or a path is one UTF-16 code unit.

**Rules**

Reading the text:

1. The text MUST be split into lines at every line feed (U+000A); line numbers count every line from 1, blank lines and comments included. A byte order mark (U+FEFF) at the start of the first line MUST be removed.
2. Each line MUST have its trailing spaces removed by the rules of [Trailing spaces](#trailing-spaces); the result is the rule's `pattern`.
3. An empty result, or one that starts with `#`, MUST produce no rule (blank line or comment). A line that starts with spaces before `#` is not a comment.
4. A rule starting with `!` is `negated`; the `!` is removed before the next steps. A backslash before `#` or `!` makes them literal (rule 12), so `\#hash` matches `#hash` and `\!bang` matches `!bang`.
5. A rule then ending with `/` is `directoryOnly`; that one `/` is removed.
6. The rule is `anchored` when what is left contains a `/` (at its start or in its middle). Then a single leading `/` is removed.
7. When nothing is left (as for the rules `/` and `!`), the rule is invalid. Otherwise what is left is compiled as a pattern (rules 9 to 17); a malformed pattern makes the rule invalid. An invalid rule keeps its place and its fields but matches nothing.
8. A rule that is not anchored matches a name at any depth: its compiled pattern MUST be preceded by a "zero or more directories" token (rule 10).

Pattern syntax:

9. `*` matches any run of characters other than `/`, the empty run included.
10. A run of exactly two asterisks that starts the pattern or follows a `/`, and ends the pattern or precedes a `/`, is special: `**` followed by `/` matches zero or more whole directories, each ending with `/` (the `/` after `**` is part of it), and a trailing `**` (after a `/`) matches everything that is left, slashes included. Any other run of asterisks (one, three or more, or two not set off by slashes) acts as a single `*`. So `abc/**` matches `abc/file` and `abc/sub/file` but not `abc`; `a/**/b` matches `a/b`, `a/x/b` and `a/x/y/b`; `x**y` matches `xay` but not `xa/by`.
11. `?` matches any one character other than `/`.
12. A backslash makes the next character literal, whatever it is. A backslash at the end of the pattern makes the rule invalid (`end\`).
13. `[` opens a bracket expression that matches one character, never `/`:
    - A `!` or `^` right after `[` negates it.
    - A `]` right after `[` (or after the negation) is a literal `]`; a later `]` closes the expression.
    - `[:name:]` adds a POSIX class: `alnum` (`a-zA-Z0-9`), `alpha` (`a-zA-Z`), `blank` (space, tab), `cntrl` (U+0000–U+001F, U+007F), `digit` (`0-9`), `graph` (U+0021–U+007E), `lower` (`a-z`), `print` (U+0020–U+007E), `punct` (`!`–`/`, `:`–`@`, `[`–`` ` ``, `{`–`~`), `space` (space, tab, line feed, carriage return, form feed, vertical tab), `upper` (`A-Z`), `xdigit` (`0-9a-fA-F`). An unknown name, or a `[:` without a later `:]`, makes the rule invalid.
    - A backslash makes the next character literal; a backslash at the end of the pattern makes the rule invalid.
    - A character followed by `-` and then by a character other than `]` forms a range from the first to the second, inclusive, by code unit value; the second may be escaped with a backslash. A range whose end is below its start adds nothing (`r[z-a]` matches nothing). A `-` before the closing `]`, or at the start, is literal (`[a-]` matches `a` or `-`).
    - Any other character is added literally.
    - An expression without a closing `]` makes the rule invalid (`[unclosed`).
    - A non-negated expression matches a character in its set; a negated one matches a character not in its set. Neither matches `/`, even when `/` is in the set (`s[/]t` matches nothing).
14. Every other character matches itself.
15. With `ignoreCase`, a letter in a pattern (literal or escaped) MUST match either case, and bracket expressions MUST compare case-insensitively (`[A-C]x` matches `bx`), by ASCII case only, as git does: `A` to `Z` match `a` to `z` and nothing else changes, so `É` does not match `é` and the Kelvin sign `K` (U+212A) does not match `k`. Without it, characters MUST match exactly.
16. A pattern MUST match the whole path it is compared with, not a part of it.
17. Matching SHOULD take time proportional to the pattern length times the path length (for example by remembering the result of each pattern position and path position), so that patterns such as `*a*a*a*a*a*b` stay fast on long paths.

Matching a path:

18. A rule matches a path when it is valid, its pattern matches the path, and, for a `directoryOnly` rule, the path is a directory.
19. The rule that decides a path is the last rule, in text order, that matches it ("the last match wins").
20. The path asked about is a directory when `isDirectory` is true or when it ends with `/`.
21. The path MUST be split at `/` into its non-empty components; a first component `.` MUST be removed. So `./dist/app.js` is read as `dist/app.js`.
22. The leading paths are checked from the outermost: for depth 1 up to the number of components, the leading path is the first components joined with `/`. A leading path shorter than the whole path is a directory; the whole path is a directory when rule 20 says so.
23. For each leading path, the deciding rule (rule 19) is found. When there is none, the next depth is checked. When the leading path is the whole path, or the rule is not negated, the result is that rule and that leading path. When a shorter leading path is decided by a negated rule, the next depth is checked.
24. When no depth gives a result, `match` MUST be `null` and `isIgnored` false.
25. Otherwise `match.path` is the leading path that the rule matched: the path asked about, normalized by rule 21 and without a trailing `/`, or a directory that holds it. `isIgnored` MUST be true when the rule is not negated and false when it is.
26. A path inside an ignored directory is therefore ignored by that directory's rule, and a later negated rule cannot re-include it: with `logs/` and `!logs/keep.log`, `logs/keep.log` is ignored by `logs/` with `match.path` `logs`. A negated rule can re-include a directory itself, as in `/*`, `!/foo`, `/foo/*`, `!/foo/bar`, where `foo/bar/file` is not ignored.

Reference implementation: oito2_ui_flutter, packages/oito2_ui_syntax/lib/src/gitignore_matcher.dart, `Oito2GitignoreMatcher.parse` and `Oito2GitignoreMatcher.match`.

## Accepted types

Tells whether a file is one of the types a file upload or a drop zone accepts. The check helps the user pick the right files; a server that receives them checks them again.

Vectors: [conformance/files/accept.json](../conformance/files/accept.json)

**Input**

- `name`: the name of the file, without its folder.
- `mimeType`: its MIME type, without parameters, or null when it is not known.
- `groups`: the accepted types, a list of groups, each with `extensions` and `mimeTypes`.

**Output**

- `expected`: whether the file is accepted.

**Rules**

1. An empty list of groups MUST accept every file. Otherwise the file is accepted when at least one group accepts it.
2. A group with neither extensions nor MIME types MUST accept every file.
3. An extension accepts the file when the name ends with `.` and the extension, without regard to case. One `.` at the start of the extension MUST be ignored. An extension MAY have several parts: `tar.gz` accepts `backup.tar.gz` and so does `gz`. An empty extension accepts nothing.
4. A MIME type accepts the file when it equals the file's, without regard to case. One that ends in `/*`, such as `image/*`, accepts every type that starts with the text before the `*`. A file without a known MIME type matches no MIME type.
5. An SDK whose file dialog also takes the type names of a platform, such as the uniform type identifiers of Apple, MUST NOT refuse a file on that platform because of a group that holds only those names; on the other platforms such a group accepts nothing.

Reference implementation: oito2_ui_flutter, `packages/oito2_ui_files/lib/src/file_upload_controller.dart`, `oito2FileMatchesTypes`
