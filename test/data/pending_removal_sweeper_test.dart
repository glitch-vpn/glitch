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
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';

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

  for (final updated in [false, true]) {
    test(
      'an app ended while the VPN held the old list has the new one after '
      '${updated ? 'the next update' : 'a launch'}, with star, choice and rule kept',
      () async {
        final folder = Directory.systemTemp.createTempSync(
          'glitch_ended_update',
        );
        addTearDown(() => folder.deleteSync(recursive: true));
        final file = File('${folder.path}${Platform.pathSeparator}glitch.db');
        AppDatabase open() => AppDatabase(NativeDatabase(file));

        // One address before every server, as a provider behind one entry has it, so
        // the core's report matches each of them.
        ParsedServer server(String name) => vlessServer(
          'vless://$name@entry.example.com:443#$name',
          name: name,
          host: 'entry.example.com',
        );
        final stays = server('stays');
        final ended = open();
        final before = makeContainer(
          ended,
          overrides: [vpnServiceProvider.overrideWithValue(fake)],
        );
        final configs = before.read(configRepositoryProvider);
        final active = before.read(activeConnectionProvider);
        await active.restored;
        final providerId = await ended
            .into(ended.providers)
            .insert(
              ProvidersCompanion.insert(
                name: 'Remote',
                kind: ProviderKind.subscription,
              ),
            );
        await configs.refreshServers(providerId, [
          stays,
          for (var number = 1; number < 208; number++) server('old-$number'),
        ], isConnected: active.carries);
        final kept =
            await (ended.select(ended.servers)
              ..where((row) => row.name.equals('stays'))).getSingle();
        await configs.toggleServerFavourite(kept.id);
        await SettingsRepository(ended).setSelection(SelectedServer(kept.id));
        final group = await ended
            .into(ended.ruleGroups)
            .insertReturning(
              RuleGroupsCompanion.insert(name: const Value('Mine')),
            );
        final rule = await ended
            .into(ended.rules)
            .insert(
              RulesCompanion.insert(
                groupId: group.id,
                kind: RuleKind.domain,
                value: 'test.example',
                outcome: RuleOutcome.route,
              ),
            );
        await ended
            .into(ended.ruleTargets)
            .insert(
              RuleTargetsCompanion.insert(
                ruleId: Value(rule),
                kind: RuleTargetKind.server,
                serverId: Value(kept.id),
              ),
            );

        await active.started([kept.id]);
        fake
          ..emit(VpnStatus.connected)
          ..emitSelection(
            reportedPool(
              servers: [liveServer('stays', host: 'entry.example.com')],
            ),
          );
        final newList = [
          stays,
          for (var number = 1; number < 209; number++) server('new-$number'),
        ];
        await configs.refreshServers(
          providerId,
          newList,
          isConnected: active.carries,
        );
        before.dispose();
        await ended.close();

        final store = open();
        addTearDown(store.close);
        expect(await store.select(store.servers).get(), hasLength(416));
        final launched = makeContainer(
          store,
          overrides: [vpnServiceProvider.overrideWithValue(FakeVpnService())],
        );
        if (updated) {
          final carried = launched.read(activeConnectionProvider);
          await carried.restored;
          await launched
              .read(configRepositoryProvider)
              .refreshServers(
                providerId,
                newList,
                isConnected: carried.carries,
              );
        } else {
          launched.read(pendingRemovalSweeperProvider);
          await pumpEventQueue(times: 200);
        }

        final after = await store.select(store.servers).get();
        expect(after, hasLength(209));
        expect(after.where((row) => row.name.startsWith('old')), isEmpty);
        expect(after.singleWhere((row) => row.favourite).id, kept.id);
        expect(
          await SettingsRepository(store).readSelection(),
          SelectedServer(kept.id),
        );
        final target = await store.select(store.ruleTargets).getSingle();
        expect(target.serverId, kept.id);
      },
    );
  }
}
