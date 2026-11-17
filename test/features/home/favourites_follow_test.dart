// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/vpn/vpn_service.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';

const _favourites = SelectedBalancer(GroupKey.favourites);

void main() {
  late AppDatabase db;
  late FakeVpnService vpn;
  late ProviderContainer container;
  late int manualId;

  Future<void> refresh(List<String> names) =>
      container.read(configRepositoryProvider).refreshServers(manualId, [
        for (final name in names)
          vlessServer(
            'vless://u@${name.toLowerCase()}.example.com:443'
            '?security=tls&type=tcp#$name',
            name: name,
          ),
      ], isConnected: isNotConnected);

  setUp(() async {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
    container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    manualId =
        await container.read(configRepositoryProvider).manualProviderId();
    await refresh(['A', 'B']);
  });

  tearDown(() => db.close());

  Future<int> idOf(String name) async =>
      (await db.select(db.servers).get()).firstWhere((s) => s.name == name).id;

  Future<void> star(String name) async => valueOf(
    await container
        .read(configRepositoryProvider)
        .toggleServerFavourite(await idOf(name)),
  );

  ServerSelection? home() => container.read(homeControllerProvider).selection;

  Future<HomeController> startHome(ServerSelection selection) async {
    await container.read(settingsRepositoryProvider).setSelection(selection);
    final controller = container.read(homeControllerProvider.notifier);
    await pumpEventQueue();
    expect(home(), selection);
    return controller;
  }

  test("follows Favourites' Auto to Auto across all when the last star "
      'goes and no session is live', () async {
    await star('A');
    final controller = await startHome(_favourites);

    await star('A');
    await pumpEventQueue();

    expect(home(), const SelectedAllProviders());
    expect(await controller.connect(), isA<Ok<void, ConnectFailure>>());
  });

  test("keeps a live Favourites' Auto with no star left when home starts "
      'before the core has replayed the session', () async {
    final id = await idOf('A');
    final settings = container.read(settingsRepositoryProvider);
    await settings.setSelection(_favourites);
    await settings.setConnectedServerIds([id]);
    final replaying = FakeVpnService()..initializing = Completer<void>();
    final launched = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(replaying)],
    );
    addTearDown(launched.dispose);

    launched.read(homeControllerProvider.notifier);
    await pumpEventQueue();
    replaying.emit(VpnStatus.connected);
    replaying.initializing!.complete();
    await pumpEventQueue();

    expect(launched.read(homeControllerProvider).selection, _favourites);
    expect(await settings.readSelection(), _favourites);
  });

  test(
    "keeps a live Favourites' Auto when its last favourite is deleted",
    () async {
      final first = await idOf('A');
      final second = await idOf('B');
      await star('A');
      final controller = await startHome(_favourites);
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();
      await container.read(activeConnectionProvider).started([first]);
      await star('B');
      await star('A');
      await pumpEventQueue();

      valueOf(await controller.deleteServer(second));
      await pumpEventQueue();

      expect(home(), _favourites);
      expect(
        await container.read(settingsRepositoryProvider).readSelection(),
        _favourites,
      );
    },
  );

  test('follows the server picked from Favourites to its own group when '
      'it loses its star', () async {
    await star('A');
    final id = await idOf('A');
    await startHome(SelectedServer(id, pickedFrom: GroupKey.favourites));

    await star('A');
    await pumpEventQueue();

    expect(home(), SelectedServer(id));
  });

  test(
    "follows a refresh that drops every favourite under Favourites' Auto",
    () async {
      await star('A');
      final controller = await startHome(_favourites);

      await refresh(['B', 'C']);
      await pumpEventQueue();

      expect(home(), const SelectedAllProviders());
      expect(await controller.connect(), isA<Ok<void, ConnectFailure>>());
    },
  );

  test("keeps Favourites' Auto while a session is live, and follows when "
      'the session ends', () async {
    await star('A');
    await startHome(_favourites);
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();
    await container.read(activeConnectionProvider).started([await idOf('A')]);

    await star('A');
    await pumpEventQueue();
    expect(home(), _favourites);

    vpn.emit(VpnStatus.disconnected);
    await pumpEventQueue();
    valueOf(
      await container.read(configRepositoryProvider).dropPendingRemovals(),
    );
    await pumpEventQueue();

    expect(home(), const SelectedAllProviders());
  });

  test(
    'picking the running server from another group does not reconnect',
    () async {
      await star('A');
      final id = await idOf('A');
      final controller = await startHome(
        SelectedServer(id, pickedFrom: GroupKey.favourites),
      );
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();
      final disconnects = vpn.disconnects;

      valueOf(await controller.selectServer(id));

      expect(vpn.disconnects, disconnects);
      expect(home(), SelectedServer(id));
    },
  );

  test('picking another server while connected still reconnects', () async {
    final first = await idOf('A');
    final second = await idOf('B');
    final controller = await startHome(SelectedServer(first));
    vpn.emit(VpnStatus.connected);
    await pumpEventQueue();
    final disconnects = vpn.disconnects;

    valueOf(await controller.selectServer(second));

    expect(vpn.disconnects, disconnects + 1);
  });
}
