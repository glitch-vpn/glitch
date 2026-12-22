// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/exit_country_learning.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/provider_container.dart';

class _HandedOver extends HandedOverServers {
  _HandedOver(this.ids);

  final List<int> ids;

  @override
  List<int>? build() => ids;
}

const _infoA = VpnServerInfo(
  index: 0,
  name: 'A',
  host: 'a.example.com',
  port: 443,
  protocol: 'vless',
);
const _infoB = VpnServerInfo(
  index: 1,
  name: 'B',
  host: 'b.example.com',
  port: 443,
  protocol: 'vless',
);

const _infoC = VpnServerInfo(
  index: 2,
  name: 'C',
  host: 'c.example.com',
  port: 443,
  protocol: 'vless',
);

VpnServerSelection _pick(VpnServerInfo info) => VpnServerSelection(
  engine: 'xray',
  strategy: 'leastping',
  total: 3,
  selected: info,
  servers: const [_infoA, _infoB, _infoC],
  at: DateTime.utc(2026),
);

void main() {
  late AppDatabase db;
  late FakeVpnService vpn;
  late int serverA;
  late int serverB;
  late int flagged;

  setUp(() async {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();

    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(name: 'P', kind: ProviderKind.subscription),
        );
    Future<int> insert(
      String name,
      String host, {
      String? link,
      String? country,
    }) => db
        .into(db.servers)
        .insert(
          ServersCompanion.insert(
            providerId: providerId,
            rawLink: link ?? 'vless://$name',
            name: name,
            protocol: ServerProtocol.vless,
            host: host,
            port: 443,
            addedAt: DateTime.utc(2026),
            countryCode: Value(country),
          ),
        );
    serverA = await insert('A', 'a.example.com');
    serverB = await insert('B', 'b.example.com');
    flagged = await insert(
      'C',
      'c.example.com',
      // A regional-indicator flag NL leading the fragment.
      link:
          'vless://00000000-0000-0000-0000-000000000000@c.example.com:443?security=tls&type=tcp&sni=c.example.com#%F0%9F%87%B3%F0%9F%87%B1%20C',
      country: 'nl',
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<String?> countryOf(int id) async =>
      (await (db.select(db.servers)..where((s) => s.id.equals(id))).getSingle())
          .countryCode;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 300));

  ProviderContainer start(List<int> handed) {
    final container = makeContainer(
      db,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        handedOverServersProvider.overrideWith(() => _HandedOver(handed)),
      ],
    );
    container.read(exitCountryLearningProvider);
    container.listen(configGroupsProvider, (_, _) {});
    container.listen(liveConnectionProvider, (_, _) {});
    return container;
  }

  Future<void> connect(ProviderContainer container, VpnServerInfo info) async {
    await container.read(configGroupsProvider.future);
    vpn.emit(VpnStatus.connected);
    vpn.emitSelection(_pick(info));
    await settle();
  }

  const ownServer = VpnServerInfo(
    index: 0,
    name: 'One',
    host: 'one.example.com',
    port: 443,
    protocol: 'vless',
  );

  Future<({int id, ProviderContainer container})> connectOwn(
    String link,
  ) async {
    final manualId = await (db.select(db.providers)..where(
      (row) => row.kind.equalsValue(ProviderKind.manual),
    )).getSingle().then((row) => row.id);
    final id = await db
        .into(db.servers)
        .insert(
          ServersCompanion.insert(
            providerId: manualId,
            rawLink: link,
            name: 'One',
            protocol: ServerProtocol.vless,
            host: 'one.example.com',
            port: 443,
            addedAt: DateTime.utc(2026),
          ),
        );
    final container = start([id]);
    await connect(container, ownServer);
    return (id: id, container: container);
  }

  test('a flagless server takes the echo country', () async {
    final container = start([serverA]);
    await connect(container, _infoA);

    vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
    await settle();

    expect(await countryOf(serverA), 'de');
  });

  test('the IPv6 country is used when the IPv4 names none', () async {
    final container = start([serverA]);
    await connect(container, _infoA);

    vpn.emitExternalIp(ipv6: '2001:db8::1', ipv6Country: 'SE');
    await settle();

    expect(await countryOf(serverA), 'se');
  });

  test('a later answer with another country replaces it', () async {
    final container = start([serverA]);
    await connect(container, _infoA);
    vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
    await settle();

    vpn.emitExternalIp(ipv4: '203.0.113.9', ipv4Country: 'SE');
    await settle();

    expect(await countryOf(serverA), 'se');
  });

  test('an answer naming no country keeps the one stored', () async {
    final container = start([serverA]);
    await connect(container, _infoA);
    vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
    await settle();

    vpn.emitExternalIp(ipv4: '203.0.113.9');
    await settle();

    expect(await countryOf(serverA), 'de');
  });

  test('a server whose link names a country is never written', () async {
    final container = start([serverA, serverB, flagged]);
    await connect(container, _infoC);

    vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
    await settle();

    expect(await countryOf(flagged), 'nl');
  });

  test('a re-pick leaves the new pick to its own echo', () async {
    final container = start([serverA, serverB]);
    await connect(container, _infoA);
    vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
    await settle();
    expect(await countryOf(serverA), 'de');

    vpn.emitSelection(_pick(_infoB));
    await settle();
    expect(await countryOf(serverB), isNull);

    vpn.emitExternalIp(ipv4: '203.0.113.9', ipv4Country: 'SE');
    await settle();
    expect(await countryOf(serverB), 'se');
    expect(await countryOf(serverA), 'de');
  });

  for (final replayed in [false, true]) {
    test(
      'a switch learns only the new exit country, replay: $replayed',
      () async {
        final container = start([serverA, serverB]);
        await connect(container, _infoA);
        final starts = container.read(sessionStartProvider.notifier);
        final generation = starts.begin(replaces: true);
        vpn.emitSelection(_pick(_infoB));
        vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
        await settle();
        expect(await countryOf(serverB), isNull);

        if (replayed) {
          vpn.emitExternalIp(ipv4: '203.0.113.9', ipv4Country: 'SE');
        } else {
          vpn.reportedExternalIp = null;
        }
        vpn.emitSwitched(replayed: replayed);
        await settle();
        starts.end(generation);
        await settle();

        expect(await countryOf(serverB), replayed ? 'se' : null);
      },
    );
  }

  test('a pool that dispatches per connection learns nothing', () async {
    final container = start([serverA, serverB]);
    await container.read(configGroupsProvider.future);
    vpn.emit(VpnStatus.connected);
    vpn.emitSelection(
      VpnServerSelection(
        engine: 'xray',
        strategy: 'roundrobin',
        total: 2,
        selected: null,
        servers: const [_infoA, _infoB],
        at: DateTime.utc(2026),
      ),
    );
    await settle();

    vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
    await settle();

    expect(container.read(liveConnectionProvider), isA<LiveBalancedPool>());
    expect(await countryOf(serverA), isNull);
    expect(await countryOf(serverB), isNull);
  });

  test(
    'an edit to another host keeps the old exit country off the row',
    () async {
      const link = 'vless://uuid@one.example.com:443?type=tcp#One';
      final (:id, :container) = await connectOwn(link);
      expect(container.read(liveConnectionProvider), isA<LiveSavedServer>());

      vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
      await settle();
      expect(await countryOf(id), 'de');

      await container
          .read(configRepositoryProvider)
          .replaceServerConfig(id, 'vless://uuid@192.0.2.10:8443?type=tcp#One');
      await settle();
      expect(await countryOf(id), isNull);

      vpn.emitExternalIp(ipv4: '203.0.113.9', ipv4Country: 'SE');
      await settle();
      expect(await countryOf(id), isNull);
    },
  );

  test(
    'an edit that keeps the host stores no country on the new link',
    () async {
      final (:id, :container) = await connectOwn(
        'vless://uuid@one.example.com:443?type=tcp#One',
      );

      await container
          .read(configRepositoryProvider)
          .replaceServerConfig(
            id,
            'vless://other@one.example.com:443?type=tcp#One',
          );
      await settle();

      vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
      await settle();

      expect(await countryOf(id), isNull);
    },
  );

  test('a new name for the same link still takes the exit country', () async {
    final (:id, :container) = await connectOwn(
      'vless://uuid@one.example.com:443?type=tcp#One',
    );

    await container
        .read(configRepositoryProvider)
        .replaceServerConfig(
          id,
          'vless://uuid@one.example.com:443?type=tcp#Renamed',
        );
    await settle();

    vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
    await settle();

    expect(await countryOf(id), 'de');
  });

  test(
    'a confirmed switch learns for the edited link of the same row',
    () async {
      const editedLink = 'vless://other@one.example.com:443?type=tcp#One';
      final (:id, :container) = await connectOwn(
        'vless://uuid@one.example.com:443?type=tcp#One',
      );
      final active = container.read(activeConnectionProvider);
      await active.restored;
      await active.started([id]);
      active.settled();
      await container
          .read(configRepositoryProvider)
          .replaceServerConfig(id, editedLink);
      final starts = container.read(sessionStartProvider.notifier);
      final failed = starts.begin(replaces: true);
      await active.started(
        [id],
        replacing: true,
        switchLinks: {id: editedLink},
      );
      vpn.emitSwitchFailure(VpnSessionChangeReason.start);
      active.replaceRefused();
      starts.end(failed);
      vpn.emitExternalIp(ipv4: '198.51.100.7', ipv4Country: 'DE');
      await settle();
      expect(await countryOf(id), isNull);

      final switched = starts.begin(replaces: true);
      await active.started(
        [id],
        replacing: true,
        switchLinks: {id: editedLink},
      );
      vpn.reportedExternalIp = null;
      vpn.emitSwitched();
      active.settled();
      starts.end(switched);
      vpn.emitExternalIp(ipv4: '203.0.113.9', ipv4Country: 'SE');
      await settle();
      expect(await countryOf(id), 'se');
    },
  );
}
