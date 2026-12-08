# oito2_ui_test_utils example

Install the real fonts and the tolerant comparator for every test in a golden directory with a `flutter_test_config.dart` there, such as `test/goldens/flutter_test_config.dart`:

```dart
import 'dart:async';

import 'package:oito2_ui_test_utils/oito2_ui_test_utils.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) =>
    runGoldenTests(testMain);
```

The tests of that directory then compare their goldens with real glyphs, accepting anti-aliasing noise:

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the greeting in the light theme', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: Text('Hello, oito2!')),
      ),
    );
    await expectLater(find.byType(Center), matchesGoldenFile('greeting.png'));
  });
}
```

Create or rewrite the goldens that are missing or differ beyond the tolerance from the package directory:

```sh
OITO2_UPDATE_FAILED_GOLDENS=1 flutter test
```
