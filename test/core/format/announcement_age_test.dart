// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/format/announcement_age.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

void main() {
  setUpAll(() => GlobalMaterialLocalizations.delegate.load(const Locale('en')));

  final translations = AppLocale.en.translations;
  final now = DateTime(2026, 12, 3, 12);
  String age(DateTime received) => announcementAge(received, now, translations);

  test('reads minutes, hours, Yesterday and days as K46 draws them', () {
    expect(age(DateTime(2026, 12, 3, 11, 59, 30)), 'Just now');
    expect(age(DateTime(2026, 12, 3, 11, 48)), '12 min ago');
    expect(age(DateTime(2026, 12, 3, 10)), '2 h ago');
    expect(age(DateTime(2026, 12, 2, 23)), 'Yesterday');
    expect(age(DateTime(2026, 12, 1, 9)), '2 days ago');
    expect(age(DateTime(2026, 11, 27, 9)), '6 days ago');
  });

  test('reads the day and short month from a week on, the year from another '
      'year', () {
    expect(age(DateTime(2026, 11, 26, 9)), '26 Nov');
    expect(age(DateTime(2025, 11, 28, 9)), '28 Nov 2025');
  });
}
