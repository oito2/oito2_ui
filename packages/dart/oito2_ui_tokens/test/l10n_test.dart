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

import 'dart:convert';
import 'dart:io';

import 'package:oito2_ui_tokens/oito2_ui_tokens.dart';
import 'package:test/test.dart';

import 'src/l10n_manifest.g.dart';

/// The conformance vectors, relative to the package root.
const conformanceDirectory = '../../../conformance';

/// The word lists, relative to the package root.
const passwordDirectory = '../../../data/password';

/// Returns the cases of the conformance suite [name].
List<Map<String, Object?>> cases(String name) {
  final file = File('$conformanceDirectory/$name.json');
  final suite = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return (suite['cases']! as List).cast<Map<String, Object?>>();
}

/// Returns the entries of a word list file.
Set<String> wordList(String name) =>
    File('$passwordDirectory/$name').readAsLinesSync().toSet();

/// A catalog that writes no member by hand and forwards every one.
final class Forwarded with Oito2StringsForwarder {
  Forwarded(this.strings);

  @override
  final Oito2Strings strings;
}

void main() {
  group('messages follow the conformance vectors', () {
    for (final c in cases('l10n/messages')) {
      final input = c['input']! as Map<String, Object?>;
      final locale = input['locale']! as String;
      final message = input['message']! as String;
      final args = input['args']! as Map<String, Object?>;
      test('$locale $message $args', () {
        final strings = Oito2Strings.forLocale(locale);
        expect(strings.localeName, locale);
        expect(messageManifest[message]!(strings, args), c['expected']);
      });
    }
  });

  group('the forwarder returns the texts of its catalog', () {
    for (final c in cases('l10n/messages')) {
      final input = c['input']! as Map<String, Object?>;
      final locale = input['locale']! as String;
      final message = input['message']! as String;
      final args = input['args']! as Map<String, Object?>;
      test('$locale $message $args', () {
        final strings = Forwarded(Oito2Strings.forLocale(locale));
        expect(strings.localeName, locale);
        expect(messageManifest[message]!(strings, args), c['expected']);
      });
    }
  });

  test('every message has a vector in every locale', () {
    final covered = {
      for (final c in cases('l10n/messages'))
        '${(c['input']! as Map)['locale']} ${(c['input']! as Map)['message']}',
    };
    for (final locale in Oito2Strings.supportedLocales) {
      for (final message in messageManifest.keys) {
        expect(covered, contains('$locale $message'));
      }
    }
  });

  group('locales fall back as the conformance vectors say', () {
    for (final c in cases('l10n/locale-fallback')) {
      final locale = (c['input']! as Map)['locale']! as String;
      test('"$locale"', () {
        expect(Oito2Strings.forLocale(locale).localeName, c['expected']);
      });
    }
  });

  test('the password lists equal their data files', () {
    expect(
      Oito2PasswordLists.commonPasswords,
      wordList('common-passwords.txt'),
    );
    expect(Oito2PasswordLists.commonWords, wordList('common-words.txt'));
    expect(Oito2PasswordLists.commonPasswords, hasLength(508));
    expect(Oito2PasswordLists.commonWords, hasLength(1341));
  });
}
