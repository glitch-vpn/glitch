// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/format/day_and_month_name.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

void main() {
  setUpAll(() => GlobalMaterialLocalizations.delegate.load(const Locale('en')));

  test('names the month in each language, the day first in English', () async {
    final day = DateTime(2026, 12, 4);
    final expected = {
      AppLocale.en: '4 December',
      AppLocale.ru: '4 декабря',
      AppLocale.de: '4. Dezember',
      AppLocale.es: '4 de diciembre',
      AppLocale.tr: '4 Aralık',
      AppLocale.zh: '12月4日',
    };
    for (final MapEntry(key: locale, value: text) in expected.entries) {
      expect(formatDayAndMonthName(day, await locale.build()), text);
    }
  });
}
