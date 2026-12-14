// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/features/connection_info/application/record_ring.dart';

/// The goldens never fill the ring and clear it, so they cannot see a cleared
/// line still held.
void main() {
  test('clear drops the entries it held', () {
    final ring = RecordRing<Object>(2);
    ring.add(Object());
    expect(ring.retainsEntries, isTrue);
    ring.clear();
    expect(ring.length, 0);
    expect(ring.toList(), isEmpty);
    expect(ring.retainsEntries, isFalse);
  });
}
