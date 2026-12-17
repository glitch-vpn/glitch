// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/carried_servers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/config_blob.dart';

class _NothingCarried implements CarriedServers {
  @override
  Future<void> get restored async {}

  @override
  bool get isLive => false;

  @override
  bool carries(SavedServer server) => false;
}

/// The providers and their servers as one join answers them, in the order the
/// screens show them.
Future<List<(ConfigProvider, List<SavedServer>)>> _joined(
  AppDatabase db,
) async {
  final rows =
      await (db.select(db.providers).join([
        leftOuterJoin(
          db.servers,
          db.servers.providerId.equalsExp(db.providers.id),
        ),
      ])..orderBy([
        OrderingTerm.desc(db.providers.pinned),
        OrderingTerm.asc(db.providers.sortIndex),
        OrderingTerm.asc(db.providers.id),
        OrderingTerm.asc(db.servers.sortIndex),
        OrderingTerm.asc(db.servers.id),
      ])).get();
  final out = <int, (ConfigProvider, List<SavedServer>)>{};
  for (final row in rows) {
    final p = row.readTable(db.providers);
    final entry = out.putIfAbsent(p.id, () => (p, []));
    final s = row.readTableOrNull(db.servers);
    if (s != null) entry.$2.add(s);
  }
  return out.values.toList();
}

String _show(Iterable<(ConfigProvider, List<SavedServer>)> groups) => groups
    .map((g) => '${g.$1}\n${g.$2.map((s) => '  $s').join('\n')}')
    .join('\n');

String _showGroups(List<ProviderWithServers> groups) =>
    _show(groups.map((g) => (g.provider, g.servers)));

/// Random writes by two repositories of one database, named, unnamed, nested,
/// rolled back and overlapping, with watchers coming and going: every load
/// after an awaited write and the last publication of every watch equal the join.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final seed in [3, 8, 41]) {
    test('fuzz $seed', () async {
      final random = Random(seed);
      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      final repos = [
        ConfigRepository(db, _NothingCarried()),
        ConfigRepository(db, _NothingCarried()),
      ];
      final subscriptions = SubscriptionRepository(db);
      final last = <int, String>{};
      final subs = <StreamSubscription<Object?>>[];
      void watch(int i) => subs.add(
        repos[i].watchProviders().listen((g) {
          last[i] = _showGroups(g);
        }, onError: (Object e) => fail('$e')),
      );
      // Some seeds write before anybody reads.
      if (seed.isEven) watch(0);
      final removed = <SavedServer>[];
      var links = 0;

      Future<Object?> op(ConfigRepository repo) async {
        final servers = await db.select(db.servers).get();
        final providers = await db.select(db.providers).get();
        SavedServer? anyServer() =>
            servers.isEmpty ? null : servers[random.nextInt(servers.length)];
        final provider = providers[random.nextInt(providers.length)];
        switch (random.nextInt(15)) {
          case 0:
            final n = random.nextBool() ? 3 : 300;
            return repo.addConfigs(
              [
                for (var i = 0; i < n; i++)
                  'vless://u@h${links++}.example.com:443#N',
              ].join('\n'),
              providerId: provider.id,
            );
          case 1:
            return subscriptions.createSubscription(
              'https://p${links++}.example.com/sub',
            );
          case 2:
            return repo.refreshServers(
              provider.id,
              parseConfigBlob(
                [
                  for (final s in servers.where(
                    (s) => s.providerId == provider.id,
                  ))
                    if (random.nextInt(3) > 0)
                      random.nextInt(4) == 0
                          ? '${s.rawLink.split('#').first}#R${links++}'
                          : s.rawLink,
                  'vless://u@h${links++}.example.com:443#N',
                ].join('\n'),
              ).servers,
              isConnected: (s) => s.id % 7 == 0,
            );
          case 3:
            return repo.dropPendingRemovals();
          case 4:
            return repo.deleteProvider(provider.id);
          case 5 || 6:
            final s = anyServer();
            if (s == null) return null;
            final r = await repo.deleteServer(s.id);
            if (r case Ok(:final value)) removed.add(value);
            return r;
          case 7 || 8:
            if (removed.isEmpty) return null;
            return repo.restoreServer(
              removed.removeAt(random.nextInt(removed.length)),
            );
          case 9:
            final s = anyServer();
            return s == null ? null : repo.toggleServerFavourite(s.id);
          case 10:
            return repo.savePings([
              for (final s in servers)
                if (random.nextInt(3) == 0)
                  ServerPing(
                    serverId: s.id,
                    alive: random.nextBool(),
                    delayMs: random.nextInt(300),
                  ),
            ]);
          case 11:
            // A named write inside another's transaction, rolled back.
            try {
              await db.transaction(() async {
                final s = anyServer();
                if (s != null) await repo.toggleServerFavourite(s.id);
                throw StateError('rolled back');
              });
            } on StateError {
              // Expected.
            }
            return null;
          case 12:
            // A write nobody named beside a named one, in one transaction.
            await db.transaction(() async {
              final s = anyServer();
              if (s != null) await repo.toggleServerFavourite(s.id);
              final other = anyServer();
              if (other != null) {
                await (db.update(db.servers)..where(
                  (r) => r.id.equals(other.id),
                )).write(ServersCompanion(name: Value('U${links++}')));
              }
            });
            return null;
          case 13:
            // A savepoint that fails inside a transaction that commits.
            await db.transaction(() async {
              final s = anyServer();
              if (s != null) await repo.toggleServerFavourite(s.id);
              try {
                await db.transaction(() async {
                  final other = anyServer();
                  if (other != null) await repo.toggleServerFavourite(other.id);
                  throw StateError('savepoint');
                });
              } on StateError {
                // Expected.
              }
            });
            return null;
          default:
            await (db.update(db.providers)
              ..where((r) => r.id.equals(provider.id))).write(
              ProvidersCompanion(
                sortIndex: Value(random.nextInt(5)),
                pinned: Value(random.nextBool()),
              ),
            );
            return repo.markSelectionUsed(
              anyServer() == null
                  ? const SelectedAllProviders()
                  : SelectedServer(anyServer()!.id),
            );
        }
      }

      for (var step = 0; step < 20; step++) {
        final repo = repos[random.nextInt(2)];
        if (random.nextInt(3) == 0) {
          await Future.wait([
            for (var i = 0; i < 1 + random.nextInt(4); i++)
              op(repos[random.nextInt(2)]),
            if (random.nextBool()) repos[random.nextInt(2)].loadProviders(),
          ]);
        } else {
          await op(repo);
        }
        if (random.nextInt(6) == 0) watch(random.nextInt(2));
        if (subs.length > 1 && random.nextInt(6) == 0) {
          unawaited(subs.removeAt(random.nextInt(subs.length)).cancel());
        }
        final reader = random.nextInt(2);
        // A load right after the awaited write.
        final loaded = _showGroups(await repos[reader].loadProviders());
        expect(loaded, _show(await _joined(db)), reason: 'step $step');
        if (random.nextBool()) await pumpEventQueue(times: 50);
      }
      watch(0);
      watch(1);
      await pumpEventQueue(times: 200);
      final expected = _show(await _joined(db));
      expect(last[0], expected);
      expect(last[1], expected);
      for (final s in subs) {
        await s.cancel();
      }
      await db.close();
    });
  }
}
