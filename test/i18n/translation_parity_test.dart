import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _baseLocale = 'en';

Set<String> _flatten(Map<String, dynamic> json, [String prefix = '']) {
  final keys = <String>{};
  for (final entry in json.entries) {
    final path = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
    final value = entry.value;
    if (value is Map<String, dynamic>) {
      keys.addAll(_flatten(value, path));
    } else {
      keys.add(path);
    }
  }
  return keys;
}

Set<String> _keysOf(String locale) {
  final file = File('lib/i18n/$locale.i18n.json');
  expect(file.existsSync(), isTrue, reason: '${file.path} is missing');
  return _flatten(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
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

  test('no translation is blank', () {
    for (final locale in locales) {
      final json = jsonDecode(
        File('lib/i18n/$locale.i18n.json').readAsStringSync(),
      );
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

      walk(json as Map<String, dynamic>, '');
    }
  });
}
