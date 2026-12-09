// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/features/settings/application/battery_offer.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

void main() {
  test('optimized asks, restricted opens the page, unrestricted depends', () {
    expect(
      batteryOfferFor(state: VpnBatteryState.optimized, xiaomi: false),
      BatteryOffer.exemption,
    );
    expect(
      batteryOfferFor(state: VpnBatteryState.restricted, xiaomi: true),
      BatteryOffer.page,
    );
    expect(
      batteryOfferFor(state: VpnBatteryState.unrestricted, xiaomi: false),
      BatteryOffer.none,
    );
    expect(
      batteryOfferFor(state: VpnBatteryState.unrestricted, xiaomi: true),
      BatteryOffer.appInfo,
    );
    expect(batteryOfferFor(state: null, xiaomi: true), BatteryOffer.none);
  });
}
