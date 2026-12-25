// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:drift/drift.dart' show Value;

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/link_verdicts.dart';
import '../../support/results.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late ActiveConnection active;
  late ConfigRepository repository;
  late int manualId;
  late int remoteId;

  final a = vlessServer('vless://u@a.example.com:443#A', name: 'A');
  final b = vlessServer('vless://u@b.example.com:443#B', name: 'B');
  final c = vlessServer('vless://u@c.example.com:443#C', name: 'C');

  setUp(() async {
    db = AppDatabase.inMemory();
    settings = SettingsRepository(db);
    active = ActiveConnection(FakeVpnService(), settings);
    repository = ConfigRepository(db, active);
    manualId = await repository.manualProviderId();
    remoteId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
            sortIndex: const Value(1),
          ),
        );
    await repository.refreshServers(manualId, [
      a,
      b,
    ], isConnected: isNotConnected);
    await repository.refreshServers(remoteId, [c], isConnected: isNotConnected);
  });

  tearDown(() => db.close());

  Future<int> idOf(String link) async =>
      (await db.select(db.servers).get())
          .firstWhere((s) => s.rawLink == link)
          .id;

  Future<void> star(String link) async =>
      valueOf(await repository.toggleServerFavourite(await idOf(link)));

  group('the choice', () {
    test("Favourites' Auto is stored and restored", () async {
      await settings.setSelection(const SelectedBalancer(GroupKey.favourites));

      expect(
        await settings.readSelection(),
        const SelectedBalancer(GroupKey.favourites),
      );
      final row = await db.select(db.appSettings).getSingle();
      expect(row.selectedBalancerProviderId, isNull);
      expect(row.selectedAllProviders, isFalse);
    });

    test(
      "a provider's Auto restores as before and is not Favourites'",
      () async {
        await settings.setSelection(SelectedBalancer.ofProvider(remoteId));

        final restored = await settings.readSelection();

        expect(restored, SelectedBalancer.ofProvider(remoteId));
        expect(restored, isNot(const SelectedBalancer(GroupKey.favourites)));
      },
    );

    test('choosing another selection takes Favourites off', () async {
      await settings.setSelection(const SelectedBalancer(GroupKey.favourites));
      await settings.setSelection(SelectedBalancer.ofProvider(remoteId));

      expect(
        (await db.select(db.appSettings).getSingle()).selectedFavourites,
        isFalse,
      );
    });

    test('a server keeps the group it was picked from', () async {
      final id = await idOf('vless://u@a.example.com:443#A');

      await settings.setSelection(
        SelectedServer(id, pickedFrom: GroupKey.favourites),
      );
      expect(
        await settings.readSelection(),
        SelectedServer(id, pickedFrom: GroupKey.favourites),
      );

      await settings.setSelection(SelectedServer(id));
      final own = await settings.readSelection() as SelectedServer;
      expect(own, SelectedServer(id));
      expect(own.pickedFromFavourites, isFalse);
    });

    test('Favourites is not a route for downloads', () {
      expect(
        () => settings.setUpdateServer(
          const SelectedBalancer(GroupKey.favourites),
        ),
        throwsArgumentError,
      );
    });
  });

  group('the pool', () {
    test("Favourites' Auto pools its members across providers", () async {
      await star('vless://u@a.example.com:443#A');
      await star('vless://u@c.example.com:443#C');

      final pool =
          connectPoolFor(
            const SelectedBalancer(GroupKey.favourites),
            await repository.loadProviders(),
            xrayBalancerStrategy: 'random',
          )!;

      expect(
        [for (final s in pool.servers) s.saved.rawLink],
        ['vless://u@a.example.com:443#A', 'vless://u@c.example.com:443#C'],
      );
      expect({for (final p in pool.providers) p.id}, {manualId, remoteId});
      expect(pool.xrayBalancerStrategy, 'random');
    });

    test("Favourites' pool is read against every provider in it", () async {
      await star('vless://u@a.example.com:443#A');
      await star('vless://u@c.example.com:443#C');
      const selection = SelectedBalancer(GroupKey.favourites);

      final pool =
          sessionPoolFor(
            selection,
            await repository.loadProviders(),
            available: const {},
            mode: EngineMode.auto,
            verdicts: stubLinkVerdicts([a.rawLink, c.rawLink]),
          )!;

      expect(pool.servers, hasLength(2));
      expect(serverScopeOf(selection, pool), isA<EveryProviderServers>());
    });

    test('Favourites of one provider are that provider\'s servers', () async {
      await star('vless://u@c.example.com:443#C');
      const selection = SelectedBalancer(GroupKey.favourites);
      final pool = connectPoolFor(selection, await repository.loadProviders())!;

      expect(serverScopeOf(selection, pool).soleProviderId, remoteId);
    });

    test('with nothing starred there is no pool', () async {
      expect(
        connectPoolFor(
          const SelectedBalancer(GroupKey.favourites),
          await repository.loadProviders(),
        ),
        isNull,
      );
    });
  });

  group('losing the last star', () {
    Future<Settings> row() => db.select(db.appSettings).getSingle();

    test("moves Favourites' Auto to Auto across all with no session", () async {
      await star('vless://u@a.example.com:443#A');
      await settings.setSelection(const SelectedBalancer(GroupKey.favourites));
      final moves = expectLater(
        repository.selectionInputChanges,
        emits(isNull),
      );

      await star('vless://u@a.example.com:443#A');
      await moves;

      expect(await settings.readSelection(), const SelectedAllProviders());
    });

    test("keeps Favourites' Auto while another server is starred", () async {
      await star('vless://u@a.example.com:443#A');
      await star('vless://u@b.example.com:443#B');
      await settings.setSelection(const SelectedBalancer(GroupKey.favourites));

      await star('vless://u@a.example.com:443#A');

      expect(
        await settings.readSelection(),
        const SelectedBalancer(GroupKey.favourites),
      );
    });

    test('leaves the choice while a session is live, and moves it when '
        'the session ends', () async {
      final id = await idOf('vless://u@a.example.com:443#A');
      await star('vless://u@a.example.com:443#A');
      await settings.setSelection(const SelectedBalancer(GroupKey.favourites));
      await active.started([id]);

      await star('vless://u@a.example.com:443#A');
      expect(
        await settings.readSelection(),
        const SelectedBalancer(GroupKey.favourites),
      );

      active.ended();
      valueOf(await repository.dropPendingRemovals());

      expect(await settings.readSelection(), const SelectedAllProviders());
    });

    test(
      'keeps a server picked from Favourites chosen, from its own group',
      () async {
        final id = await idOf('vless://u@a.example.com:443#A');
        await star('vless://u@a.example.com:443#A');
        await settings.setSelection(
          SelectedServer(id, pickedFrom: GroupKey.favourites),
        );

        await star('vless://u@a.example.com:443#A');

        expect(await settings.readSelection(), SelectedServer(id));
        expect((await row()).selectedServerFromFavourites, isFalse);
      },
    );

    test('picks a server from its own group at once, session or not', () async {
      final id = await idOf('vless://u@a.example.com:443#A');
      await star('vless://u@a.example.com:443#A');
      await settings.setSelection(
        SelectedServer(id, pickedFrom: GroupKey.favourites),
      );
      await active.started([id]);

      await star('vless://u@a.example.com:443#A');

      expect(await settings.readSelection(), SelectedServer(id));
    });

    test('keeps a server picked from Favourites as picked there while it '
        'is still starred', () async {
      final id = await idOf('vless://u@a.example.com:443#A');
      await star('vless://u@a.example.com:443#A');
      await star('vless://u@b.example.com:443#B');
      await settings.setSelection(
        SelectedServer(id, pickedFrom: GroupKey.favourites),
      );

      await star('vless://u@b.example.com:443#B');

      expect(
        await settings.readSelection(),
        SelectedServer(id, pickedFrom: GroupKey.favourites),
      );
    });

    test('a refresh that drops the picked server leaves its provider\'s '
        'Auto, not Favourites', () async {
      final id = await idOf('vless://u@c.example.com:443#C');
      await star('vless://u@c.example.com:443#C');
      await settings.setSelection(
        SelectedServer(id, pickedFrom: GroupKey.favourites),
      );

      await repository.refreshServers(remoteId, [
        vlessServer('vless://u@d.example.com:443#D', name: 'D'),
      ], isConnected: isNotConnected);

      expect(
        await settings.readSelection(),
        SelectedBalancer.ofProvider(remoteId),
      );
    });
  });
}
