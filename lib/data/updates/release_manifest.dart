// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

/// The longest note a release carries, in characters, per locale.
const releaseNoteLimit = 400;

/// The most paragraphs a note is shown in: a note is cut by its characters, and
/// a note of one-character lines would still be hundreds of them.
const releaseNoteParagraphs = 8;

/// The longest a version may be written.
const releaseVersionLength = 32;

/// The most a release's description is read from: a larger answer is not one.
const releaseManifestBytes = 64 * 1024;

/// The public repository on GitHub, shared by every release and asset address.
const releaseRepositoryHost = 'github.com';
const releaseRepositoryPath = '/glitch-vpn/glitch';

final _apkFileName = RegExp(r'^[A-Za-z0-9._-]+\.apk$');
final _sha256Hex = RegExp(r'^[0-9a-fA-F]{64}$');

/// One ABI's APK entry in `release.json`: its asset file name, its SHA-256
/// digest in lower-case hex, and optionally its size in bytes.
class ReleaseApk {
  const ReleaseApk({required this.file, required this.sha256, this.sizeBytes});

  final String file;
  final String sha256;
  final int? sizeBytes;

  /// The size in megabytes for display, or null when `release.json` omitted it.
  int? get sizeMb =>
      sizeBytes == null
          ? null
          : (sizeBytes! / (1024 * 1024)).round().clamp(1, 9999);

  static ReleaseApk? tryParse(Object? raw) {
    if (raw is! Map<String, Object?>) return null;
    final file = raw['file'];
    final sha256 = raw['sha256'];
    if (file is! String ||
        !_apkFileName.hasMatch(file) ||
        file.contains('..')) {
      return null;
    }
    if (sha256 is! String || !_sha256Hex.hasMatch(sha256)) return null;
    final rawSize = raw['size'];
    final sizeBytes = rawSize is int && rawSize > 0 ? rawSize : null;
    return ReleaseApk(
      file: file,
      sha256: sha256.toLowerCase(),
      sizeBytes: sizeBytes,
    );
  }
}

/// The download address of a release asset on GitHub Releases.
Uri? releaseAssetUri(String version, String file) {
  if (!isReleaseVersion(version) ||
      !_apkFileName.hasMatch(file) ||
      file.contains('..')) {
    return null;
  }
  return Uri.https(
    releaseRepositoryHost,
    '$releaseRepositoryPath/releases/download/v$version/$file',
  );
}

/// The address of the description of the release [version], which has passed
/// [isReleaseVersion].
Uri releaseManifestUri(String version) => Uri.https(
  releaseRepositoryHost,
  '$releaseRepositoryPath/releases/download/v$version/release.json',
);

/// What `release.json` says of a release: its version, whether it
/// fixes a security issue, whether Google Play offers it to everyone, the
/// notes in each locale, and the release APKs by ABI.
class ReleaseManifest {
  const ReleaseManifest({
    required this.version,
    required this.security,
    required this.play,
    required this.notes,
    this.apks = const {},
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
    if (version is! String || !isReleaseVersion(version)) return null;

    final notes = <String, String>{};
    final rawNotes = decoded['notes'];
    if (rawNotes is Map<String, Object?>) {
      for (final MapEntry(:key, :value) in rawNotes.entries) {
        if (value is String && value.trim().isNotEmpty) {
          notes[key] = value.trim();
        }
      }
    }

    final apks = <String, ReleaseApk>{};
    final rawApks = decoded['apks'];
    if (rawApks is Map<String, Object?>) {
      for (final MapEntry(:key, :value) in rawApks.entries) {
        final apk = ReleaseApk.tryParse(value);
        if (apk != null) apks[key] = apk;
      }
    }

    return ReleaseManifest(
      version: version,
      security: decoded['security'] == true,
      play: decoded['play'] == true,
      notes: notes,
      apks: apks,
    );
  }

  final String version;
  final bool security;
  final bool play;
  final Map<String, String> notes;
  final Map<String, ReleaseApk> apks;

  /// The first APK matching one of [supportedAbis], in device preference order.
  ReleaseApk? apkForAbis(Iterable<String> supportedAbis) {
    for (final abi in supportedAbis) {
      final match = apks[abi];
      if (match != null) return match;
    }
    return null;
  }

  /// The notes' paragraphs in [languageCode], else in English, else none; each
  /// note is cut at its last whole word within [releaseNoteLimit].
  List<String> paragraphsIn(String languageCode) {
    final text = notes[languageCode] ?? notes['en'];
    if (text == null) return const [];
    return [
      for (final line in _clamped(text).split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ].take(releaseNoteParagraphs).toList();
  }

  /// The notes as a stored text: a JSON map of each locale's note cut to the
  /// budget, read back by [ReleaseManifest.fromStoredNotes].
  String get storedNotes => jsonEncode({
    for (final MapEntry(:key, :value) in notes.entries)
      if (key.length <= 8) key: _clamped(value),
  });

  /// The release a stored notice describes, with the notes [storedNotes] kept;
  /// no notes when the text is not that map.
  static ReleaseManifest fromStoredNotes({
    required String version,
    required bool security,
    String? stored,
  }) {
    final notes = <String, String>{};
    try {
      final decoded = stored == null ? null : jsonDecode(stored);
      if (decoded is Map<String, Object?>) {
        for (final MapEntry(:key, :value) in decoded.entries) {
          if (value is String && value.trim().isNotEmpty) {
            notes[key] = value.trim();
          }
        }
      }
    } on FormatException {
      // A notice from before the notes were kept has none.
    }
    return ReleaseManifest(
      version: version,
      security: security,
      play: true,
      notes: notes,
    );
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

final _semanticVersion = RegExp(
  r'^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)'
  r'(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?'
  r'(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$',
);

/// Whether [version] is a semantic version of a sane length: the only thing
/// the app takes for a version, since it is drawn and put into an address.
bool isReleaseVersion(String version) =>
    version.length <= releaseVersionLength &&
    _semanticVersion.hasMatch(version);

/// Whether [version] is one before a full release, such as a release candidate.
bool isPreReleaseVersion(String version) =>
    _semanticVersion.firstMatch(version)?.group(4) != null;

/// Whether [candidate] is a later release than [running], by semantic
/// versioning's precedence: the numbers in order, a release after its own
/// pre-releases, pre-release identifiers one by one (a number below a word, a
/// shorter run below a longer one), build metadata ignored. Anything that is not
/// a version is never newer.
bool isNewerVersion(String candidate, String running) {
  final newer = _semanticVersion.firstMatch(candidate);
  final current = _semanticVersion.firstMatch(running);
  if (newer == null || current == null) return false;

  for (var place = 1; place <= 3; place++) {
    final a = int.tryParse(newer.group(place)!);
    final b = int.tryParse(current.group(place)!);
    if (a == null || b == null) return false;
    if (a != b) return a > b;
  }
  final newerPre = newer.group(4);
  final currentPre = current.group(4);
  if (newerPre == null || currentPre == null) {
    return newerPre == null && currentPre != null;
  }
  final a = newerPre.split('.');
  final b = currentPre.split('.');
  for (var place = 0; place < a.length && place < b.length; place++) {
    final order = _compareIdentifiers(a[place], b[place]);
    if (order != 0) return order > 0;
  }
  return a.length > b.length;
}

int _compareIdentifiers(String a, String b) {
  final numberA = int.tryParse(a);
  final numberB = int.tryParse(b);
  if (numberA != null && numberB != null) return numberA.compareTo(numberB);
  if (numberA != null) return -1;
  if (numberB != null) return 1;
  return a.compareTo(b);
}
