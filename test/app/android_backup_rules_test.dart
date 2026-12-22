// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every domain `FullBackup` names. Android copies each apart: excluding `root`
/// leaves the others in.
const _domains = {
  'root',
  'file',
  'database',
  'sharedpref',
  'external',
  'device_root',
  'device_file',
  'device_database',
  'device_sharedpref',
};

void main() {
  final rules =
      File(
        'android/app/src/main/res/xml/data_extraction_rules.xml',
      ).readAsStringSync();

  test('the manifest turns backup off and names the rules', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:fullBackupContent="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
  });

  for (final section in ['cloud-backup', 'device-transfer']) {
    test('$section takes nothing of the app', () {
      final body =
          RegExp(
            '<$section>(.*?)</$section>',
            dotAll: true,
          ).firstMatch(rules)![1]!;
      final excluded = {
        for (final match in RegExp(
          r'<exclude domain="(\w+)" />',
        ).allMatches(body))
          match[1]!,
      };
      expect(excluded, _domains);
      expect(body, isNot(contains('<include')));
    });
  }
}
