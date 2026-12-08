// Copyright (C) 2026  OITO2
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

/// Renders one showcase page per published package, 1280 by 800 logical
/// pixels, into `packages/<package>/doc/screenshot.png`: the raw capture that
/// becomes the package's pub.dev screenshot once it is framed.
///
/// Skipped unless the `OITO2_SCREENSHOTS` environment variable is `1`:
///
/// ```sh
/// OITO2_SCREENSHOTS=1 flutter test test/screenshots
/// ```
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui_example/main.dart';
import 'package:oito2_ui_example/src/showcase_options.dart';
import 'package:oito2_ui_test_utils/oito2_ui_test_utils.dart';
import 'package:oito2_ui_themes/oito2_ui_themes.dart';

/// The showcase page shown in each package's screenshot, with the
/// showcase options it is rendered with.
const _shots = <({String package, String slug, ShowcaseOptions options})>[
  (
    package: 'oito2_ui',
    slug: 'guides-app-skeleton',
    options: ShowcaseOptions(),
  ),
  (
    package: 'oito2_ui_themes',
    slug: 'theme',
    options: ShowcaseOptions(preset: Oito2ThemePreset.everforestLight),
  ),
  (
    package: 'oito2_ui_settings',
    slug: 'foundation',
    options: ShowcaseOptions(),
  ),
  (package: 'oito2_ui_window', slug: 'title-bar', options: ShowcaseOptions()),
  (package: 'oito2_ui_syntax', slug: 'code-block', options: ShowcaseOptions()),
  (
    package: 'oito2_ui_code_editor',
    slug: 'code-editor',
    options: ShowcaseOptions(),
  ),
  (package: 'oito2_ui_extras', slug: 'qr-code', options: ShowcaseOptions()),
  (package: 'oito2_ui_files', slug: 'file-upload', options: ShowcaseOptions()),
];

/// The logical size of every screenshot.
const _size = Size(1280, 800);

void main() {
  final enabled = Platform.environment['OITO2_SCREENSHOTS'] == '1';
  final settings = Oito2SystemSettings.fallback(
    const Oito2Platform(targetPlatform: TargetPlatform.linux, isWeb: false),
    desktopEnvironment: Oito2DesktopEnvironment.gnome,
  );

  setUpAll(loadGoldenFonts);

  for (final shot in _shots) {
    testWidgets('writes the ${shot.package} screenshot', (tester) async {
      tester.view.physicalSize = _size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: Oito2SystemScope(
            settings: settings,
            child: ShowcaseApp(
              initialSlug: shot.slug,
              initialOptions: shot.options,
            ),
          ),
        ),
      );
      // Advances several frames, since some pages show indeterminate
      // progress indicators that never settle.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        final file = File('../packages/${shot.package}/doc/screenshot.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(png!.buffer.asUint8List());
      });
    }, skip: !enabled);
  }
}
