// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn_core/vpn_server_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';

List<ProviderWithServers> _groups(List<SavedServer> servers) => [
  ProviderWithServers(provider: manualProvider, servers: servers),
];

SavedServer _onSharedEndpoint(int id, String name) => savedServer(
  id,
  name,
).copyWith(host: 'shared.example.com', rawLink: _sharedLink(name));

String _sharedLink(String name) => 'vless://$name@shared.example.com:443#$name';

/// The core's account of the pool it was handed, entry by entry, with [picked]
/// as its balancer's pick.
VpnServerSelection _reportOf(ConnectPool pool, {required int picked}) {
  final servers = [
    for (final (index, pooled) in pool.servers.indexed)
      VpnServerInfo(
        index: index,
        name: pooled.saved.name,
        host: pooled.saved.host,
        port: pooled.saved.port,
        protocol: pooled.parsed.protocol.label,
      ),
  ];
  return reportedPool(servers: servers, selected: servers[picked]);
}

void main() {
  final balancer = SelectedBalancer(manualProvider.id);

  group('which node the tunnel is on', () {
    test('is the saved row at the position the core names', () {
      final servers = [
        savedServer(1, 'A', countryCode: 'nl'),
        savedServer(2, 'B'),
      ];

      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('A'), liveServer('B', index: 1)],
          selected: liveServer('B', index: 1),
        ),
        balancer,
        _groups(servers),
      );

      expect(
        live,
        isA<LiveSavedServer>()
            .having((l) => l.server.id, 'server', 2)
            .having((l) => l.provider.id, 'provider', manualProvider.id),
      );
    });

    /// Two links of one provider may share a host, a port and a protocol and
    /// differ only in their credentials, so the endpoint names neither.
    test('tells apart two links on one endpoint', () {
      final servers = [_onSharedEndpoint(1, 'A'), _onSharedEndpoint(2, 'B')];
      final second = liveServer('B', host: 'shared.example.com', index: 1);

      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('A', host: 'shared.example.com'), second],
          selected: second,
        ),
        balancer,
        _groups(servers),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 2));
    });

    /// A scheme read through `Uri.parse` saves its host lowercased; the core
    /// reports it as the link wrote it.
    test('reads a host the link wrote in capitals as the saved row', () {
      final picked = liveServer('A', host: 'A.Example.COM');

      final live = resolveLiveConnection(
        reportedPool(servers: [picked], selected: picked),
        const SelectedServer(1),
        _groups([savedServer(1, 'a')]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 1));
    });

    /// The connect leaves out a link that does not parse, so the core counts
    /// positions without it.
    test('counts positions without a link the connect left out', () {
      final servers = [
        savedServer(1, 'X').copyWith(rawLink: 'vmess://unsupported'),
        savedServer(2, 'A'),
        savedServer(3, 'B'),
      ];

      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('A'), liveServer('B', index: 1)],
          selected: liveServer('B', index: 1),
        ),
        balancer,
        _groups(servers),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 3));
    });

    /// Rows that moved under a live tunnel leave another link at the position
    /// the core counted from, and naming that row would name the wrong node.
    test('carries the core’s own name when the row at its position moved', () {
      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('B'), liveServer('A', index: 1)],
          selected: liveServer('A', index: 1),
        ),
        balancer,
        _groups([savedServer(1, 'A'), savedServer(2, 'B')]),
      );

      expect(live, isA<LiveUnsavedServer>().having((l) => l.name, 'name', 'A'));
    });

    /// The core names the engine carrying the link, so a WireGuard paste is
    /// reported as awg and comparing the labels directly would never match.
    test('matches a wireguard row against the awg the core names', () {
      final row = savedServer(
        3,
        'W',
        protocol: ServerProtocol.wireguard,
      ).copyWith(
        rawLink:
            '[Interface]\nPrivateKey = key\n'
            '[Peer]\nEndpoint = W.example.com:443',
      );

      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('W', protocol: 'awg')]),
        const SelectedServer(3),
        _groups([row]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 3));
    });

    test('carries the core’s own name when no row matches it', () {
      final live = resolveLiveConnection(
        reportedPool(
          servers: [
            liveServer('DE-02', host: 'gone.example.com', protocol: 'ss'),
          ],
        ),
        const SelectedServer(1),
        _groups([savedServer(1, 'A')]),
      );

      expect(
        live,
        isA<LiveUnsavedServer>()
            .having((l) => l.name, 'name', 'DE-02')
            .having((l) => l.protocol, 'protocol', ServerProtocol.shadowsocks),
      );
    });

    test('carries the core’s own name before the selection is known', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A')]),
        null,
        _groups([savedServer(1, 'A')]),
      );

      expect(live, isA<LiveUnsavedServer>().having((l) => l.name, 'name', 'A'));
    });

    test('is the single entry of a pool of one, picked or not', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A')]),
        const SelectedServer(1),
        _groups([savedServer(1, 'A')]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 1));
    });

    /// A strategy dispatching per connection reports the pool and no pick, so
    /// naming any one of them would be a guess.
    test('is the whole pool when the strategy names no pick', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A'), liveServer('B', index: 1)]),
        balancer,
        _groups([savedServer(1, 'A'), savedServer(2, 'B')]),
      );

      expect(live, isA<LiveBalancedPool>().having((l) => l.count, 'count', 2));
    });

    test('is unreported before the session’s first report lands', () {
      expect(
        resolveLiveConnection(
          null,
          const SelectedServer(1),
          _groups([savedServer(1, 'A')]),
        ),
        isA<LiveUnreported>(),
      );
      expect(
        resolveLiveConnection(
          reportedPool(servers: []),
          const SelectedServer(1),
          _groups([savedServer(1, 'A')]),
        ),
        isA<LiveUnreported>(),
      );
    });
  });

  /// A process that dies under a live tunnel keeps nothing in memory; the core
  /// replays its report and the pool has to be rebuilt from what is stored.
  group('a reattach after the process died', () {
    test('names the row the connect handed over at that position', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final configs = ConfigRepository(db, ActiveConnection(FakeVpnService()));
      await configs.addConfigs(
        [
          _sharedLink('First'),
          _sharedLink('Second'),
          'trojan://pass@other.example.com:443#Other',
        ].join('\n'),
      );
      final selection = SelectedBalancer(await configs.manualProviderId());
      await SettingsRepository(db).setSelection(selection);

      final connected =
          connectPoolFor(selection, await configs.loadProviders())!;
      final report = _reportOf(connected, picked: 1);

      final restarted = ConfigRepository(
        db,
        ActiveConnection(FakeVpnService()),
      );
      final live = resolveLiveConnection(
        report,
        await SettingsRepository(db).readSelection(),
        await restarted.loadProviders(),
      );

      expect(
        live,
        isA<LiveSavedServer>()
            .having((l) => l.server.name, 'name', 'Second')
            .having((l) => l.server.id, 'row', connected.servers[1].saved.id),
      );
    });
  });

  group('the guard over a server the tunnel carries', () {
    late FakeVpnService vpn;
    late ActiveConnection active;

    setUp(() {
      vpn = FakeVpnService();
      active = ActiveConnection(vpn);
    });

    /// The core tears the previous tunnel down from inside its own `connect()`,
    /// so that teardown's `disconnected` lands with the new session already
    /// recorded. Reading it as the new session dropping is what leaves a live
    /// server deletable.
    test('holds through the handshake against a drop it did not cause', () {
      active.started(const SelectedServer(2));

      active.dropped();

      expect(active.carries(savedServer(2, 'B')), isTrue);
    });

    test('lifts once the settled session drops', () {
      active
        ..started(const SelectedServer(2))
        ..settled()
        ..dropped();

      expect(active.carries(savedServer(2, 'B')), isFalse);
    });

    test('lifts when the handshake never stood', () {
      active
        ..started(const SelectedServer(2))
        ..ended();

      expect(active.carries(savedServer(2, 'B')), isFalse);
      active.dropped();
      expect(active.carries(savedServer(2, 'B')), isFalse);
    });

    /// A balancer hands the whole group over, so the record names the group.
    test('covers every row under a balancer', () {
      active.started(SelectedBalancer(manualProvider.id));

      expect(active.carries(savedServer(1, 'A')), isTrue);
      expect(active.carries(savedServer(2, 'B')), isTrue);
    });

    /// The app's own record is lost with the process; the core's replayed pool
    /// is what answers for a tunnel this process did not start.
    test('follows the core’s pool with no record of its own', () {
      vpn.reportedSelection = reportedPool(servers: [liveServer('A')]);

      expect(active.carrying, isNull);
      expect(active.carries(savedServer(1, 'A')), isTrue);
      expect(active.carries(savedServer(2, 'B')), isFalse);
    });
  });
}
