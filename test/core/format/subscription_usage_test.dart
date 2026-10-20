// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/format/subscription_usage.dart';

void main() {
  group('the tone of an allowance', () {
    for (final (name, used, tone) in const [
      ('just under seven tenths is calm', 69, UsageTone.calm),
      ('seven tenths is nearly spent', 70, UsageTone.nearlySpent),
      ('the whole allowance is spent', 100, UsageTone.spent),
      ('past the cap is spent', 130, UsageTone.spent),
    ]) {
      test(name, () {
        expect(usageToneOf(SubscriptionUsage(used: used, total: 100)), tone);
      });
    }

    test('an unmetered plan is calm however much it carried', () {
      expect(
        usageToneOf(const SubscriptionUsage(used: 1 << 40)),
        UsageTone.calm,
      );
    });
  });

  test('the spent fraction stops at the cap', () {
    expect(const SubscriptionUsage(used: 130, total: 100).fraction, 1.0);
  });
}
