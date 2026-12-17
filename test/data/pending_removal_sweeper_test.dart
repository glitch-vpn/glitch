// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/pending_removal_sweeper.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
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
        final carried = (await db.select(db.servers).get()).singleWhere(
          (server) => server.name == 'Carried',
        );
        final over = container()..read(pendingRemovalSweeperProvider);

        fake
          ..emit(VpnStatus.connected)
          ..emit(VpnStatus.connecting);
        await pumpEventQueue();
        expect(await serverNames(), {'Left', 'Carried'});

        await over.read(activeConnectionProvider).started([carried.id]);
        fake
          ..emit(VpnStatus.connecting)
          ..emit(VpnStatus.connected);
        await pumpEventQueue();

        expect(await serverNames(), {'Carried'});
      },
    );

    test('does not sweep without a preceding live state', () async {
      final providerId = await seedProvider();
      await seedServer(
        providerId,
        link: 'vless://uuid@marked.example.com:443#Marked',
        name: 'Marked',
        pendingRemoval: true,
      );

      container().read(pendingRemovalSweeperProvider);

      fake.emit(VpnStatus.disconnected);
      await pumpEventQueue();

      expect(await serverNames(), {'Marked'});
    });
  });
}
