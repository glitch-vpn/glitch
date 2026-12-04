// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

/// The longest note a release carries, in characters, per locale.
const releaseNoteLimit = 400;

/// The most a release's description is read from: a larger answer is not one.
const releaseManifestBytes = 64 * 1024;

/// What `release.json` says of the latest release: its version, whether it
/// fixes a security issue, whether Google Play offers it to everyone, and the
/// notes in each locale.
class ReleaseManifest {
  const ReleaseManifest({
    required this.version,
    required this.security,
    required this.play,
    required this.notes,
  });

  /// Null when [body] is not a release description.
  static ReleaseManifest? tryParse(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      return null;
    }
    if (decoded is! Map<String, Object?>) return null;

    final version = decoded['version'];
    if (version is! String || _versionNumbers(version) == null) return null;

    final notes = <String, String>{};
    final rawNotes = decoded['notes'];
    if (rawNotes is Map<String, Object?>) {
      for (final MapEntry(:key, :value) in rawNotes.entries) {
        if (value is String && value.trim().isNotEmpty) {
          notes[key] = value.trim();
        }
      }
    }
    return ReleaseManifest(
      version: version,
      security: decoded['security'] == true,
      play: decoded['play'] == true,
      notes: notes,
    );
  }

  final String version;
  final bool security;
  final bool play;
  final Map<String, String> notes;

  /// The notes' paragraphs in [languageCode], else in English, else none; each
  /// note is cut at its last whole word within [releaseNoteLimit].
  List<String> paragraphsIn(String languageCode) {
    final text = notes[languageCode] ?? notes['en'];
    if (text == null) return const [];
    return [
      for (final line in _clamped(text).split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
  }

  static String _clamped(String text) {
    final runes = text.runes.toList();
    if (runes.length <= releaseNoteLimit) return text;
    final cut = String.fromCharCodes(runes.take(releaseNoteLimit - 1));
    final lastSpace = cut.lastIndexOf(RegExp(r'\s'));
    final whole = lastSpace > 0 ? cut.substring(0, lastSpace) : cut;
    return '${whole.trimRight()}…';
  }
}

/// Whether [candidate] is a later release than [running]: their dotted numbers
/// compared in order, a pre-release suffix ignored. A version that is not
/// numbers is never newer.
bool isNewerVersion(String candidate, String running) {
  final newer = _versionNumbers(candidate);
  final current = _versionNumbers(running);
  if (newer == null || current == null) return false;

  for (var place = 0; place < newer.length || place < current.length; place++) {
    final a = place < newer.length ? newer[place] : 0;
    final b = place < current.length ? current[place] : 0;
    if (a != b) return a > b;
  }
  return false;
}

List<int>? _versionNumbers(String version) {
  final core = version.split(RegExp(r'[-+]')).first;
  final numbers = <int>[];
  for (final part in core.split('.')) {
    final number = int.tryParse(part);
    if (number == null || number < 0) return null;
    numbers.add(number);
  }
  return numbers.isEmpty ? null : numbers;
}
