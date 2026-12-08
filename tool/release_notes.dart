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

// Prints the release notes of a repository release: the section of
// [version] from the CHANGELOG of every package under packages/, in the
// order of the workspace, each under the package name and its pub.dev link.
//
// Usage: dart run tool/release_notes.dart <version>
//
// Exits with code 64 on wrong arguments and 1 when no package has a
// section for the version.

import 'dart:io';

void main(List<String> args) {
  if (args.length != 1 || !RegExp(r'^\d+\.\d+\.\d+$').hasMatch(args[0])) {
    stderr.writeln('Usage: release_notes.dart <version>, such as 0.3.0');
    exit(64);
  }
  final version = args[0];
  final notes = StringBuffer();
  for (final package in _packages()) {
    final file = File('packages/$package/CHANGELOG.md');
    if (!file.existsSync()) continue;
    final section = changelogSection(file.readAsStringSync(), version);
    if (section == null) continue;
    notes
      ..writeln('## $package $version')
      ..writeln()
      ..writeln('<https://pub.dev/packages/$package/versions/$version>')
      ..writeln()
      ..writeln(section)
      ..writeln();
  }
  if (notes.isEmpty) {
    stderr.writeln('No CHANGELOG under packages/ has a [$version] section.');
    exit(1);
  }
  stdout.write(notes.toString().trimRight());
  stdout.writeln();
}

/// The packages of the workspace under packages/, in the order the root
/// pubspec.yaml lists them.
List<String> _packages() => [
  for (final match in RegExp(
    r'^\s*-\s*packages/(\S+)\s*$',
    multiLine: true,
  ).allMatches(File('pubspec.yaml').readAsStringSync()))
    match.group(1)!,
];

/// Returns the body of the `## [version]` section of [changelog], with its
/// `###` headings lowered one level, or null when there is none.
String? changelogSection(String changelog, String version) {
  final lines = changelog.split('\n');
  final start = lines.indexWhere((line) => line.startsWith('## [$version]'));
  if (start < 0) return null;
  var end = lines.indexWhere((line) => line.startsWith('## ['), start + 1);
  if (end < 0) end = lines.length;
  return [
    for (final line in lines.sublist(start + 1, end))
      line.startsWith('### ') ? '#$line' : line,
  ].join('\n').trim();
}
