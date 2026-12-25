// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// Writes what a release publishes from its notes source, `releases/<version>.json`:
//
//   body.md                                         the GitHub release's body
//   release.json                                    the asset the app's update check reads
//   fastlane/metadata/android/<locale>/changelogs/default.txt   Play's «What's new»
//
//   dart run tool/release_files.dart --tag v0.5.0 --notes releases/0.5.0.json \
//       --sums dist/SHA256SUMS.txt --sources release-sources.json --out dist/release-files

import 'dart:convert';
import 'dart:io';

/// The notes' locale codes (the slang locales) and the Play Console locale each is published under.
const playLocaleByNotesLocale = {
  'en': 'en-US',
  'ru': 'ru-RU',
  'tr': 'tr-TR',
  'zh': 'zh-CN',
  'es': 'es-ES',
  'de': 'de-DE',
};

const _languageNames = {
  'en': 'English',
  'ru': 'Русский',
  'tr': 'Türkçe',
  'zh': '中文',
  'es': 'Español',
  'de': 'Deutsch',
};

const _telegramGroup = 'https://t.me/glitch_vpn_client';
const _issues = 'https://github.com/glitch-vpn/glitch/issues';

/// What a candidate's page says above the notes of [version], which it shares
/// with the final.
Map<String, String> _candidateNotes(String version) => {
  'en':
      'This is a release candidate, published for testing before version $version. '
      'Report problems in the [Telegram group]($_telegramGroup) or as an [issue on GitHub]($_issues).',
  'ru':
      'Это релиз-кандидат: его проверяют перед выходом версии $version. '
      'О проблемах пишите в [группу Telegram]($_telegramGroup) или в [Issues на GitHub]($_issues).',
  'tr':
      'Bu bir sürüm adayıdır; $version sürümünden önce test için yayımlanır. '
      "Sorunları [Telegram grubunda]($_telegramGroup) veya [GitHub Issues'ta]($_issues) bildirin.",
  'zh':
      '这是候选版本，在 $version 正式发布前供测试使用。'
      '如遇问题，请在 [Telegram 群组]($_telegramGroup)或 [GitHub Issues]($_issues) 中反馈。',
  'es':
      'Esta es una versión candidata, publicada para pruebas antes de la $version. '
      'Informa de los problemas en el [grupo de Telegram]($_telegramGroup) o en [GitHub Issues]($_issues).',
  'de':
      'Dies ist ein Release Candidate zum Testen vor Version $version. '
      'Probleme bitte in der [Telegram-Gruppe]($_telegramGroup) oder als [Issue auf GitHub]($_issues) melden.',
};

/// The longest note, in characters, the app's window and Play's field show without cutting.
const maxNoteLength = 400;

const _apkAbis = ['armeabi-v7a', 'arm64-v8a', 'x86_64'];

const _sourceRepositories = {
  'glitch': 'Glitch',
  'glitch_vpn_core_plugin': 'glitch_vpn_core',
  'libglitchcore': 'libglitchcore',
};

class ReleaseNotesException implements Exception {
  ReleaseNotesException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ReleaseNotes {
  ReleaseNotes._(this.version, this.security, this.play, this.notes);

  /// Reads and validates a notes source; throws [ReleaseNotesException] naming what is wrong.
  factory ReleaseNotes.parse(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error) {
      throw ReleaseNotesException('Notes are not JSON: ${error.message}');
    }
    if (decoded is! Map<String, Object?>) {
      throw ReleaseNotesException('Notes must be a JSON object');
    }
    final version = decoded['version'];
    if (version is! String || !RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version)) {
      throw ReleaseNotesException('"version" must be like 1.2.3');
    }
    final security = decoded['security'];
    final play = decoded['play'];
    if (security is! bool) {
      throw ReleaseNotesException('"security" must be true or false');
    }
    if (play is! bool) {
      throw ReleaseNotesException('"play" must be true or false');
    }
    final rawNotes = decoded['notes'];
    if (rawNotes is! Map<String, Object?>) {
      throw ReleaseNotesException('"notes" must map each locale to its text');
    }
    final extra = rawNotes.keys.toSet().difference(
      playLocaleByNotesLocale.keys.toSet(),
    );
    if (extra.isNotEmpty) {
      throw ReleaseNotesException(
        '"notes" has unknown locales: ${extra.join(', ')}',
      );
    }
    final notes = <String, String>{};
    for (final locale in playLocaleByNotesLocale.keys) {
      final text = rawNotes[locale];
      if (text is! String || text.trim().isEmpty) {
        throw ReleaseNotesException('"notes.$locale" is missing');
      }
      final trimmed = text.trim();
      if (trimmed.runes.length > maxNoteLength) {
        throw ReleaseNotesException(
          '"notes.$locale" is ${trimmed.runes.length} characters; the limit is $maxNoteLength',
        );
      }
      notes[locale] = trimmed;
    }
    return ReleaseNotes._(version, security, play, notes);
  }

  final String version;
  final bool security;

  /// Whether Google Play offers this version to everyone yet.
  final bool play;
  final Map<String, String> notes;

  /// The GitHub release's body: English first, then the other languages. A
  /// [candidate]'s says in each that it is one, and where to report problems.
  String body({bool candidate = false}) {
    final candidateNotes = candidate ? _candidateNotes(version) : null;
    final buffer = StringBuffer();
    for (final locale in playLocaleByNotesLocale.keys) {
      if (locale != 'en') {
        buffer
          ..writeln()
          ..writeln('### ${_languageNames[locale]}')
          ..writeln();
      }
      if (candidateNotes != null) {
        buffer
          ..writeln(candidateNotes[locale])
          ..writeln();
      }
      buffer.writeln(notes[locale]);
    }
    return buffer.toString();
  }

  /// `release.json`: [apkSha256ByFile] is each release APK's file name and its
  /// SHA-256, and [apkSizeByFile] is each APK's byte size.
  Map<String, Object?> releaseJson(
    Map<String, String> apkSha256ByFile,
    Map<String, int> apkSizeByFile, {
    String? releaseVersion,
  }) {
    final publishedVersion = releaseVersion ?? version;
    final apks = <String, Object?>{};
    for (final abi in _apkAbis) {
      // The name `.github/workflows/release.yml` gives the APK; the app reads
      // `file` from release.json.
      final file = 'Glitch-$publishedVersion-$abi.apk';
      final sha256 = apkSha256ByFile[file];
      if (sha256 == null) {
        throw ReleaseNotesException('No SHA-256 for $file');
      }
      final size = apkSizeByFile[file];
      if (size == null || size <= 0) {
        throw ReleaseNotesException('No size for $file');
      }
      apks[abi] = {'file': file, 'sha256': sha256, 'size': size};
    }
    return {
      'version': publishedVersion,
      'security': security,
      'play': play,
      'notes': notes,
      'apks': apks,
    };
  }
}

/// Reads `sha256sum` output: `<hex>  <file>` per line.
Map<String, String> parseSha256Sums(String sums) {
  final result = <String, String>{};
  for (final line in const LineSplitter().convert(sums)) {
    final match = RegExp(
      r'^([0-9a-fA-F]{64}) [ *](.+)$',
    ).firstMatch(line.trim());
    if (match != null) result[match.group(2)!] = match.group(1)!.toLowerCase();
  }
  return result;
}

/// Reads each APK's byte size from [apksDir] for the files named in [sums].
Map<String, int> readApkSizes(Directory apksDir, Iterable<String> files) {
  final result = <String, int>{};
  for (final name in files) {
    final file = File('${apksDir.path}/$name');
    if (file.existsSync()) {
      final length = file.lengthSync();
      if (length > 0) result[name] = length;
    }
  }
  return result;
}

/// Reads previously published APK byte sizes from an existing `release.json`
/// (used when `play-available` rewrites `release.json` without downloading the
/// APKs).
Map<String, int> parseApkSizesFromReleaseJson(String source) {
  final result = <String, int>{};
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException {
    return result;
  }
  if (decoded is! Map<String, Object?>) return result;
  final apks = decoded['apks'];
  if (apks is! Map<String, Object?>) return result;
  for (final value in apks.values) {
    if (value is! Map<String, Object?>) continue;
    final file = value['file'];
    final size = value['size'];
    if (file is String && size is int && size > 0) {
      result[file] = size;
    }
  }
  return result;
}

String releaseSourceSection(String source, {required String appTag}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException {
    throw ReleaseNotesException('Release sources must be JSON');
  }
  if (decoded is! Map<String, Object?>) {
    throw ReleaseNotesException(
      'Release sources must map repositories to revisions',
    );
  }

  final section = StringBuffer('\n### Corresponding source\n\n');
  final releaseTag = RegExp(r'^v[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.]+)?$');
  final gitCommit = RegExp(r'^[0-9a-f]{40}$');
  for (final MapEntry(key: repository, value: name)
      in _sourceRepositories.entries) {
    if (decoded[repository] case {
      'tag': final String tag,
      'commit': final String commit,
    } when releaseTag.hasMatch(tag) && gitCommit.hasMatch(commit)) {
      if (repository == 'glitch' && tag != appTag) {
        throw ReleaseNotesException(
          'Source archive is for $tag, the tag is $appTag',
        );
      }
      section.writeln(
        '- $name [$tag](https://github.com/glitch-vpn/$repository/tree/$tag) (`$commit`)',
      );
    } else {
      throw ReleaseNotesException(
        'Release sources lack a valid tag and commit for $repository',
      );
    }
  }
  section.writeln(
    '\nThe sources are included in `Glitch-${appTag.substring(1)}-sources.tar.gz`.',
  );
  return section.toString();
}

/// Writes the three outputs under [outDir].
void writeReleaseFiles(
  ReleaseNotes notes,
  Map<String, String> sums,
  Map<String, int> sizes,
  Directory outDir, {
  String? releaseVersion,
  String? sourceSection,
}) {
  File('${outDir.path}/body.md')
    ..createSync(recursive: true)
    ..writeAsStringSync(
      '${notes.body(candidate: releaseVersion?.contains('-rc.') ?? false)}'
      '${sourceSection ?? ''}',
    );
  final release = notes.releaseJson(
    sums,
    sizes,
    releaseVersion: releaseVersion,
  );
  File('${outDir.path}/release.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(release)}\n',
  );
  playLocaleByNotesLocale.forEach((locale, playLocale) {
    File(
        '${outDir.path}/fastlane/metadata/android/$playLocale/changelogs/default.txt',
      )
      ..createSync(recursive: true)
      ..writeAsStringSync('${notes.notes[locale]}\n');
  });
}

void main(List<String> args) {
  final options = <String, String>{};
  for (var i = 0; i + 1 < args.length; i += 2) {
    options[args[i]] = args[i + 1];
  }
  final tag = options['--tag'];
  final notesPath = options['--notes'];
  final sumsPath = options['--sums'];
  final out = options['--out'];
  final previousPath = options['--previous'];
  final sourcesPath = options['--sources'];
  if (tag == null || notesPath == null || sumsPath == null || out == null) {
    stderr.writeln(
      'usage: release_files.dart --tag vX.Y.Z --notes <file> --sums <file> [--sources <file>] [--previous <release.json>] --out <dir>',
    );
    exit(64);
  }
  try {
    final notesFile = File(notesPath);
    if (!notesFile.existsSync()) {
      throw ReleaseNotesException(
        'No release notes at $notesPath: add releases/<version>.json',
      );
    }
    final notes = ReleaseNotes.parse(notesFile.readAsStringSync());
    // A pre-release tag (`v0.5.0-rc.1`) carries the notes of its base version.
    final releaseVersion = tag.substring(1);
    if (notes.version != releaseVersion.split('-').first) {
      throw ReleaseNotesException(
        'Notes are for ${notes.version}, the tag is $tag',
      );
    }
    final sumsFile = File(sumsPath);
    final sums = parseSha256Sums(sumsFile.readAsStringSync());
    final sizes =
        previousPath != null
            ? parseApkSizesFromReleaseJson(
              File(previousPath).readAsStringSync(),
            )
            : readApkSizes(sumsFile.parent, sums.keys);
    writeReleaseFiles(
      notes,
      sums,
      sizes,
      Directory(out),
      releaseVersion: releaseVersion,
      sourceSection:
          sourcesPath == null
              ? null
              : releaseSourceSection(
                File(sourcesPath).readAsStringSync(),
                appTag: tag,
              ),
    );
  } on ReleaseNotesException catch (error) {
    stderr.writeln(error);
    exit(1);
  }
}
