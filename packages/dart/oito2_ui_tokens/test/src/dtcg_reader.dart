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

/// A small reader of the DTCG source files, independent of the generator,
/// used to check the generated constants against the source.
library;

import 'dart:convert';
import 'dart:io';

import 'package:oito2_ui_tokens/oito2_ui_tokens.dart';

/// Folder of the DTCG source files, relative to the package root.
const tokensDirectory = '../../../tokens';

/// A token read from the source: its type and its raw `$value`.
final class SourceToken {
  /// Creates a source token.
  const SourceToken(this.type, this.value);

  /// The `$type` of the token or of its closest group; `null` for a
  /// reference without one.
  final String? type;

  /// The raw `$value`.
  final Object? value;
}

/// Reads every `*.tokens.json` file in [directory], in name order, and
/// returns its tokens by dot-separated path, in file order.
Map<String, SourceToken> readSource([String directory = tokensDirectory]) {
  final files =
      Directory(directory)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.tokens.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final tokens = <String, SourceToken>{};
  for (final file in files) {
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    _walk(json, const [], null, tokens);
  }
  return tokens;
}

void _walk(
  Map<String, Object?> group,
  List<String> path,
  String? inherited,
  Map<String, SourceToken> out,
) {
  final type = group[r'$type'] as String? ?? inherited;
  for (final MapEntry(:key, :value) in group.entries) {
    if (key.startsWith(r'$')) continue;
    final node = value as Map<String, Object?>;
    final childPath = [...path, key];
    if (node.containsKey(r'$value')) {
      out[childPath.join('.')] = SourceToken(
        node[r'$type'] as String? ?? type,
        node[r'$value'],
      );
    } else {
      _walk(node, childPath, type, out);
    }
  }
}

String? _referenceOf(Object? value) {
  if (value is String && value.startsWith('{') && value.endsWith('}')) {
    return value.substring(1, value.length - 1);
  }
  return null;
}

/// Follows references from the token at [path] and returns the token that
/// holds a literal value.
///
/// Throws a [StateError] when a reference points at no token or when
/// references form a cycle.
SourceToken resolve(Map<String, SourceToken> tokens, String path) {
  final seen = <String>{};
  var current = path;
  while (true) {
    if (!seen.add(current)) throw StateError('circular reference at $path');
    final token = tokens[current];
    if (token == null) throw StateError('unknown token $current');
    final target = _referenceOf(token.value);
    if (target == null) return token;
    current = target;
  }
}

const _namedWeights = {
  'thin': 100,
  'hairline': 100,
  'extra-light': 200,
  'ultra-light': 200,
  'light': 300,
  'normal': 400,
  'regular': 400,
  'book': 400,
  'medium': 500,
  'semi-bold': 600,
  'demi-bold': 600,
  'bold': 700,
  'extra-bold': 800,
  'ultra-bold': 800,
  'black': 900,
  'heavy': 900,
  'extra-black': 950,
  'ultra-black': 950,
};

/// Returns the Dart value the generator should emit for the token at
/// [path]: an `int` color, a `double` dimension or number, a [Duration],
/// an [Oito2CubicBezier], a `String` or `List<String>` font family, an
/// `int` font weight or an [Oito2TextStyleToken].
///
/// Throws a [StateError] for a type this reader does not know, or for a
/// color whose `hex` does not match its components.
Object expectedValue(Map<String, SourceToken> tokens, String path) {
  final token = resolve(tokens, path);
  return _convert(tokens, token.type, token.value, path);
}

Object _member(
  Map<String, SourceToken> tokens,
  String type,
  Object? value,
  String path,
) {
  final target = _referenceOf(value);
  if (target == null) return _convert(tokens, type, value, path);
  return expectedValue(tokens, target);
}

Object _convert(
  Map<String, SourceToken> tokens,
  String? type,
  Object? value,
  String path,
) {
  switch (type) {
    case 'color':
      final map = value as Map<String, Object?>;
      final components = (map['components'] as List<Object?>)
          .map((c) => ((c as num) * 255).round())
          .toList();
      final alpha = (((map['alpha'] as num?) ?? 1) * 255).round();
      final hex = map['hex'] as String?;
      if (hex != null) {
        final expected = components
            .map((c) => c.toRadixString(16).padLeft(2, '0'))
            .join();
        if (hex.toLowerCase() != '#$expected') {
          throw StateError('$path: hex $hex does not match the components');
        }
      }
      return alpha << 24 |
          components[0] << 16 |
          components[1] << 8 |
          components[2];
    case 'dimension':
      final map = value as Map<String, Object?>;
      if (map['unit'] != 'px') throw StateError('$path: unit ${map['unit']}');
      return (map['value'] as num).toDouble();
    case 'duration':
      final map = value as Map<String, Object?>;
      final amount = (map['value'] as num).toDouble();
      final ms = map['unit'] == 's' ? amount * 1000 : amount;
      return Duration(microseconds: (ms * 1000).round());
    case 'cubicBezier':
      final p = (value as List<Object?>).cast<num>();
      return Oito2CubicBezier(
        p[0].toDouble(),
        p[1].toDouble(),
        p[2].toDouble(),
        p[3].toDouble(),
      );
    case 'fontFamily':
      return value is List ? value.cast<String>() : value as String;
    case 'fontWeight':
      return value is num ? value.round() : _namedWeights[value]!;
    case 'number':
      return (value as num).toDouble();
    case 'typography':
      final map = value as Map<String, Object?>;
      return Oito2TextStyleToken(
        fontFamily:
            _member(tokens, 'fontFamily', map['fontFamily'], path) as String,
        fontSize: _member(tokens, 'dimension', map['fontSize'], path) as double,
        fontWeight:
            _member(tokens, 'fontWeight', map['fontWeight'], path) as int,
        letterSpacing:
            _member(tokens, 'dimension', map['letterSpacing'], path) as double,
        lineHeight:
            _member(tokens, 'number', map['lineHeight'], path) as double,
      );
    default:
      throw StateError('$path: unknown type $type');
  }
}
