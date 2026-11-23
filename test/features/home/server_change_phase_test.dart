// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/vpn/vpn_service.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/provider_container.dart';

void main() {
  late AppDatabase db;
  late FakeVpnService vpn;
  late ProviderContainer container;
  late List<int> serverIds;
  final phases = <ConnectionPhase>[];

  setUp(() async {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService()..reportsSteps = true;
    container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    final controller = container.read(homeControllerProvider.notifier);
    await controller.addConfigs(
      'vless://uuid@a.example.com:443#A\nvless://uuid@b.example.com:443#B',
    );
    serverIds = [
      for (final server in await db.select(db.servers).get()) server.id,
    ];
    await controller.selectServer(serverIds.first);
    await controller.connect();
    phases.clear();
    container.listen(
      connectionPhaseProvider,
      (_, next) => phases.add(next),
      fireImmediately: true,
    );
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();
    phases.clear();
  });

  tearDown(() => db.close());

  test('a server change while connected never reads not connected', () async {
    final moved = await container
        .read(homeControllerProvider.notifier)
        .selectServer(serverIds.last);
    await pumpEventQueue();

    expect(moved, isA<Ok<void, ConnectFailure>>());
    expect(phases, isNot(contains(ConnectionPhase.disconnected)));
    expect(phases, isNot(contains(ConnectionPhase.disconnecting)));
    expect(phases, contains(ConnectionPhase.connecting));
    expect(phases.last, ConnectionPhase.connected);
  });

  test('a start the core fails after the drop ends in its error', () async {
    vpn.failure = const CoreUnavailable();

    final moved = await container
        .read(homeControllerProvider.notifier)
        .selectServer(serverIds.last);
    await pumpEventQueue();

    expect(moved, isA<Err<void, ConnectFailure>>());
    expect(phases, isNot(contains(ConnectionPhase.disconnected)));
    expect(phases.last, ConnectionPhase.error);
  });

  test(
    'a start refused before the core hears of it ends not connected',
    () async {
      final controller = container.read(homeControllerProvider.notifier);
      await controller.disconnect();
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();
      phases.clear();
      await db.delete(db.servers).go();

      final moved = await controller.reconnect();
      await pumpEventQueue();

      expect(moved, isA<Err<void, ConnectFailure>>());
      expect(phases.last, ConnectionPhase.disconnected);
    },
  );

  test(
    'a disconnect asked for during a move does not read connecting',
    () async {
      final controller = container.read(homeControllerProvider.notifier);
      final moving = controller.selectServer(serverIds.last);
      await controller.disconnect();
      await moving;
      await controller.disconnect();
      await pumpEventQueue();

      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.disconnected,
      );
    },
  );
}
