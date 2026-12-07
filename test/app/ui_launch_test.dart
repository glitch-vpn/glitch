// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/system_start.dart';
import 'package:glitch_vpn/app/ui_launch.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/host_says.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeVpnService vpn;
  late ProviderContainer container;
  late UiLaunchGate gate;
  var calls = 0;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
    gate = UiLaunchGate();
    calls = 0;
    container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    addTearDown(() => uiLaunchChannel.setMethodCallHandler(null));
  });

  AutomaticConnect countConnect() => (_) async => calls++;

  Future<void> seedServer() async {
    final added = await container
        .read(configRepositoryProvider)
        .addConfigs(oneServerLink);
    expect(added.added, isNotEmpty);
  }

  Future<void> enableConnectOnLaunch() =>
      container.read(settingsRepositoryProvider).setConnectOnLaunch(true);

  test(
    'a cold start connects once, and the next launch connects again',
    () async {
      await seedServer();
      await enableConnectOnLaunch();

      await onUiLaunch(container, gate: gate, connect: countConnect());
      expect(calls, 1);

      await onUiLaunch(container, gate: gate, connect: countConnect());
      expect(calls, 2);
    },
  );

  test('two notes before one connect are one launch', () async {
    await seedServer();
    await enableConnectOnLaunch();
    gate.note();
    gate.note();

    await connectNotedLaunch(container, gate: gate, connect: countConnect());
    expect(calls, 1);

    await connectNotedLaunch(container, gate: gate, connect: countConnect());
    expect(calls, 1);
  });

  test('a later activity in the same process is another launch', () async {
    await seedServer();
    await enableConnectOnLaunch();
    listenForLaterUiLaunches(
      container,
      gate: gate,
      isAndroid: true,
      connect: countConnect(),
    );

    await onUiLaunch(container, gate: gate, connect: countConnect());
    expect(calls, 1);

    await hostSays(uiLaunchChannel, 'launched');
    expect(calls, 2);
  });

  test(
    'does not connect when Connect on launch is off, and that launch is spent',
    () async {
      await seedServer();

      await onUiLaunch(container, gate: gate, connect: countConnect());
      expect(calls, 0);

      await enableConnectOnLaunch();
      await connectNotedLaunch(container, gate: gate, connect: countConnect());
      expect(calls, 0);
    },
  );

  test('does not connect when no server is saved', () async {
    await enableConnectOnLaunch();

    await onUiLaunch(container, gate: gate, connect: countConnect());

    expect(calls, 0);
  });

  test('does not connect over a tunnel that is already up', () async {
    await seedServer();
    await enableConnectOnLaunch();
    vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);

    await onUiLaunch(container, gate: gate, connect: countConnect());

    expect(calls, 0);
  });

  test(
    'does not connect after the user disconnected in this process',
    () async {
      await seedServer();
      await enableConnectOnLaunch();
      final active = container.read(activeConnectionProvider);
      await active.restored;
      active.stoppedByUser();

      await onUiLaunch(container, gate: gate, connect: countConnect());

      expect(calls, 0);
      expect(active.disconnectedByHand, isTrue);
    },
  );
}
