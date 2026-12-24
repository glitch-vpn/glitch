// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/repositories/active_connection.dart'
    show autoPoolSize;
import 'package:glitch/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch/data/sources/link_parser.dart' show parseLink;
import 'package:glitch/data/vpn/diagnostics_servers.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fixtures.dart';
import '../../support/link_verdicts.dart';

ProviderWithServers _provider(
  int count, {
  Map<int, int> pings = const {},
  Set<int> unparseable = const {},
}) => ProviderWithServers(
  provider: manualProvider,
  servers: [
    for (var id = 1; id <= count; id++)
      savedServer(id, 's$id').copyWith(
        rawLink:
            unparseable.contains(id)
                ? 'not a link $id'
                : 'vless://uuid@s$id.example.com:443?security=none#s$id',
        lastPingMs: Value(pings[id]),
      ),
  ],
);

List<int> _ids(List<Object?> servers) => [
  for (final server in servers) (server as dynamic).id as int,
];

void main() {
  test('every server of a provider of $autoPoolSize or fewer', () {
    final provider = _provider(autoPoolSize);
    expect(
      diagnosticsServersOf(provider, selectedServerId: 3, parse: parseLink),
      provider.servers,
    );
  });

  test(
    'the selected server, then the best forty-nine by ping, of a larger one',
    () {
      final provider = _provider(
        200,
        pings: {for (var id = 151; id <= 200; id++) id: 200 - id + 10},
      );
      final ids = _ids(
        diagnosticsServersOf(provider, selectedServerId: 20, parse: parseLink),
      );
      expect(ids, [20, for (var id = 200; id >= 152; id--) id]);
    },
  );

  test('no server twice when the selected one is among the best', () {
    final provider = _provider(200);
    final ids = _ids(
      diagnosticsServersOf(provider, selectedServerId: 9, parse: parseLink),
    );
    expect(ids, hasLength(autoPoolSize));
    expect(ids.first, 9);
    expect(ids.toSet(), hasLength(autoPoolSize));
  });

  test(
    'the sample gives Auto’s eligible links priority over a refused link',
    () {
      final provider = _provider(51, pings: {1: 1});
      final refused = provider.servers.first.rawLink;
      final verdicts = stubLinkVerdicts(
        provider.servers.map((server) => server.rawLink),
        overrides: {refused: linkVerdictResult(xray: false, mihomo: false)},
      );

      expect(
        _ids(
          diagnosticsServersOf(
            provider,
            selectedServerId: null,
            parse: parseLink,
            available: {VpnEngine.xray},
            verdicts: verdicts,
          ),
        ),
        [for (var id = 2; id <= 51; id++) id],
      );
    },
  );

  test('only the best fifty when the selection is not this provider\'s', () {
    final provider = _provider(200);
    expect(
      _ids(
        diagnosticsServersOf(provider, selectedServerId: 999, parse: parseLink),
      ),
      [for (var id = 1; id <= autoPoolSize; id++) id],
    );
    expect(
      _ids(
        diagnosticsServersOf(
          provider,
          selectedServerId: null,
          parse: parseLink,
        ),
      ),
      hasLength(autoPoolSize),
    );
  });

  test(
    'fifty in every case, the provider\'s others filling where links fail',
    () {
      for (final selected in [null, 3, 999]) {
        final provider = _provider(
          120,
          unparseable: {for (var id = 1; id <= 120; id += 2) id},
        );
        final ids = _ids(
          diagnosticsServersOf(
            provider,
            selectedServerId: selected,
            parse: parseLink,
          ),
        );
        expect(ids, hasLength(autoPoolSize));
        expect(ids.toSet(), hasLength(autoPoolSize));
        if (selected == 3) expect(ids.first, 3);
      }
    },
  );

  test('a link is read through the given parse, once per call', () {
    final provider = _provider(200);
    var parses = 0;
    diagnosticsServersOf(
      provider,
      selectedServerId: null,
      parse: (rawLink) {
        parses++;
        return parseLink(rawLink);
      },
    );
    expect(parses, provider.servers.length);
  });
}
