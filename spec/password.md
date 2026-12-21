# Password strength

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

## Password strength

Rates how hard a password is to guess, on the device and without sending it anywhere: a level from 0 (very weak) to 4 (strong) and the hints that would make it stronger. The estimate adds up the bits an attacker would need for each part of the password: parts an attacker tries first (common passwords, words, personal data, dates, sequences, repeats) cost few bits, and the remaining characters cost the bits of the character kinds the password uses. An SDK MAY let an application plug in another estimator, but the default estimator MUST follow these rules.

Vectors: [conformance/password/strength.json](../conformance/password/strength.json)

**Input**

- `password`: the password, a string.
- `userInputs`: strings about the user, such as a name or an email address; may be empty.

**Output**

- `level`: an integer from 0 to 4: 0 very weak, 1 weak, 2 fair, 3 good, 4 strong.
- `hints`: the hint names, in the fixed order of `constants.hints`: `avoidCommon`, `avoidPersonalInfo`, `avoidWords`, `avoidDates`, `avoidSequences`, `avoidRepeats`, `addLength`, `mixCharacters`.

**Rules**

Definitions:

1. A **character** is a Unicode code point; a character outside the Basic Multilingual Plane, such as an emoji, counts once. The **length** of the password is its number of characters. Positions are character indexes from 0. Only the first 128 characters of a longer password are estimated: rules 2 to 19 and the level of rule 22 read those 128 characters as if they were the whole password, and the characters after them add nothing, so a password longer than 128 characters gets the level of its first 128. The length in rules 21, 22 and 24 and the kinds in rule 24 are those of the whole password.
2. The **lowercase form** of a character is its simple Unicode lowercase mapping (`UnicodeData.txt`), always one code point: `İ` becomes `i`, where the full mapping of Rust's `to_lowercase` and JavaScript's `toLowerCase` gives two code points. The **code** of a character's lowercase form is its first UTF-16 code unit (the high surrogate for a character outside the Basic Multilingual Plane).
3. The **kind** of a character, decided by the first UTF-16 code unit of the character as written: lowercase (`a` to `z`), uppercase (`A` to `Z`), digit (`0` to `9`), ASCII symbol (U+0020 to U+007E, space included, other than letters and digits) or other (anything else: accented letters, non-Latin scripts, emoji, control characters). Each kind has a size: lowercase 26, uppercase 26, digit 10, ASCII symbol 33, other 100.
4. The **alphabet** is the sum of the sizes of the kinds present in the password; `perChar` is log2(alphabet).
5. The **plain string** is the lowercase forms joined in order, where each lowercase form that is not exactly one UTF-16 code unit is replaced by U+FFFD; it has one code unit per character, so its offsets are character positions.
6. The **word lists** are the common-password list (508 lowercase entries) and the common-word list (1341 lowercase English and Portuguese words of four or more letters, without accents). SDKs MUST use exactly these two lists: [`data/password/common-passwords.txt`](../data/password/common-passwords.txt) and [`data/password/common-words.txt`](../data/password/common-words.txt), one entry per line, each line ending with a line feed, with no blank line. The token packages carry them (in Dart, `Oito2PasswordLists`).

Readings:

7. The **folded reading** maps each lowercase form through the accent table, leaving other forms unchanged:

   | Characters | Become |
   |---|---|
   | `á` `à` `â` `ã` `ä` | `a` |
   | `é` `è` `ê` `ë` | `e` |
   | `í` `ì` `î` `ï` | `i` |
   | `ó` `ò` `ô` `õ` `ö` | `o` |
   | `ú` `ù` `û` `ü` | `u` |
   | `ç` | `c` |
   | `ñ` | `n` |

8. The **i reading** maps each element of the folded reading through the look-alike table; the **l reading** does the same, except that `1` becomes `l`:

   | Character | `0` | `1` | `3` | `4` | `5` | `7` | `8` | `@` | `$` | `!` | <code>&#124;</code> |
   |---|---|---|---|---|---|---|---|---|---|---|---|
   | Becomes | `o` | `i` | `e` | `a` | `s` | `t` | `b` | `a` | `s` | `i` | `l` |

9. The readings, in order, are: the folded reading; the i reading, only when it differs from the folded reading; the l reading, only when it differs from the i reading. Every reading has one element per character. A part of a reading from position `start` (included) to `end` (excluded) is its elements joined.

Core check:

10. A **letter** here is an element whose code is `a` to `z`. Let `starts` be the set made of 0 and, for each reading with a letter, the position of its first letter; let `ends` be the set made of the length and, for each reading with a letter, the position after its last letter.
11. For every `start` in `starts` and `end` in `ends` with `end - start` at least 3 and `start + (length - end)` at most 6, and for every reading: when the part from `start` to `end` is in the common-password list, the **core** is `avoidCommon` (this decision is final); otherwise, when `end - start` is at least 4 and the part is in the common-word list, the core becomes `avoidWords` unless a later combination finds a common password. When no combination matches, there is no core. So "P@ssw0rd!" and "Senha@2024" have the core `avoidCommon`, while "!!Senha2024##" (eight characters around the word) has no core.

Candidate matches, each with a start, an end, bits and a hint, collected in this order:

12. **Words.** The user words are made by lowercasing each user input character by character, each character to its lowercase form (rule 2; without context, so `Σ` always becomes `σ`, even at the end of a word), splitting it at every run of characters that are neither letters nor numbers (Unicode general categories L and N), and keeping the pieces of three or more UTF-16 code units. User words MUST be mapped through the accent table of rule 7, character by character, after lowercasing and before the length check, so that `José` gives `jose`; they are not read through the look-alike table. Then, for each reading in order, each `start` from 0 up, and each `end` from `start + 3` up to `min(length, start + 24)` included, the part is checked in this order: a user word gives 4 bits and `avoidPersonalInfo`; otherwise parts of fewer than 4 characters (`end - start` below 4) are skipped; otherwise a common password gives 8 bits and `avoidCommon`; otherwise a common word gives 11 bits and `avoidWords`. A match costs 1 bit more when a character of the password in that span differs from its lowercase form (an uppercase letter), and 1 bit more when it was found in the i reading or the l reading, even when that part reads the same in the folded reading (the folded match, found first, is the one rule 18 keeps).
13. **Dates.** On the plain string, every non-overlapping match, from left to right, of this regular expression (in common regular-expression syntax, `[0-9]` meaning ASCII digits only) gives 15 bits and `avoidDates`:

    ```
    (?<![0-9])(?:[0-9]{1,2}[-/.][0-9]{1,2}[-/.](?:[0-9]{4}|[0-9]{2})|(?:19|20)[0-9]{2}[-/.][0-9]{1,2}[-/.][0-9]{1,2}|(?:19|20)[0-9]{2}[01][0-9][0-3][0-9]|[0-3][0-9][01][0-9](?:19|20)[0-9]{2})(?![0-9])
    ```

    Then every non-overlapping match of `(?<![0-9])(?:19|20)[0-9]{2}(?![0-9])` (a year from 1900 to 2099 that is not next to another digit) gives 7 bits and `avoidDates`. A full date and a year inside it are both candidates.

    Not normative: an engine without lookaround, such as Rust's `regex` crate, finds the same matches by trying each start position from left to right, skipping a position right after a digit, and taking the first alternative, in order, with its repetitions longest first and shortened one at a time, whose end is not followed by a digit; the search then continues after the match.
14. **Runs.** Scan the lowercase forms with `start` from 0 while `start < length - 2`: let `step` be the code at `start + 1` minus the code at `start`; when `step` is 1 or -1, extend `end` from `start + 1` while the next code differs from the previous one by `step`; otherwise `end` is `start + 1`. When `end - start` is at least 3, add a match from `start` to `end` with 5 + log2(end - start) bits and `avoidSequences`, and continue at `start = end`; otherwise continue at `start + 1`. So "abcd" and "4321" are runs.
15. **Keyboard runs.** For each keyboard line, in this order, `qwertyuiop`, `asdfghjkl`, `zxcvbnm`, `1234567890`, `qazwsxedcrfvtgbyhnujmikolp`, first as written and then reversed: scan the plain string with `i` from 0 while `i < length - 2`. Find the first position `at` of the plain string's code unit at `i` in the line; when found, count the consecutive code units from `i` on that equal the line's code units from `at` on, stopping at the first that differs or at the end of either. When that count is at least 3, add a match from `i` to `i + count` with 6 + log2(count) bits and `avoidSequences`, and continue at `i + count`; otherwise continue at `i + 1`.
16. **Repeats.** First, every maximal run of three or more equal lowercase forms, from position `i` to `end`, gives a match with `perChar` + log2(end - i) bits and `avoidRepeats`. Then, for each group size from 2 up to floor(length / 2), and each `start` from 0 while `start + 2 × size` is at most the length: take the group of `size` lowercase forms at `start`; extend `end` from `start + size` by `size` while the next `size` forms equal the group. When `end - start` is at least `2 × size`, add a match from `start` to `end` with `size × perChar` + log2((end - start) / size) bits and `avoidRepeats`.

    Not normative: comparing groups form by form takes time proportional to the cube of the length. For each group size, a table of how many positions from each position on equal the position `size` further gives each `end` in constant time, and the same matches in time proportional to the square of the length.

Scoring:

17. The candidates MUST be ordered by length (`end - start`), longest first; candidates of equal length MUST keep the order in which rules 12 to 16 produced them (a stable sort).
18. Walking the ordered candidates, a candidate that covers no position covered by an earlier taken candidate is taken: its positions become covered, its bits are added and its hint is collected. Other candidates are skipped.
19. The total bits are the bits of the taken candidates plus `perChar` for each position left uncovered.

Result:

20. An empty password MUST give level 0 and no hints.
21. When the core is `avoidCommon`, the level MUST be 0 and the hints the collected hints plus `avoidCommon`, plus `addLength` when the length is below 12. `mixCharacters` is never given in this case.
22. Otherwise the level from the total bits MUST be:

    | Total bits | Level |
    |---|---|
    | below 28 | 0 |
    | 28 to below 36 | 1 |
    | 36 to below 50 | 2 |
    | 50 to below 64 | 3 |
    | 64 or more | 4 |

    A total reaches a limit (28, 36, 50 or 64) when it is no more than 10^-9 below it, because log2 can differ in its last bit from one language to another.

    Then, in this order: when the length is below 8, the level is at most 1; when `avoidDates` was collected, the level is at most 2; when the core is `avoidWords`, the level is at most 1 and `avoidWords` is added to the hints.
23. A level of 4 MUST give no hints at all, whatever was collected.
24. Otherwise `addLength` MUST be added when the length is below 12, and `mixCharacters` when the password uses fewer than three kinds of characters (rule 3).
25. The hints MUST be listed once each, in the order of `constants.hints`.

Reference implementation: oito2_ui_flutter, packages/oito2_ui/lib/src/widgets/password_strength.dart, `Oito2PasswordStrength.estimate`.
