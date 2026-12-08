# oito2_ui_test_utils

Golden test helpers of the oito2_ui packages: the real fonts and a tolerant comparator that accepts anti-aliasing noise and fails on visual changes.

[![CI](https://github.com/oito2/oito2_ui/actions/workflows/ci.yml/badge.svg)](https://github.com/oito2/oito2_ui/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-%E2%89%A53.47-02569B?logo=flutter)](https://flutter.dev)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue.svg)](LICENSE)

## Table of Contents

- [Overview](#overview)
- [Installation](#installation)
- [Usage](#usage)
- [Golden comparison](#golden-comparison)
- [Updating goldens](#updating-goldens)
- [License](#license)

## Overview

oito2_ui_test_utils is part of the [oito2_ui](https://github.com/oito2/oito2_ui) design system. The oito2_ui packages use it in their golden tests, and apps built on oito2_ui can use it in theirs.

- `loadGoldenFonts` loads Inter, the Lucide icons and, when the package under test bundles them, JetBrains Mono and the Material icons, so goldens show real glyphs instead of the test font's boxes. The fonts come from the packages the test depends on, such as `oito2_ui` and `oito2_ui_syntax`.
- `installGoldenComparator` replaces the golden comparator with `TolerantGoldenComparator`.
- `runGoldenTests` does both before running the tests: the body of a golden directory's `flutter_test_config.dart`.

**Platforms:** the helpers run in `flutter test` on Linux, Windows and macOS.

## Installation

Add the package to `dev_dependencies`:

```yaml
dev_dependencies:
  oito2_ui_test_utils: ^0.1.0
```

Then run `flutter pub get`.

## Usage

A package's golden directory, such as `test/goldens/`, holds a `flutter_test_config.dart`:

```dart
import 'dart:async';

import 'package:oito2_ui_test_utils/oito2_ui_test_utils.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) =>
    runGoldenTests(testMain);
```

The golden tests in that directory then compare against their goldens with the real fonts and the tolerant comparator:

```dart
testWidgets('the card in the light theme', (tester) async {
  await tester.pumpWidget(const MyCardPreview());
  await expectLater(find.byType(MyCardPreview), matchesGoldenFile('card.png'));
});
```

## Golden comparison

`TolerantGoldenComparator` accepts anti-aliasing noise and fails on real visual changes. It measures, for every pixel, the largest change of one RGBA channel, and passes when both limits hold:

| Limit | Constant | Value |
|---|---|---|
| Share of pixels that differ at all | `goldenTolerance` | 0.5% |
| Change of one channel above which a pixel differs strongly | `goldenStrongDelta` | 64 of 255 |
| Share of pixels that differ strongly | `goldenStrongTolerance` | 0.02% |

Text drawn a fraction of a pixel away changes the edge pixels of its glyphs and stays within the limits, while a moved dot, a resized swatch or a different icon fails, even when it changes only a few hundred pixels. A failure writes the master, test and diff images to the `failures/` folder next to the goldens, and its message gives the measured shares and the largest channel change.

A comparison against a missing golden fails the test with a `TestFailure`.

## Updating goldens

`flutter test --update-goldens` rewrites every golden, including the ones that only differ by noise. To rewrite only the goldens that are missing or differ beyond the limits, run the tests from the package directory with `OITO2_UPDATE_FAILED_GOLDENS` set to `1`:

```sh
OITO2_UPDATE_FAILED_GOLDENS=1 flutter test
```

Each rewritten golden is printed as `Updated golden <file> (<reason>)`. Review the new images before committing them.

## License

GPL-3.0 — see [LICENSE](LICENSE).
