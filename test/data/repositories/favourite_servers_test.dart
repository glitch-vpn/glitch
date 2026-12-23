// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/settings_repository.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';

void main() {
  late AppDatabase db;
  late ConfigRepository repository;
  late int providerId;

  final a = vlessServer('vless://a', name: 'A');
  final b = vlessServer('vless://b', name: 'B');

  setUp(() async {
    db = AppDatabase.inMemory();
    repository = ConfigRepository(
      db,
      ActiveConnection(FakeVpnService(), SettingsRepository(db)),
    );
    providerId = await repository.manualProviderId();
    await repository.refreshServers(providerId, [
      a,
      b,
    ], isConnected: isNotConnected);
  });

  tearDown(() => db.close());

  Future<List<SavedServer>> rows() => db.select(db.servers).get();

  Future<int> idOf(String link) async =>
      (await rows()).firstWhere((s) => s.rawLink == link).id;

  Future<Set<String>> favouriteLinks() async => {
    for (final row in await rows())
      if (row.favourite) row.rawLink,
  };

  test('a server is no favourite until it is marked', () async {
    expect(await favouriteLinks(), isEmpty);
  });

  test('toggling marks a server and then takes the mark off', () async {
    final id = await idOf('vless://a');

    expect(valueOf(await repository.toggleServerFavourite(id)), isTrue);
    expect(await favouriteLinks(), {'vless://a'});

    expect(valueOf(await repository.toggleServerFavourite(id)), isFalse);
    expect(await favouriteLinks(), isEmpty);
  });

  test('two quick toggles end where they started', () async {
    final id = await idOf('vless://a');

    final taps = await Future.wait([
      repository.toggleServerFavourite(id),
      repository.toggleServerFavourite(id),
    ]);

    expect([for (final tap in taps) valueOf(tap)], [true, false]);
    expect(await favouriteLinks(), isEmpty);
  });

  test('refuses a server that is gone', () async {
    expect(
      failureOf(await repository.toggleServerFavourite(9999)),
      isA<ServerMissing>(),
    );
  });

  test('a refresh that keeps the server keeps the mark', () async {
    valueOf(await repository.toggleServerFavourite(await idOf('vless://a')));

    await repository.refreshServers(providerId, [
      a,
    ], isConnected: isNotConnected);

    expect(await favouriteLinks(), {'vless://a'});
  });

  test('a refresh that renames the server keeps the mark', () async {
    final remote = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );
    Future<SavedServer> remoteRow() async =>
        (await rows()).firstWhere((s) => s.providerId == remote);
    await repository.refreshServers(remote, [
      vlessServer('vless://u@h:443#Old', name: 'Old'),
    ], isConnected: isNotConnected);
    final id = (await remoteRow()).id;
    valueOf(await repository.toggleServerFavourite(id));

    await repository.refreshServers(remote, [
      vlessServer('vless://u@h:443#New', name: 'New'),
    ], isConnected: isNotConnected);

    final kept = await remoteRow();
    expect(kept.name, 'New');
    expect(kept.id, id);
    expect(kept.favourite, isTrue);
  });

  test('a refresh that drops the server takes the mark with it', () async {
    valueOf(await repository.toggleServerFavourite(await idOf('vless://b')));

    await repository.refreshServers(providerId, [
      a,
    ], isConnected: isNotConnected);

    expect(await favouriteLinks(), isEmpty);
    await repository.refreshServers(providerId, [
      a,
      b,
    ], isConnected: isNotConnected);
    expect(await favouriteLinks(), isEmpty);
  });

  test('a server dropped while connected keeps its mark until the sweep '
      'removes it', () async {
    final id = await idOf('vless://b');
    valueOf(await repository.toggleServerFavourite(id));

    await repository.refreshServers(providerId, [
      a,
    ], isConnected: (server) => server.id == id);

    expect(await favouriteLinks(), {'vless://b'});

    valueOf(await repository.dropPendingRemovals());

    expect(await favouriteLinks(), isEmpty);
    expect((await rows()).map((s) => s.rawLink), ['vless://a']);
  });

  group('the providers', () {
    late ProviderContainer container;

    setUp(() {
      container = makeContainer(
        db,
        overrides: [configRepositoryProvider.overrideWithValue(repository)],
      );
    });

    ServerGroup favouritesOf(ProviderContainer container) => container
        .read(serverGroupsProvider())
        .requireValue
        .firstWhere((group) => group.key == GroupKey.favourites);

    Future<List<String>> listedLinks() async {
      await pumpEventQueue();
      return [
        for (final server in favouritesOf(container).servers) server.rawLink,
      ];
    }

    test('hide an empty manual group but keep an empty subscription', () async {
      await repository.refreshServers(
        providerId,
        [],
        isConnected: isNotConnected,
      );
      final remote = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      for (final byLastUse in [false, true]) {
        final groups = container.listen(
          serverGroupsProvider(byLastUse: byLastUse),
          (_, _) {},
        );
        addTearDown(groups.close);
        await container.read(configGroupsProvider.future);
        expect(groups.read().requireValue.map((group) => group.key), [
          ProviderGroupKey(remote),
        ]);
      }
      final own = ProviderGroupKey(providerId);
      expect(
        container
            .read(serverGroupsProvider(open: own))
            .requireValue
            .map((group) => group.key),
        [own, ProviderGroupKey(remote)],
      );
    });

    test('follow the marks', () async {
      final subscription = container.listen(serverGroupsProvider(), (_, _) {});
      addTearDown(subscription.close);
      await container.read(configGroupsProvider.future);
      expect(
        container
            .read(serverGroupsProvider())
            .requireValue
            .map((group) => group.key),
        [ProviderGroupKey(providerId)],
      );
      final bId = await idOf('vless://b');

      valueOf(await repository.toggleServerFavourite(bId));
      await pumpEventQueue();

      expect(favouritesOf(container).servers.map((server) => server.id), [bId]);

      valueOf(await repository.toggleServerFavourite(bId));
      await pumpEventQueue();

      expect(
        container
            .read(serverGroupsProvider())
            .requireValue
            .map((group) => group.key),
        [ProviderGroupKey(providerId)],
      );
    });

    test('list the groups in the store order, not the order they were '
        'inserted in', () async {
      final subscription = container.listen(serverGroupsProvider(), (_, _) {});
      addTearDown(subscription.close);
      await container.read(configGroupsProvider.future);
      // Inserted after the manual group, but sorted before it.
      final earlier = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Earlier',
              kind: ProviderKind.subscription,
              sortIndex: const Value(-1),
            ),
          );
      await repository.refreshServers(earlier, [
        vlessServer('vless://c', name: 'C'),
      ], isConnected: isNotConnected);
      for (final link in ['vless://c', 'vless://b', 'vless://a']) {
        valueOf(await repository.toggleServerFavourite(await idOf(link)));
      }

      expect(await listedLinks(), ['vless://c', 'vless://a', 'vless://b']);
    });
  });
}
