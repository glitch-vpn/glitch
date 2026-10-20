// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/utils/timestamp_format.dart';

void main() {
  group('formatting a timestamp', () {
    test('reads day, month, year, hour and minute in order', () {
      expect(formatTimestamp(DateTime(2026, 8, 2, 14, 1)), '02.08.2026 14:01');
    });

    test('pads a single-digit day, month, hour and minute', () {
      expect(formatTimestamp(DateTime(2026, 1, 5, 9, 3)), '05.01.2026 09:03');
    });

    test('leaves a value already in local time untouched', () {
      // The card converts a UTC instant with toLocal() before it gets here, so
      // a non-UTC value passes through with its own fields — which is what keeps
      // a golden that seeds one independent of the machine's zone.
      final local = DateTime(2026, 12, 31, 23, 59);
      expect(local.isUtc, isFalse);
      expect(formatTimestamp(local), '31.12.2026 23:59');
    });
  });

  group('formatting part of a moment', () {
    test('reads the time as padded hour and minute', () {
      expect(formatTime(DateTime(2026, 8, 2, 9, 3)), '09:03');
    });

    test('reads the date without a time', () {
      expect(formatDate(DateTime(2026, 8, 2, 9, 3)), '02.08.2026');
    });

    test('reads a day and a month', () {
      expect(formatDayAndMonth(DateTime(2026, 8, 2)), '02.08');
    });

    test('reads a month and a year', () {
      expect(formatMonthAndYear(DateTime(2027, 2, 3)), '02.2027');
    });
  });
}
