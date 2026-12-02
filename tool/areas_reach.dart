// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

const _sourceFolders = ['lib', 'test'];

const _packageUriPrefix = 'package:glitch_vpn/';

/// The translations of a locale and the generated code reading them: no file
/// of it is where a screen reads a key.
const _translationsFolder = 'lib/i18n/';

/// A directive naming a file: `import`, `export`, `part` or `part of`, with
/// the configurable URIs that may follow before its semicolon.
final _directive = RegExp(
  r'''^[ \t]*(?:import|export|part(?:[ \t]+of)?)[ \t]+['"]([^'"]+)['"]([^;]*);''',
  multiLine: true,
);

final _quotedUri = RegExp(r'''['"]([^'"]+)['"]''');

/// A member name read after a dot, and the name read right after it:
/// `.settings.reduceMotion.description` gives (settings, reduceMotion) and
/// (reduceMotion, description).
final _memberRead = RegExp(r'\.(\w+)');
final _memberPairRead = RegExp(r'\.(\w+)(?=\.(\w+))');

/// A file that reads slang translations at all: through `t`, `context.t`,
/// `translations`, or a generated node type such as `TranslationsSettingsEn`.
final _readsTranslations = RegExp(
  r'\bt\.\w|\.t\.\w|\btranslations\b|\bTranslations',
);

/// A slang key's annotation, as `title(plural, param=count)`.
final _keyAnnotation = RegExp(r'\(.*$');

/// The Dart files of a repository's `lib` and `test`, who imports whom, and
/// what each reads, found by scanning directives rather than with the
/// analyzer.
class DartSources {
  DartSources._(this._dependentsOf, this._texts);

  factory DartSources.read(String root) {
    final texts = <String, String>{};
    for (final folder in _sourceFolders) {
      final directory = Directory('$root/$folder');
      if (!directory.existsSync()) continue;
      for (final entry in directory.listSync(recursive: true)) {
        if (entry is! File || !entry.path.endsWith('.dart')) continue;
        final path = entry.path
            .replaceAll(r'\', '/')
            .substring(root.replaceAll(r'\', '/').length + 1);
        texts[path] = entry.readAsStringSync(encoding: utf8);
      }
    }
    final dependentsOf = <String, Set<String>>{};
    for (final MapEntry(key: path, value: text) in texts.entries) {
      for (final target in _filesNamedBy(path, text)) {
        if (texts.containsKey(target)) {
          dependentsOf.putIfAbsent(target, () => {}).add(path);
        }
      }
    }
    return DartSources._(dependentsOf, texts);
  }

  /// The files that import, export or take as a part each file.
  final Map<String, Set<String>> _dependentsOf;
  final Map<String, String> _texts;

  /// The test files that are, or reach through imports, any of [files].
  List<String> testsReaching(Iterable<String> files) {
    final reached = <String>{};
    final queue = [
      for (final file in files)
        if (_texts.containsKey(file)) file,
    ];
    while (queue.isNotEmpty) {
      final file = queue.removeLast();
      if (!reached.add(file)) continue;
      queue.addAll(_dependentsOf[file] ?? const {});
    }
    return [
      for (final file in reached)
        if (file.startsWith('test/') && file.endsWith('_test.dart')) file,
    ]..sort();
  }

  /// The files that read any of [keys], each a slang path such as
  /// `settings.reduceMotion.description`.
  ///
  /// Only a file that reads translations at all counts, so a settings model
  /// with a field of the same name is not taken for a screen. A key is read
  /// when the two names at its end come in a row
  /// (`reduceMotion.description`), or when its last name is read in a file
  /// that also reads the name before it (`labels = translations.settings
  /// .reduceMotion`, then `labels.description`).
  List<String> filesReading(Set<String> keys) {
    final keyEnds = [
      for (final key in keys)
        if (key.split('.') case [..., final parent, final leaf])
          (parent: parent, leaf: leaf),
    ];
    if (keyEnds.isEmpty) return const [];
    final reading = <String>[];
    for (final MapEntry(key: path, value: text) in _texts.entries) {
      if (path.startsWith(_translationsFolder)) continue;
      if (!_readsTranslations.hasMatch(text)) continue;
      final members = {
        for (final read in _memberRead.allMatches(text)) read[1]!,
      };
      final pairs = {
        for (final read in _memberPairRead.allMatches(text))
          (parent: read[1]!, leaf: read[2]!),
      };
      final isReading = keyEnds.any(
        (end) =>
            pairs.contains(end) ||
            members.contains(end.parent) && members.contains(end.leaf),
      );
      if (isReading) reading.add(path);
    }
    return reading..sort();
  }
}

Iterable<String> _filesNamedBy(String path, String text) sync* {
  final folder = path.substring(0, path.lastIndexOf('/') + 1);
  for (final directive in _directive.allMatches(text)) {
    final uris = [
      directive[1]!,
      for (final conditional in _quotedUri.allMatches(directive[2]!))
        conditional[1]!,
    ];
    for (final uri in uris) {
      if (uri.startsWith(_packageUriPrefix)) {
        yield 'lib/${uri.substring(_packageUriPrefix.length)}';
      } else if (!uri.contains(':')) {
        yield _resolved(folder, uri);
      }
    }
  }
}

String _resolved(String folder, String relative) {
  final segments = <String>[];
  for (final segment in [...folder.split('/'), ...relative.split('/')]) {
    if (segment.isEmpty || segment == '.') continue;
    if (segment == '..' && segments.isNotEmpty) {
      segments.removeLast();
    } else {
      segments.add(segment);
    }
  }
  return segments.join('/');
}

/// The slang keys whose value differs between [before] and [after], two
/// versions of one `.i18n.json`: a key added, removed or reworded. A version
/// is null for a file that did not exist.
Set<String> changedKeys(String? before, String? after) {
  final earlier = _flattened(before);
  final later = _flattened(after);
  return {
    for (final key in {...earlier.keys, ...later.keys})
      if (earlier[key] != later[key]) key,
  };
}

Map<String, Object?> _flattened(String? json) {
  final flat = <String, Object?>{};
  void walk(String prefix, Object? node) {
    if (node is Map<String, Object?>) {
      for (final MapEntry(:key, :value) in node.entries) {
        final name = key.replaceFirst(_keyAnnotation, '');
        walk(prefix.isEmpty ? name : '$prefix.$name', value);
      }
    } else {
      flat[prefix] = node;
    }
  }

  if (json != null && json.trim().isNotEmpty) walk('', jsonDecode(json));
  return flat;
}
