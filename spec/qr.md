# QR codes

The key words MUST, MUST NOT, SHOULD and MAY in this document are to be interpreted as described in RFC 2119.

## QR code modules

Encodes a text as a QR code symbol and returns its grid of dark and light modules, so that every SDK draws the same symbol for the same text. The structure follows ISO/IEC 18004 (Model 2 symbols, versions 1 to 40); the rules below state where the encoding is chosen differently from what the standard allows or recommends, and SDKs MUST reproduce those choices to produce identical grids.

Vectors: [conformance/qr/encode.json](../conformance/qr/encode.json)

**Input**

- `data`: the text to encode.
- `errorLevel`: the error correction level, one of `low`, `medium`, `quartile` and `high`. The default, when an API lets it be omitted, is `medium`.

**Output**

Either the symbol:

- `moduleCount`: the number of modules on each side, 4 × version + 17.
- `rows`: `moduleCount` strings of `moduleCount` characters each, from the top row down, each from the left column to the right; `1` is a dark module and `0` a light one.

or, when the text does not fit, `{"error": "tooLong"}`.

**Rules**

Levels and segments:

1. The levels MUST map to the ISO/IEC 18004 levels: `low` to L (about 7% recovery), `medium` to M (about 15%), `quartile` to Q (about 25%) and `high` to H (about 30%).
2. The text MUST be encoded as a single segment, chosen for the whole text (no mixing of modes, no Kanji mode):
   - numeric mode when the text is not empty and every character is a digit `0` to `9`;
   - otherwise alphanumeric mode when the text is not empty and every character is one of the 45 characters `0`–`9`, `A`–`Z` (uppercase only), space, `$`, `%`, `*`, `+`, `-`, `.`, `/` and `:`;
   - otherwise byte mode.
3. In byte mode the bytes MUST be the UTF-8 encoding of the text. When the text has a character above U+00FF, an ECI segment MUST come first: mode indicator `0111` and the ECI assignment number 26 (UTF-8) in 8 bits (`00011010`), with no character count. When every character is at most U+00FF, no ECI segment is written, although the bytes are still UTF-8; this differs from the ISO/IEC 18004 default interpretation of byte mode (ISO/IEC 8859-1) and MUST be reproduced as is. An empty text is a byte segment of zero bytes.
4. Mode indicators are 4 bits: numeric `0001`, alphanumeric `0010`, byte `0100`. The character count (digits, characters or bytes) follows, in this many bits:

   | Versions | Numeric | Alphanumeric | Byte |
   |---|---|---|---|
   | 1 to 9 | 10 | 9 | 8 |
   | 10 to 26 | 12 | 11 | 16 |
   | 27 to 40 | 14 | 13 | 16 |

5. Data bits follow ISO/IEC 18004: numeric groups of three digits in 10 bits, a final group of two in 7 bits or of one in 4 bits; alphanumeric pairs as `45 × first + second` in 11 bits (values in the character order of rule 2: digits 0–9, letters 10–35, then space, `$`, `%`, `*`, `+`, `-`, `.`, `/`, `:` as 36–44), a final single character in 6 bits; byte mode 8 bits per byte.

Version:

6. The version MUST be the smallest from 1 to 40 whose data capacity (8 × the number of data codewords for that version and level, from the error correction table of ISO/IEC 18004) is at least the bits needed: for each segment, 4 + the character count bits for that version + the data bits, and 12 bits for the ECI segment.
7. When no version up to 40 fits, the result MUST be the `tooLong` error, and no symbol is produced.

Codewords:

8. After the segments, a terminator of four `0` bits MUST be added when at least four bits of capacity remain; otherwise no terminator bit is added. Then `0` bits pad to a byte boundary, and the pad codewords `11101100` and `00010001` alternate, starting with the first, until the capacity is full.
9. The data codewords MUST be split into the blocks of the ISO/IEC 18004 error correction table for the version and level, in order. Each block gets Reed–Solomon error correction codewords over GF(2^8) with the polynomial x^8 + x^4 + x^3 + x^2 + 1 (0x11D) and the generator polynomial (x − α^0)(x − α^1)…(x − α^(n−1)), α = 2, where n is the block's number of error correction codewords.
10. The final sequence MUST interleave the data codewords (the first codeword of every block, then the second, skipping blocks that have run out), followed by the error correction codewords interleaved the same way.

Function patterns:

11. Row and column indexes start at 0 at the top left; `n` is `moduleCount`.
12. The three finder patterns (7 × 7, with their light separators) MUST sit at the top-left, top-right and bottom-left corners. The alignment patterns (5 × 5) MUST be centered at every pair of the ISO/IEC 18004 alignment pattern coordinates for the version, except where the center is already part of a finder pattern or separator. The timing patterns MUST run along row 6 and column 6 between the separators, dark on even indexes.
13. The dark module MUST be at row `n − 8`, column 8.
14. The format information is the 2 bits of the level (L `01`, M `00`, Q `11`, H `10`) followed by the 3 bits of the mask number, extended with the BCH(15, 5) remainder of generator 0x537 and XORed with 0x5412. With bit 0 the least significant of the 15 bits, it MUST be written dark for a 1 at:
    - first copy: bits 0 to 5 at (row `i`, column 8); bit 6 at (7, 8); bit 7 at (8, 8); bit 8 at (8, 7); bits 9 to 14 at (8, 14 − `i`);
    - second copy: bits 0 to 7 at (8, `n` − 1 − `i`); bits 8 to 14 at (`n` − 15 + `i`, 8).
15. From version 7 up, the version information is the 6 bits of the version followed by its BCH(18, 6) remainder of generator 0x1F25, not masked. Bit `i` (0 to 17, 0 the least significant) MUST be written at (row floor(`i` / 3), column `n` − 11 + (`i` mod 3)) and at (row `n` − 11 + (`i` mod 3), column floor(`i` / 3)).

Data placement and masking:

16. The codeword bits, most significant bit first, MUST fill the modules that are not part of a function pattern (rules 12 to 15) in the ISO/IEC 18004 order: two-column strips from the right edge leftward, skipping column 6, going up the first strip and alternating direction, right column before left column in each row. Modules left after the last bit (remainder bits) are light before masking.
17. The masks MUST be the eight ISO/IEC 18004 masks, applied by inverting the data modules (never function patterns) where the condition holds, with `i` the row and `j` the column:

    | Mask | Condition |
    |---|---|
    | 0 | (i + j) mod 2 = 0 |
    | 1 | i mod 2 = 0 |
    | 2 | j mod 3 = 0 |
    | 3 | (i + j) mod 3 = 0 |
    | 4 | (floor(i / 2) + floor(j / 3)) mod 2 = 0 |
    | 5 | (i × j) mod 2 + (i × j) mod 3 = 0 |
    | 6 | ((i × j) mod 2 + (i × j) mod 3) mod 2 = 0 |
    | 7 | ((i × j) mod 3 + (i + j) mod 2) mod 2 = 0 |

18. The mask MUST be chosen with the following penalty, which differs from the ISO/IEC 18004 evaluation (N1 to N4). The penalty of a mask is computed on the masked symbol in which the format information modules, the version information modules and the dark module are all light:
    - for every module, count its neighbors (up to 8, within the symbol) of the same color; when the count is above 5, add 3 + (count − 5);
    - for every 2 × 2 square of modules of one color (squares may overlap), add 3;
    - for every horizontal or vertical sequence of seven modules dark, light, dark, dark, dark, light, dark (no light margin required), add 40;
    - add the balance term, computed in binary64 in exactly this order, without rounding: `d = 100 × dark modules`, then `d / n`, then that divided by `n` again, minus 50; take its absolute value, divide by 5, then multiply by 10. The result is 2 × |100 × dark / n² − 50|, but another order can change the last bit and, on a tie, the mask.
19. The mask with the lowest penalty MUST be used; on a tie, the lowest mask number. Its format information then replaces the light format modules, the dark module is set, and the version information is written.

Output and rendering:

20. `rows` MUST NOT include the quiet zone. A renderer MUST surround the symbol with a light quiet zone four modules wide, as the standard requires.

Reference implementation: oito2_ui_flutter, packages/oito2_ui_extras/lib/src/qr_code.dart, `oito2QrModules` (encoding by the `qr` package, version 4.0.1: `QrCode`, `QrImage`).
