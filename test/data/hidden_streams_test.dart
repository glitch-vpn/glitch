// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/provider_container.dart';

/// Flutter pauses the listener of a screen another route covers or a tab hides;
/// `ProviderSubscription.pause` is that.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeVpnService vpn;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
  });
  tearDown(() => db.close());

  test(
    'a minute of stats nobody watches leaves one reading to deliver',
    () async {
      final container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      final delivered = <int>[];
      final subscription = container.listen(reportedStatsProvider, (_, next) {
        final stats = next;
        if (stats != null) delivered.add(stats.durationMs);
      });
      await pumpEventQueue();
      vpn.emitStats(VpnStats.now(0, 0, 0));
      await pumpEventQueue();
      delivered.clear();

      subscription.pause();
      for (var second = 1; second <= 60; second++) {
        vpn.emitStats(VpnStats.now(second * 1000, second * 100, second * 1000));
      }
      await pumpEventQueue();
      expect(delivered, isEmpty);

      subscription.resume();
      await pumpEventQueue();
      expect(delivered, [60000]);
    },
  );

  test('statuses nobody watches leave the newest to deliver', () async {
    final container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    final delivered = <VpnStatus>[];
    final subscription = container.listen(reportedStatusProvider, (_, next) {
      if (next != null) delivered.add(next.status);
    });
    await pumpEventQueue();
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();
    delivered.clear();

    subscription.pause();
    vpn.emit(VpnStatus.disconnecting);
    vpn.emit(VpnStatus.disconnected);
    vpn.emit(VpnStatus.connecting);
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();
    subscription.resume();
    await pumpEventQueue();

    expect(delivered, [VpnStatus.connected]);
  });
}
