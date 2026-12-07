// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/link_verdicts.dart';
import '../../support/results.dart';

const _favourites = SelectedBalancer(GroupKey.favourites);

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late FakeVpnService vpn;
  late Completer<void> replayed;
  late ActiveConnection active;
  late ConfigRepository repository;
  late int manualId;
  late int remoteId;

  final a = vlessServer('vless://u@a.example.com:443#A', name: 'A');
  final b = vlessServer('vless://u@b.example.com:443#B', name: 'B');
  final c = vlessServer('vless://u@c.example.com:443#C', name: 'C');

  void build() {
    active = ActiveConnection(vpn, settings, replayed: replayed.future);
    repository = ConfigRepository(db, active);
  }

  setUp(() async {
    db = AppDatabase.inMemory();
    settings = SettingsRepository(db);
    vpn = FakeVpnService();
    replayed = Completer<void>()..complete();
    build();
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

  Future<int> idOf(String name) async =>
      (await db.select(db.servers).get()).firstWhere((s) => s.name == name).id;

  Future<void> star(String name) async =>
      valueOf(await repository.toggleServerFavourite(await idOf(name)));

  group('a refresh that drops every favourite', () {
    test("moves Favourites' Auto to Auto across all with no session", () async {
      await star('C');
      await settings.setSelection(_favourites);

      await repository.refreshServers(remoteId, [
        vlessServer('vless://u@d.example.com:443#D', name: 'D'),
      ], isConnected: isNotConnected);

      expect(await settings.readSelection(), const SelectedAllProviders());
    });

    test('leaves it while a session is live', () async {
      await star('C');
      await settings.setSelection(_favourites);
      await active.started([await idOf('C')]);

      await repository.refreshServers(remoteId, [
        vlessServer('vless://u@d.example.com:443#D', name: 'D'),
      ], isConnected: isNotConnected);

      expect(await settings.readSelection(), _favourites);
    });

    test("keeps Favourites' Auto while a favourite survives", () async {
      await star('A');
      await star('C');
      await settings.setSelection(_favourites);

      await repository.refreshServers(remoteId, [
        vlessServer('vless://u@d.example.com:443#D', name: 'D'),
      ], isConnected: isNotConnected);

      expect(await settings.readSelection(), _favourites);
    });

    test(
      "moves Favourites' Auto when the last starred server is deleted",
      () async {
        await star('A');
        await settings.setSelection(_favourites);

        valueOf(await repository.deleteServer(await idOf('A')));

        expect(await settings.readSelection(), const SelectedAllProviders());
      },
    );
  });

  group('the launch settle', () {
    test('waits for the core to replay a live session', () async {
      await settings.setConnectedServerIds([await idOf('A')]);
      await settings.setSelection(_favourites);
      replayed = Completer<void>();
      build();

      final settled = repository.settleFavouritesChoice();
      await pumpEventQueue();
      vpn.emit(VpnStatus.connected);
      replayed.complete();
      valueOf(await settled);

      expect(await settings.readSelection(), _favourites);
    });

    test('moves the choice once the replay finds no session', () async {
      await settings.setSelection(_favourites);
      replayed = Completer<void>();
      build();

      final settled = repository.settleFavouritesChoice();
      await pumpEventQueue();
      replayed.complete();
      valueOf(await settled);

      expect(await settings.readSelection(), const SelectedAllProviders());
    });

    test('is not decided by a tap made before the replay', () async {
      await star('A');
      await settings.setSelection(_favourites);
      await settings.setConnectedServerIds([await idOf('A')]);
      replayed = Completer<void>();
      build();

      final tap = repository.toggleServerFavourite(await idOf('A'));
      await pumpEventQueue();
      vpn.emit(VpnStatus.connected);
      replayed.complete();
      valueOf(await tap);

      expect(await settings.readSelection(), _favourites);
    });
  });

  group('an announcement', () {
    test(
      'belongs to the write that made it, not to one that overlaps',
      () async {
        final lost = <int>[];
        for (var yields = 0; yields < 40; yields++) {
          final db = AppDatabase.inMemory();
          final settings = SettingsRepository(db);
          final repository = ConfigRepository(
            db,
            ActiveConnection(FakeVpnService(), settings),
          );
          final providerId = await repository.manualProviderId();
          await repository.refreshServers(providerId, [
            a,
            b,
          ], isConnected: isNotConnected);
          final rows = await db.select(db.servers).get();
          final first = rows.firstWhere((s) => s.name == 'A').id;
          final second = rows.firstWhere((s) => s.name == 'B').id;
          await settings.setSelection(SelectedServer(first));

          var announced = 0;
          final subscription = repository.selectionInputChanges.listen(
            (_) => announced++,
          );
          final refresh = repository.refreshServers(providerId, [
            b,
          ], isConnected: isNotConnected);
          for (var i = 0; i < yields; i++) {
            await Future<void>.value();
          }
          final toggle = repository.toggleServerFavourite(second);
          await refresh;
          await toggle;
          await pumpEventQueue();
          await subscription.cancel();
          if (announced == 0) lost.add(yields);
          await db.close();
        }

        expect(lost, isEmpty);
      },
    );
  });

  group('the pool', () {
    test("Favourites' pool leaves out what the engine cannot carry", () async {
      await repository.refreshServers(manualId, [
        vlessServer(
          'vless://u@a.example.com:443?security=tls&type=tcp#A',
          name: 'A',
        ),
        const ParsedServer(
          rawLink: 'hysteria2://p@h.example.com:443#H',
          protocol: ServerProtocol.hysteria2,
          name: 'H',
          host: 'h.example.com',
          port: 443,
        ),
      ], isConnected: isNotConnected);
      await repository.refreshServers(remoteId, [
        vlessServer(
          'vless://u@c.example.com:443?security=tls&type=tcp#C',
          name: 'C',
        ),
      ], isConnected: isNotConnected);
      for (final name in ['A', 'H', 'C']) {
        await star(name);
      }

      final groups = await repository.loadProviders();
      final pool =
          sessionPoolFor(
            _favourites,
            groups,
            available: {VpnEngine.xray},
            mode: EngineMode.auto,
            verdicts: stubLinkVerdicts([
              for (final group in groups)
                for (final server in group.servers) server.rawLink,
            ]),
          )!;

      expect([for (final s in pool.servers) s.saved.name], ['A', 'C']);
      expect([for (final s in pool.leftOut) s.saved.name], ['H']);
    });
  });
}
