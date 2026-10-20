// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/format/units.dart';

void main() {
  group('formatting a byte count', () {
    test('writes a whole number without its decimal', () {
      expect(formatBytes(20 * 1024 * 1024 * 1024), '20 GB');
    });

    test('keeps a tenth that is not a zero', () {
      expect(formatBytes((7.2 * 1024 * 1024 * 1024).round()), '7.2 GB');
    });

    test('drops the tenth at a hundred and above', () {
      expect(formatBytes(429 * 1024 + 100), '429 KB');
    });

    test('counts bytes below a kilobyte whole', () {
      expect(formatBytes(512), '512 B');
    });
  });
}
