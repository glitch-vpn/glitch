// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/format/units.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

final _en = AppLocale.en.translations.notification.units;

void main() {
  group('formatting a byte count', () {
    test('writes a whole number without its decimal', () {
      expect(formatBytes(20 * 1024 * 1024 * 1024, _en), '20 GB');
    });

    test('keeps a tenth that is not a zero', () {
      expect(formatBytes((7.2 * 1024 * 1024 * 1024).round(), _en), '7.2 GB');
    });

    test('drops the tenth at a hundred and above', () {
      expect(formatBytes(429 * 1024 + 100, _en), '429 KB');
    });

    test('counts bytes below a kilobyte whole', () {
      expect(formatBytes(512, _en), '512 B');
    });

    test('names the units in the locale in force', () async {
      final ru = (await AppLocale.ru.build()).notification.units;

      expect(formatBytes(3 * 1024 * 1024, ru), '3 ${ru.megabytes}');
      expect(ru.megabytes, isNot(_en.megabytes));
    });
  });

  group('an allowance against its cap', () {
    const gigabyte = 1024 * 1024 * 1024;

    test('is written in the unit of the cap', () {
      final figures = formatBytesAgainst(
        (2.3 * gigabyte).round(),
        30 * gigabyte,
        _en,
      );

      expect((figures.used, figures.limit, figures.unit), ('2.3', '30', 'GB'));
    });

    test('keeps a small allowance in the unit of the cap', () {
      final figures = formatBytesAgainst(512 * 1024, 20 * gigabyte, _en);

      expect(figures.used, '0');
    });

    test('names the unit in the language in force', () async {
      final ru = (await AppLocale.ru.build()).notification.units;

      expect(
        formatBytesAgainst(gigabyte, 20 * gigabyte, ru).unit,
        ru.gigabytes,
      );
    });
  });
}
