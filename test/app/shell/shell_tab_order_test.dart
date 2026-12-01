// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/bottom_bar.dart';
import 'package:glitch_vpn/app/shell/glitch_top_bar.dart';
import 'package:glitch_vpn/app/shell/side_rail.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tab_order.dart';

enum _Region { topBar, rail, page, bottomBar }

_Region _regionOf(TabStop stop) {
  if (stop.elementOf<GlitchTopBar>() != null) return _Region.topBar;
  if (stop.elementOf<GlitchSideRail>() != null) return _Region.rail;
  if (stop.elementOf<GlitchBottomBar>() != null) return _Region.bottomBar;
  return _Region.page;
}

/// What no golden shows: Tab finishes the top bar, then the rail, then the page,
/// and the phone's bottom bar comes after its page.
void main() {
  setUpAll(loadAppFonts);

  const regionOrder = {
    ShellMode.mobile: [_Region.topBar, _Region.page, _Region.bottomBar],
    // The pill stands in the band, which comes first; Add, QR, the bell and the
    // page's own controls follow it.
    ShellMode.tablet: [_Region.bottomBar, _Region.page],
    ShellMode.desktopSimple: [_Region.topBar, _Region.rail, _Region.page],
    ShellMode.desktopAdvanced: [_Region.topBar, _Region.rail, _Region.page],
  };

  // The television has no Tab: its D-pad moves by spot (tv_shell_test.dart).
  for (final mode in ShellMode.values.where((mode) => !mode.isTelevision)) {
    testWidgets('the ${mode.name} home takes its regions one after another', (
      tester,
    ) async {
      await pumpHome(
        tester,
        mode: mode,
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

      final regions = [
        for (final stop in await tabRound(tester)) _regionOf(stop),
      ];
      final visited = <_Region>[
        for (final (index, region) in regions.indexed)
          if (index == 0 || region != regions[index - 1]) region,
      ];

      expect(visited, regionOrder[mode]);
    });
  }
}
