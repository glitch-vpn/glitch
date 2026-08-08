// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _baseLocale = 'en';

/// A plural node's categories belong to the language rather than to the key —
/// ru carries `few` and `many` where en has neither — so parity is checked over
/// the node itself and not over the branches under it.
const _pluralCategories = {'zero', 'one', 'two', 'few', 'many', 'other'};

bool _isPlural(Map<String, dynamic> node) =>
    node.isNotEmpty && node.keys.every(_pluralCategories.contains);

Set<String> _flatten(Map<String, dynamic> json, [String prefix = '']) {
  final keys = <String>{};
  for (final entry in json.entries) {
    final path = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
    final value = entry.value;
    if (value is Map<String, dynamic> && !_isPlural(value)) {
      keys.addAll(_flatten(value, path));
    } else {
      keys.add(path);
    }
  }
  return keys;
}

Map<String, dynamic> _jsonOf(String locale) {
  final file = File('lib/i18n/$locale.i18n.json');
  expect(file.existsSync(), isTrue, reason: '${file.path} is missing');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

Set<String> _keysOf(String locale) => _flatten(_jsonOf(locale));

Map<String, Map<String, dynamic>> _pluralsOf(String locale) {
  final plurals = <String, Map<String, dynamic>>{};

  void walk(Map<String, dynamic> node, String prefix) {
    for (final entry in node.entries) {
      final path = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
      final value = entry.value;
      if (value is! Map<String, dynamic>) continue;
      if (_isPlural(value)) {
        plurals[path] = value;
      } else {
        walk(value, path);
      }
    }
  }

  walk(_jsonOf(locale), '');
  return plurals;
}

void main() {
  final locales =
      Directory('lib/i18n')
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .where((name) => name.endsWith('.i18n.json'))
          .map((name) => name.split('.').first)
          .toList()
        ..sort();

  test('every supported locale has a file', () {
    expect(locales, ['de', 'en', 'es', 'ru', 'tr', 'zh']);
  });

  test('no locale is missing or inventing keys', () {
    final baseKeys = _keysOf(_baseLocale);
    expect(baseKeys, isNotEmpty);

    for (final locale in locales.where((l) => l != _baseLocale)) {
      final keys = _keysOf(locale);
      expect(
        keys.difference(baseKeys),
        isEmpty,
        reason: '$locale has keys that $_baseLocale does not',
      );
      expect(
        baseKeys.difference(keys),
        isEmpty,
        reason:
            '$locale is missing keys; the base locale would silently '
            'fill them in at runtime',
      );
    }
  });

  /// Every resolver falls through to `other` for a count it has no category
  /// for, and slang throws rather than rendering nothing when it is absent.
  test('every plural carries the category its resolver falls back to', () {
    for (final locale in locales) {
      final plurals = _pluralsOf(locale);
      expect(plurals.keys, _pluralsOf(_baseLocale).keys);

      for (final plural in plurals.entries) {
        expect(
          plural.value.keys,
          contains('other'),
          reason: '$locale:${plural.key} has no fallback category',
        );
      }
    }
  });

  test('no translation is blank', () {
    for (final locale in locales) {
      final json = _jsonOf(locale);
      void walk(Map<String, dynamic> node, String prefix) {
        for (final entry in node.entries) {
          final path = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
          final value = entry.value;
          if (value is Map<String, dynamic>) {
            walk(value, path);
          } else {
            expect(
              (value as String).trim(),
              isNotEmpty,
              reason: '$locale:$path is blank',
            );
          }
        }
      }

      walk(json, '');
    }
  });
}
