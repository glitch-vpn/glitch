// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_info_page.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_values.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';

/// A queue of stats readings replayed over the first frames back is what a
/// golden cannot see.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('the counters show the newest reading in the first frame back', (
    tester,
  ) async {
    final vpn = FakeVpnService();
    await pumpScreen(
      tester,
      const ConnectionInfoPage(
        selection: ConnectionSelection(balancerSelected: true),
      ),
      overrides: inspectorOverrides(vpn),
      // The page's pushed screens hold indefinite animations.
      settle: false,
      // The route change has to land for the card to be rebuilt on return.
      tickersEnabled: true,
    );
    vpn.emit(VpnStatus.connected);
    await pumpFrames(tester);
    vpn.emitStats(VpnStats.now(1000, 100, 1000));
    await pumpFrames(tester);

    String shown() => tester
        .widgetList<SessionFigure>(find.byType(SessionFigure))
        .map((figure) => figure.text)
        .join(' ');
    final before = shown();

    await tester.tap(find.text('Routing Inspector'));
    await pumpFrames(tester);

    for (var second = 2; second <= 61; second++) {
      vpn.emitStats(VpnStats.now(second * 1000, second * 100, second * 1000));
    }
    await pumpFrames(tester);

    await tester.tap(find.byIcon(const AppIcons().collapse));
    final frames = <String>[];
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      frames.add(shown());
    }

    expect(before, isNot(frames.last));
    expect(frames.toSet(), hasLength(1), reason: '$frames');
    expect(frames.first, contains('1m 1s'));
  });
}
