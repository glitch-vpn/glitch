// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenTelevisionVariants.entries) {
    testWidgets('TV1 Home, not connected, ${variant.key}', (tester) async {
      await pumpHome(
        tester,
        mode: goldenTelevision,
        variant: variant.value,
        overrides: homeOverrides(
          db: inMemoryStore(),
          vpn: FakeVpnService(),
          groups: [
            ProviderWithServers(
              provider: manualProvider,
              servers: [savedServer(1, 'Amsterdam 1', countryCode: 'nl')],
            ),
          ],
        ),
      );

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/tv_home_tv1_${variant.key}.png'),
      );
    });
  }
}
