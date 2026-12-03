// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/features/home/application/link_lost.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/provider_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeVpnService vpn;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
  });
  tearDown(() => db.close());

  Future<bool Function()> watchLinkLost() async {
    final container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    container.listen(linkLostProvider, (_, _) {});
    await pumpEventQueue();
    return () => container.read(linkLostProvider);
  }

  Future<void> report(bool? linkUp) async {
    vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: linkUp));
    await pumpEventQueue();
  }

  test(
    'a link that was up and reads down is lost until it is up again',
    () async {
      final lost = await watchLinkLost();
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      await report(true);
      expect(lost(), isFalse);
      await report(false);
      expect(lost(), isTrue);
      await report(true);
      expect(lost(), isFalse);
    },
  );

  test('a link that is not yet probed reads connected', () async {
    final lost = await watchLinkLost();
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();

    await report(null);
    expect(lost(), isFalse);
  });

  test('a link whose first conclusive probe reads down is lost', () async {
    final lost = await watchLinkLost();
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();

    await report(null);
    await report(false);
    expect(lost(), isTrue);
  });

  test('nothing is lost outside a connected session', () async {
    final lost = await watchLinkLost();
    vpn.emit(VpnStatus.connecting);
    await pumpEventQueue();

    await report(true);
    await report(false);
    expect(lost(), isFalse);
  });

  test('a new session does not inherit the last link level', () async {
    final lost = await watchLinkLost();
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();
    await report(false);
    vpn.emit(VpnStatus.disconnected);
    await pumpEventQueue();
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();

    expect(lost(), isFalse);
  });
}
