// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/presentation/tv/tv_server_list.dart'
    show TvAutoRow;
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../support/fake_vpn_service.dart';
import '../../../support/fixtures.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

const _down = LogicalKeyboardKey.arrowDown;

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'down from Auto across providers stays there, and a server the engine '
    'cannot carry is not listed',
    (tester) async {
      await pumpHomeOver(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'Alpha', providerId: 1)],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Remote'),
            servers: [
              savedServer(2, 'Beta', providerId: 2),
              hysteriaServer(3, 'Hy1', providerId: 2),
            ],
          ),
        ],
        selection: const SelectedAllProviders(),
        vpn: FakeVpnService(engines: const {VpnEngine.xray}),
      );
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight, _down, _down]);
      await settleTv(tester);

      expect(focusedSpot(), TvAutoRow.spot.toString());
      expect(find.text('Hy1'), findsNothing);
    },
  );
}
