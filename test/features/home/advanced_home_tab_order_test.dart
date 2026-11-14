// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/side_rail.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/presentation/servers_table.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tab_order.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the advanced home finishes its table before its details', (
    tester,
  ) async {
    await pumpHome(
      tester,
      mode: ShellMode.desktopAdvanced,
      overrides: homeOverrides(
        db: inMemoryStore(),
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A'), savedServer(2, 'B')],
          ),
        ],
      ),
    );

    final stops =
        (await tabRound(
          tester,
        )).where((stop) => stop.elementOf<GlitchSideRail>() == null).toList();

    final owners = [
      for (final stop in stops)
        stop.elementOf<ServersTable>() != null
            ? 'table'
            : stop.elementOf<ConnectButton>() != null
            ? 'details'
            : 'other',
    ];
    expect(owners.toSet(), containsAll(['table', 'details']));
    expectEachOwnerFinished(owners);

    expectContainedStopsFollow([
      for (final stop in stops)
        if (stop.elementOf<ServersTable>() != null) stop,
    ]);
  });
}
