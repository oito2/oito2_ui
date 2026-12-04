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

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

const _linux = Oito2Platform(
  targetPlatform: TargetPlatform.linux,
  isWeb: false,
);

void main() {
  group('Oito2DecorationMode.resolve', () {
    test('auto picks the decorations of each Linux desktop', () {
      const clientSide = {
        Oito2DesktopEnvironment.gnome,
        Oito2DesktopEnvironment.cosmic,
        Oito2DesktopEnvironment.kde,
        Oito2DesktopEnvironment.budgie,
        Oito2DesktopEnvironment.pantheon,
      };
      for (final desktop in Oito2DesktopEnvironment.values) {
        expect(
          Oito2DecorationMode.auto.resolve(platform: _linux, desktop: desktop),
          clientSide.contains(desktop)
              ? Oito2DecorationMode.clientSide
              : Oito2DecorationMode.serverSide,
          reason: desktop.name,
        );
      }
      // A tiling window manager is not a known desktop.
      expect(
        Oito2DecorationMode.auto.resolve(platform: _linux),
        Oito2DecorationMode.serverSide,
      );
    });

    test('auto gives client-side decorations off Linux', () {
      for (final target in [
        TargetPlatform.windows,
        TargetPlatform.macOS,
        TargetPlatform.android,
      ]) {
        expect(
          Oito2DecorationMode.auto.resolve(
            platform: Oito2Platform(targetPlatform: target, isWeb: false),
          ),
          Oito2DecorationMode.clientSide,
          reason: target.name,
        );
      }
      expect(
        Oito2DecorationMode.auto.resolve(
          platform: const Oito2Platform(
            targetPlatform: TargetPlatform.linux,
            isWeb: true,
          ),
          desktop: Oito2DesktopEnvironment.xfce,
        ),
        Oito2DecorationMode.clientSide,
      );
    });

    test("the user's choice wins over the desktop", () {
      expect(
        Oito2DecorationMode.serverSide.resolve(
          platform: _linux,
          desktop: Oito2DesktopEnvironment.gnome,
        ),
        Oito2DecorationMode.serverSide,
      );
      expect(
        Oito2DecorationMode.clientSide.resolve(
          platform: _linux,
          desktop: Oito2DesktopEnvironment.xfce,
        ),
        Oito2DecorationMode.clientSide,
      );
    });
  });
}
