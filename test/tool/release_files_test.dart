// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/updates/release_manifest.dart';

import '../../tool/release_files.dart';

String _notes({
  String version = '1.2.3',
  Object security = false,
  Object play = false,
  Map<String, Object?>? notes,
}) => jsonEncode({
  'version': version,
  'security': security,
  'play': play,
  'notes':
      notes ??
      {
        for (final locale in playLocaleByNotesLocale.keys)
          locale: 'Notes $locale.',
      },
});

final _sums = {
  'Glitch-1.2.3-armeabi-v7a.apk': '01' * 32,
  'Glitch-1.2.3-arm64-v8a.apk': '02' * 32,
  'Glitch-1.2.3-x86_64.apk': '03' * 32,
  'Glitch-1.2.3-universal.apk': '04' * 32,
};

final _sizes = {
  'Glitch-1.2.3-armeabi-v7a.apk': 30 * 1024 * 1024,
  'Glitch-1.2.3-arm64-v8a.apk': 31 * 1024 * 1024,
  'Glitch-1.2.3-x86_64.apk': 32 * 1024 * 1024,
};

final _sources = {
  'glitch': {'tag': 'v1.2.3-rc.1', 'commit': 'ab' * 20},
  'glitch_vpn_core_plugin': {'tag': 'v2.3.4', 'commit': 'cd' * 20},
  'libglitchcore': {'tag': 'v3.4.5', 'commit': 'ef' * 20},
};

void main() {
  test('parses the sums sha256sum writes', () {
    final hash = 'ab' * 32;
    expect(
      parseSha256Sums('$hash  Glitch-1.2.3.exe\n$hash *other.apk\nnoise\n'),
      {'Glitch-1.2.3.exe': hash, 'other.apk': hash},
    );
  });

  test(
    'release.json carries the notes, the flags and each APK hash and size',
    () {
      final json = ReleaseNotes.parse(
        _notes(security: true),
      ).releaseJson(_sums, _sizes);
      expect(json['version'], '1.2.3');
      expect(json['security'], true);
      expect(json['play'], false);
      expect((json['notes'] as Map)['ru'], 'Notes ru.');
      final apks = json['apks'] as Map;
      expect(apks.keys, ['armeabi-v7a', 'arm64-v8a', 'x86_64']);
      expect((apks['arm64-v8a'] as Map)['file'], 'Glitch-1.2.3-arm64-v8a.apk');
      expect(
        (apks['arm64-v8a'] as Map)['sha256'],
        _sums['Glitch-1.2.3-arm64-v8a.apk'],
      );
      expect(
        (apks['arm64-v8a'] as Map)['size'],
        _sizes['Glitch-1.2.3-arm64-v8a.apk'],
      );
    },
  );

  test('an APK without a sum or size fails the release', () {
    final notes = ReleaseNotes.parse(_notes());
    expect(
      () => notes.releaseJson({}, _sizes),
      throwsA(isA<ReleaseNotesException>()),
    );
    expect(
      () => notes.releaseJson(_sums, {}),
      throwsA(isA<ReleaseNotesException>()),
    );
  });

  test('reads APK sizes from disk and from a previous release.json', () {
    final dir = Directory.systemTemp.createTempSync('release_sizes_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    File(
      '${dir.path}/Glitch-1.2.3-arm64-v8a.apk',
    ).writeAsBytesSync([1, 2, 3, 4]);

    expect(readApkSizes(dir, _sums.keys), {'Glitch-1.2.3-arm64-v8a.apk': 4});

    final previous = jsonEncode(
      ReleaseNotes.parse(_notes()).releaseJson(_sums, _sizes),
    );
    expect(parseApkSizesFromReleaseJson(previous), _sizes);
  });

  test('the body leads with English and lists the other languages', () {
    final body = ReleaseNotes.parse(_notes()).body();
    expect(body, startsWith('Notes en.'));
    expect(body, contains('### Русский\n\nNotes ru.'));
    expect(body, contains('### Deutsch\n\nNotes de.'));
  });

  test('a candidate says so in every language, above the notes', () {
    final notes = ReleaseNotes.parse(_notes());
    final body = notes.body(candidate: true);
    expect(body, startsWith('This is a release candidate'));
    for (final address in [
      'https://t.me/glitch_vpn_client',
      'https://github.com/glitch-vpn/glitch/issues',
    ]) {
      expect(
        address.allMatches(body),
        hasLength(playLocaleByNotesLocale.length),
      );
    }
    expect(notes.body(), isNot(contains('candidate')));
  });

  test('the source section links all three tags and names their commits', () {
    final section = releaseSourceSection(
      jsonEncode(_sources),
      appTag: 'v1.2.3-rc.1',
    );
    expect(section, startsWith('\n### Corresponding source\n'));
    expect(
      section,
      contains(
        '- Glitch [v1.2.3-rc.1]'
        '(https://github.com/glitch-vpn/glitch/tree/v1.2.3-rc.1) (`${'ab' * 20}`)',
      ),
    );
    expect(
      section,
      contains(
        '- glitch_vpn_core [v2.3.4]'
        '(https://github.com/glitch-vpn/glitch_vpn_core_plugin/tree/v2.3.4) (`${'cd' * 20}`)',
      ),
    );
    expect(
      section,
      contains(
        '- libglitchcore [v3.4.5]'
        '(https://github.com/glitch-vpn/libglitchcore/tree/v3.4.5) (`${'ef' * 20}`)',
      ),
    );
    expect(section, contains('`Glitch-1.2.3-rc.1-sources.tar.gz`'));
  });

  test('the source section requires the release tag and every component', () {
    expect(
      () => releaseSourceSection(jsonEncode(_sources), appTag: 'v1.2.3'),
      throwsA(isA<ReleaseNotesException>()),
    );
    final incomplete = Map.of(_sources)..remove('libglitchcore');
    expect(
      () => releaseSourceSection(jsonEncode(incomplete), appTag: 'v1.2.3-rc.1'),
      throwsA(isA<ReleaseNotesException>()),
    );
  });

  group('refuses a source that', () {
    void rejects(String why, String source) => test(
      why,
      () => expect(
        () => ReleaseNotes.parse(source),
        throwsA(isA<ReleaseNotesException>()),
      ),
    );

    rejects('is not JSON', 'nope');
    rejects('has a malformed version', _notes(version: '1.2'));
    rejects('has a non-boolean security flag', _notes(security: 'yes'));
    rejects('has a non-boolean play flag', _notes(play: 1));
    rejects('lacks a locale', _notes(notes: {'en': 'Only English.'}));
    rejects(
      'has an unknown locale',
      _notes(
        notes: {
          ...{for (final l in playLocaleByNotesLocale.keys) l: 'x'},
          'fr': 'x',
        },
      ),
    );
    rejects(
      'has a note over the limit',
      _notes(
        notes: {
          for (final l in playLocaleByNotesLocale.keys)
            l: 'x' * (maxNoteLength + 1),
        },
      ),
    );
  });

  test('release.json names the files the workflow publishes', () {
    final workflow = File('.github/workflows/release.yml').readAsStringSync();
    final installer = File('installer/inno/glitch_vpn.iss').readAsStringSync();
    expect(workflow, contains('dist/apk/Glitch-\${VERSION}-\${abi}.apk'));
    expect(workflow, contains('dist/apk/Glitch-\${VERSION}-universal.apk'));
    expect(workflow, contains('dist/aab/Glitch-\${VERSION}.aab'));
    expect(workflow, contains('dist/Glitch-\${VERSION}.exe'));
    expect(workflow, contains('build/installers/inno/Glitch-setup.exe'));
    expect(workflow, contains('--title "Glitch \$VERSION"'));
    expect(installer, contains('OutputBaseFilename=Glitch-setup'));

    final manifest = ReleaseManifest.tryParse(
      jsonEncode(ReleaseNotes.parse(_notes()).releaseJson(_sums, _sizes)),
    );
    final apk = manifest!.apks['arm64-v8a']!;
    expect(apk.file, 'Glitch-1.2.3-arm64-v8a.apk');
    expect(
      releaseAssetUri('1.2.3', apk.file),
      Uri.parse(
        'https://github.com/glitch-vpn/glitch/releases/download/v1.2.3/Glitch-1.2.3-arm64-v8a.apk',
      ),
    );
  });

  test('writes the body, release.json and a changelog per Play locale', () {
    final out = Directory.systemTemp.createTempSync('release_files_test');
    addTearDown(() => out.deleteSync(recursive: true));
    const releaseVersion = '1.2.3-rc.1';
    writeReleaseFiles(
      ReleaseNotes.parse(_notes()),
      _sums.map(
        (file, hash) =>
            MapEntry(file.replaceFirst('1.2.3', releaseVersion), hash),
      ),
      _sizes.map(
        (file, size) =>
            MapEntry(file.replaceFirst('1.2.3', releaseVersion), size),
      ),
      out,
      releaseVersion: releaseVersion,
      sourceSection: releaseSourceSection(
        jsonEncode(_sources),
        appTag: 'v$releaseVersion',
      ),
    );

    final body = File('${out.path}/body.md').readAsStringSync();
    expect(body, startsWith('This is a release candidate'));
    expect(body, contains('Notes de.\n\n### Corresponding source'));
    final release = ReleaseManifest.tryParse(
      File('${out.path}/release.json').readAsStringSync(),
    );
    expect(release!.version, releaseVersion);
    expect(
      release.apks['arm64-v8a']!.file,
      'Glitch-$releaseVersion-arm64-v8a.apk',
    );
    for (final entry in playLocaleByNotesLocale.entries) {
      expect(
        File(
          '${out.path}/fastlane/metadata/android/${entry.value}/changelogs/default.txt',
        ).readAsStringSync(),
        'Notes ${entry.key}.\n',
      );
    }
  });
}
