// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';

List<ProviderWithServers> _groups(List<SavedServer> servers) => [
  ProviderWithServers(provider: manualProvider, servers: servers),
];

void main() {
  group('which node the tunnel is on', () {
    test('is the saved row the core names', () {
      final servers = [
        savedServer(1, 'A', countryCode: 'nl'),
        savedServer(2, 'B'),
      ];

      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('A'), liveServer('B')],
          selected: liveServer('B'),
        ),
        _groups(servers),
      );

      expect(
        live,
        isA<LiveSavedServer>()
            .having((l) => l.server.id, 'server', 2)
            .having((l) => l.provider.id, 'provider', manualProvider.id),
      );
    });

    /// The core names the engine carrying the link, so a WireGuard paste is
    /// reported as awg and comparing the labels directly would never match.
    test('matches a wireguard row against the awg the core names', () {
      final row = savedServer(3, 'W', protocol: ServerProtocol.wireguard);

      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('W', protocol: 'awg')]),
        _groups([row]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 3));
    });

    /// The parser lowercases a host; the core reports it as the link wrote it.
    test('reads a host the link wrote in capitals as the saved row', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A', host: 'A.Example.COM')]),
        _groups([savedServer(1, 'a')]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 1));
    });

    test('carries the core’s own name when no row matches it', () {
      final live = resolveLiveConnection(
        reportedPool(
          servers: [
            liveServer('DE-02', host: 'gone.example.com', protocol: 'ss'),
          ],
        ),
        _groups([savedServer(1, 'A')]),
      );

      expect(
        live,
        isA<LiveUnsavedServer>()
            .having((l) => l.name, 'name', 'DE-02')
            .having((l) => l.protocol, 'protocol', ServerProtocol.shadowsocks),
      );
    });

    test('is the single entry of a pool of one, picked or not', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A')]),
        _groups([savedServer(1, 'A')]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 1));
    });

    /// A strategy dispatching per connection reports the pool and no pick, so
    /// naming any one of them would be a guess.
    test('is the whole pool when the strategy names no pick', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A'), liveServer('B')]),
        _groups([savedServer(1, 'A'), savedServer(2, 'B')]),
      );

      expect(live, isA<LiveBalancedPool>().having((l) => l.count, 'count', 2));
    });

    test('is unreported before the session’s first report lands', () {
      expect(
        resolveLiveConnection(null, _groups([savedServer(1, 'A')])),
        isA<LiveUnreported>(),
      );
      expect(
        resolveLiveConnection(
          reportedPool(servers: []),
          _groups([savedServer(1, 'A')]),
        ),
        isA<LiveUnreported>(),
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
