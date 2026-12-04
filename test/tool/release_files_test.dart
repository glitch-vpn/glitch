// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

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
  'GlitchVPN-1.2.3-armeabi-v7a.apk': '01' * 32,
  'GlitchVPN-1.2.3-arm64-v8a.apk': '02' * 32,
  'GlitchVPN-1.2.3-x86_64.apk': '03' * 32,
};

void main() {
  test('parses the sums sha256sum writes', () {
    final hash = 'ab' * 32;
    expect(
      parseSha256Sums('$hash  GlitchVPN-1.2.3.exe\n$hash *other.apk\nnoise\n'),
      {'GlitchVPN-1.2.3.exe': hash, 'other.apk': hash},
    );
  });

  test('release.json carries the notes, the flags and each APK hash', () {
    final json = ReleaseNotes.parse(_notes(security: true)).releaseJson(_sums);
    expect(json['version'], '1.2.3');
    expect(json['security'], true);
    expect(json['play'], false);
    expect((json['notes'] as Map)['ru'], 'Notes ru.');
    final apks = json['apks'] as Map;
    expect(apks.keys, ['armeabi-v7a', 'arm64-v8a', 'x86_64']);
    expect((apks['arm64-v8a'] as Map)['file'], 'GlitchVPN-1.2.3-arm64-v8a.apk');
    expect(
      (apks['arm64-v8a'] as Map)['sha256'],
      _sums['GlitchVPN-1.2.3-arm64-v8a.apk'],
    );
  });

  test('an APK without a sum fails the release', () {
    final notes = ReleaseNotes.parse(_notes());
    expect(() => notes.releaseJson({}), throwsA(isA<ReleaseNotesException>()));
  });

  test('the body leads with English and lists the other languages', () {
    final body = ReleaseNotes.parse(_notes()).body();
    expect(body, startsWith('Notes en.'));
    expect(body, contains('### Русский\n\nNotes ru.'));
    expect(body, contains('### Deutsch\n\nNotes de.'));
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

  test('writes the body, release.json and a changelog per Play locale', () {
    final out = Directory.systemTemp.createTempSync('release_files_test');
    addTearDown(() => out.deleteSync(recursive: true));
    writeReleaseFiles(ReleaseNotes.parse(_notes()), _sums, out);

    expect(File('${out.path}/body.md').existsSync(), isTrue);
    final json =
        jsonDecode(File('${out.path}/release.json').readAsStringSync()) as Map;
    expect(json['version'], '1.2.3');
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
