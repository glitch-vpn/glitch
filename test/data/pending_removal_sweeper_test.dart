// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/pending_removal_sweeper.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';
import '../support/results.dart';

void main() {
  late AppDatabase db;
  late FakeVpnService fake;

  setUp(() {
    db = AppDatabase.inMemory();
    fake = FakeVpnService();
  });

  tearDown(() => db.close());

  Future<int> seedProvider() => db
      .into(db.providers)
      .insert(
        ProvidersCompanion.insert(
          name: 'Remote',
          kind: ProviderKind.subscription,
        ),
      );

  Future<void> seedServer(
    int providerId, {
    required String link,
    required String name,
    required bool pendingRemoval,
  }) => db
      .into(db.servers)
      .insert(
        ServersCompanion.insert(
          providerId: providerId,
          rawLink: link,
          protocol: ServerProtocol.vless,
          name: name,
          host: 'host.example.com',
          port: 443,
          addedAt: DateTime.utc(2026),
          pendingRemoval: Value(pendingRemoval),
        ),
      );

  Future<Set<String>> serverNames() async =>
      (await db.select(db.servers).get()).map((s) => s.name).toSet();

  ProviderContainer container() => makeContainer(
    db,
    overrides: [vpnServiceProvider.overrideWithValue(fake)],
  );

  group('the pending-removal sweeper', () {
    test(
      'sweeps a pending row once a live session ends, keeping the rest',
      () async {
        final providerId = await seedProvider();
        await seedServer(
          providerId,
          link: 'vless://uuid@marked.example.com:443#Marked',
          name: 'Marked',
          pendingRemoval: true,
        );
        await seedServer(
          providerId,
          link: 'vless://uuid@kept.example.com:443#Kept',
          name: 'Kept',
          pendingRemoval: false,
        );

        container().read(pendingRemovalSweeperProvider);

        fake.emit(VpnStatus.connected);
        fake.emit(VpnStatus.disconnected);
        await pumpEventQueue();

        expect(await serverNames(), {'Kept'});
      },
    );

    test(
      'sweeps what the replaced session carried once another took its place, '
      'and keeps what that one carries',
      () async {
        final providerId = await seedProvider();
        for (final name in ['Left', 'Carried']) {
          await seedServer(
            providerId,
            link: 'vless://uuid@${name.toLowerCase()}.example.com:443#$name',
            name: name,
            pendingRemoval: true,
          );
        }
        final servers = await db.select(db.servers).get();
        final carried = servers.singleWhere(
          (server) => server.name == 'Carried',
        );
        await SettingsRepository(
          db,
        ).setConnectedServerIds([for (final server in servers) server.id]);
        fake.emit(VpnStatus.connected);
        final over = container()..read(pendingRemovalSweeperProvider);
        await pumpEventQueue();

        fake.emit(VpnStatus.connecting);
        await pumpEventQueue();
        expect(await serverNames(), {'Left', 'Carried'});

        final active = over.read(activeConnectionProvider);
        await active.started([carried.id]);
        fake.emit(VpnStatus.connecting);
        active.settled();
        fake.emit(VpnStatus.connected);
        await pumpEventQueue();

        expect(await serverNames(), {'Carried'});
      },
    );

    test('sweeps at launch what a session that is gone had kept', () async {
      final providerId = await seedProvider();
      await seedServer(
        providerId,
        link: 'vless://uuid@marked.example.com:443#Marked',
        name: 'Marked',
        pendingRemoval: true,
      );

      container().read(pendingRemovalSweeperProvider);
      await pumpEventQueue();

      expect(await serverNames(), isEmpty);
    });

    test('keeps at launch what the session still up carries', () async {
      final providerId = await seedProvider();
      await seedServer(
        providerId,
        link: 'vless://uuid@carried.example.com:443#Carried',
        name: 'Carried',
        pendingRemoval: true,
      );
      final carried = await db.select(db.servers).getSingle();
      await SettingsRepository(db).setConnectedServerIds([carried.id]);
      fake.emit(VpnStatus.connected);

      container().read(pendingRemovalSweeperProvider);
      await pumpEventQueue();

      expect(await serverNames(), {'Carried'});
    });
  });

  group('a provider whose servers share one address', () {
    late File file;
    late AppDatabase store;
    late ProviderContainer app;
    late ActiveConnection active;
    late ConfigRepository configs;
    late int providerId;

    AppDatabase open() => AppDatabase(NativeDatabase(file));

    ParsedServer server(String name) => vlessServer(
      'vless://$name@entry.example.com:443#$name',
      name: name,
      host: 'entry.example.com',
    );

    void launch(FakeVpnService vpn) {
      app = makeContainer(
        store,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      active = app.read(activeConnectionProvider);
      configs = app.read(configRepositoryProvider);
    }

    /// The process ends: nothing hears the session end, and the file stays.
    Future<void> endProcess() async {
      await active.recorded;
      app.dispose();
      await store.close();
      store = open();
    }

    setUp(() async {
      final folder = Directory.systemTemp.createTempSync('glitch_one_address');
      file = File('${folder.path}${Platform.pathSeparator}glitch.db');
      store = open();
      addTearDown(() async {
        await store.close();
        folder.deleteSync(recursive: true);
      });
      launch(fake);
      await active.restored;
      providerId = await store
          .into(store.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
    });

    Future<void> refresh(List<ParsedServer> servers) async => valueOf(
      await configs.refreshServers(
        providerId,
        servers,
        isConnected: active.carries,
      ),
    );

    Future<List<SavedServer>> rows() => store.select(store.servers).get();

    Future<Set<String>> names() async => {
      for (final row in await rows()) row.name,
    };

    Future<int> idOf(String name) async =>
        (await rows()).singleWhere((row) => row.name == name).id;

    VpnServerSelection report(List<String> pool, {required int picked}) {
      final servers = [
        for (final (index, name) in pool.indexed)
          liveServer(name, host: 'entry.example.com', index: index),
      ];
      return reportedPool(servers: servers, selected: servers[picked]);
    }

    Future<void> connect(List<String> pool) async {
      await active.started([for (final name in pool) await idOf(name)]);
      fake
        ..emit(VpnStatus.connected)
        ..emitSelection(report(pool, picked: 0));
      active.settled();
    }

    Future<Matcher> isNamed(String name) async => isA<LiveSavedServer>().having(
      (live) => live.server.id,
      'id',
      await idOf(name),
    );

    Future<LiveConnection> live() async => resolveLiveConnection(
      fake.serverSelection,
      active.handedOver,
      await configs.loadProviders(),
    );

    test('keeps the one in use alone beside a list that replaces them all, '
        'until the session ends', () async {
      app.read(pendingRemovalSweeperProvider);
      await refresh([server('old-1'), server('old-2'), server('old-3')]);
      await connect(['old-2']);

      await refresh([server('new-1'), server('new-2')]);

      expect(await names(), {'old-2', 'new-1', 'new-2'});
      expect(await live(), await isNamed('old-2'));

      fake.emit(VpnStatus.disconnected);
      await pumpEventQueue(times: 50);
      expect(await names(), {'new-1', 'new-2'});
    });

    test("keeps Auto's own servers, whichever its exit moves to", () async {
      await refresh([server('old-1'), server('old-2'), server('old-3')]);
      await connect(['old-1', 'old-2']);

      await refresh([server('new-1')]);
      fake.emitSelection(report(['old-1', 'old-2'], picked: 1));

      expect(await names(), {'old-1', 'old-2', 'new-1'});
      expect(await live(), await isNamed('old-2'));
    });

    test(
      'keeps the row of one in use that the list renames and moves',
      () async {
        await refresh([server('old-1'), server('old-2')]);
        await connect(['old-1']);
        final id = await idOf('old-1');

        await refresh([
          vlessServer(
            'vless://old-1@entry.example.com:443#Renamed',
            name: 'Renamed',
            host: 'moved.example.com',
          ),
        ]);

        final row = (await rows()).single;
        expect((row.id, row.name, row.pendingRemoval), (id, 'Renamed', false));
      },
    );

    test('keeps the one in use alone after the app starts again under the '
        'same session', () async {
      await refresh([server('old-1'), server('old-2')]);
      await connect(['old-2']);
      await endProcess();
      launch(fake);
      await active.restored;

      await refresh([server('new-1')]);

      expect(await names(), {'old-2', 'new-1'});
    });

    test('keeps every one of that address when nothing recorded which is in '
        'use', () async {
      await refresh([server('old-1'), server('old-2')]);
      fake
        ..emit(VpnStatus.connected)
        ..emitSelection(report(['old-1'], picked: 0));

      await refresh([server('new-1')]);

      expect(await names(), {'old-1', 'old-2', 'new-1'});
    });

    for (final updated in [false, true]) {
      test('has the new list alone after an end with the VPN on and '
          '${updated ? 'the next update' : 'a launch'}, with star, choice and '
          'rule kept', () async {
        final old = [
          for (var number = 1; number < 208; number++) 'old-$number',
        ];
        await refresh([server('stays'), ...old.map(server)]);
        final kept = await idOf('stays');
        await configs.toggleServerFavourite(kept);
        await SettingsRepository(store).setSelection(SelectedServer(kept));
        final group = await store
            .into(store.ruleGroups)
            .insertReturning(
              RuleGroupsCompanion.insert(name: const Value('Mine')),
            );
        final rule = await store
            .into(store.rules)
            .insert(
              RulesCompanion.insert(
                groupId: group.id,
                kind: RuleKind.domain,
                value: 'test.example',
                outcome: RuleOutcome.route,
              ),
            );
        await store
            .into(store.ruleTargets)
            .insert(
              RuleTargetsCompanion.insert(
                ruleId: Value(rule),
                kind: RuleTargetKind.server,
                serverId: Value(kept),
              ),
            );
        await connect(['stays', ...old.take(autoPoolSize - 1)]);
        final newList = [
          server('stays'),
          for (var number = 1; number < 209; number++) server('new-$number'),
        ];

        await refresh(newList);
        await endProcess();
        expect(await rows(), hasLength(209 + autoPoolSize - 1));

        launch(FakeVpnService());
        if (updated) {
          await active.restored;
          await refresh(newList);
        } else {
          app.read(pendingRemovalSweeperProvider);
          await pumpEventQueue(times: 200);
        }

        final after = await rows();
        expect(after, hasLength(209));
        expect(after.where((row) => row.name.startsWith('old')), isEmpty);
        expect(after.singleWhere((row) => row.favourite).id, kept);
        expect(
          await SettingsRepository(store).readSelection(),
          SelectedServer(kept),
        );
        final target = await store.select(store.ruleTargets).getSingle();
        expect(target.serverId, kept);
      });
    }
  });
}
