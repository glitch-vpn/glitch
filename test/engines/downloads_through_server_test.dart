// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/net/server_relay_routes.dart';
import 'package:glitch/data/vpn/server_relay.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../tool/fake_provider/vless_server.dart';
import '../support/awg_server.dart';
import '../support/engines_host.dart';
import '../support/geo_dat_fixtures.dart';
import '../support/until.dart';
import '../support/xray_server.dart' show madeUpUser;

/// Every connection the app itself opens; the core's are not seen here.
final class _Dials extends IOOverrides {
  final places = <String>[];

  @override
  Future<ConnectionTask<Socket>> socketStartConnect(
    dynamic host,
    int port, {
    dynamic sourceAddress,
    int sourcePort = 0,
  }) {
    places.add('$host:$port');
    return super.socketStartConnect(
      host,
      port,
      sourceAddress: sourceAddress,
      sourcePort: sourcePort,
    );
  }
}

class _CountingVpn extends VpnService {
  _CountingVpn() : super(useWindowsService: false);

  /// Number of servers in each ping run.
  final batches = <int>[];

  @override
  Stream<PingResult> measurePingsOnEngines(
    List<(String, VpnEngine)> servers, {
    required String probeUrl,
    bool checkCut = false,
  }) {
    batches.add(servers.length);
    return super.measurePingsOnEngines(
      servers,
      probeUrl: probeUrl,
      checkCut: checkCut,
    );
  }
}

final _geosite = datOf([
  record(adsGeositeTag, entries: 1),
  recordOf('category-made-up', [
    for (var i = 0; i < 128; i++)
      lengthDelimited(2, List.filled(64 * 1024, 0x61 + i % 26)),
  ]),
]);

const _count = 4000;

/// How long the core waits for the answer to a ping.
const _pingLimit = Duration(seconds: 5);

/// Failed searches among 4,000 servers peaked at 13 MiB of additional RSS.
const _searchLimitMiB = 30;

/// Past what the app and the core keep a relay that nobody is on.
final _longerThanKept = ServerRelayRoutes.reuseWindow + ServerRelay.idle;

void main() {
  late _Dials dials;

  late Duration passed;
  setUp(() {
    passed = Duration.zero;
    IOOverrides.global = dials = _Dials();
  });
  tearDown(() => IOOverrides.global = null);

  onEachWireGuard(
    'a geo file comes whole through one tunnel, however long it takes and '
    'whatever else comes meanwhile',
    (glitch, version, written) async {
      final server = await AwgServer.start(
        version,
        files: {
          'geosite.dat': _geosite,
          'list': utf8.encode('vless://$madeUpUser@127.0.0.2:9#Listed'),
        },
      );
      await glitch.paste(written(server.conf), ping: AwgServer.address);
      await glitch.pingsCome();
      await glitch.downloadThroughAdded(0);
      dials.places.clear();

      final geosite = AwgServer.fileUrl('geosite.dat', seconds: 8);
      final downloaded = glitch.downloadAdsFrom(geosite);
      await until(() => glitch.downloadOf(geosite).transfer != null);
      expect(await glitch.addSubscriptionAt(AwgServer.fileUrl('list')), 1);
      for (var update = 0; update < 2; update++) {
        passed += _longerThanKept;
        expect(await glitch.update(), isTrue);
      }
      expect(glitch.downloadOf(geosite).transfer, isNotNull);

      expect(await downloaded, '${sha256.convert(_geosite)}');
      expect(server.given, ['list', 'list', 'list', 'geosite.dat']);
      expect(dials.places.toSet(), hasLength(1));
    },
    overrides: [
      serverRelayRoutesProvider.overrideWith((ref) {
        final relays = ServerRelayRoutes(
          vpn: ref.watch(vpnServiceProvider),
          now: () => DateTime.now().add(passed),
        );
        ref.onDispose(relays.close);
        return relays;
      }),
    ],
  );

  group('an update through Auto of $_count servers', () {
    late _CountingVpn vpn;
    final overrides = [
      vpnServiceProvider.overrideWith((ref) {
        vpn = _CountingVpn();
        ref.onDispose(vpn.dispose);
        return vpn;
      }),
    ];
    late FakeVlessServer known;
    late FakeVlessServer silent;

    /// A subscription of [known], whose ping came, and of servers that take a
    /// connection and stay silent, with an Auto of them chosen for downloads.
    Future<void> subscribe(Glitch glitch) async {
      known = await FakeVlessServer.start(name: 'Harbor 01');
      silent = await FakeVlessServer.start(name: 'Silent');
      silent.answers = false;
      addTearDown(known.close);
      addTearDown(silent.close);
      await glitch.paste(known.link, ping: pingBehindServer);
      await glitch.pingsCome();
      await glitch.downloadThroughAdded(0);
      known.subscription = known.link;
      await glitch.addSubscriptionAt('http://$providerBehindServer');
      await glitch.pingsCome();
      final others = [for (var i = 1; i < _count; i++) '${silent.link}%20$i'];
      await glitch.fillSubscription(others);
      known.subscription = [known.link, ...others].join('\n');
      await glitch.downloadThroughAuto();
      vpn.batches.clear();
    }

    /// Whether the list came, how long that took, and by how many megabytes the
    /// app and the core, one process here, grew meanwhile.
    Future<({bool came, Duration took, int grew})> update(Glitch glitch) async {
      final before = ProcessInfo.currentRss;
      var most = before;
      final watching = Timer.periodic(
        const Duration(milliseconds: 20),
        (_) => most = max(most, ProcessInfo.currentRss),
      );
      final clock = Stopwatch()..start();
      final bool came;
      try {
        came = await glitch.update();
      } finally {
        watching.cancel();
      }
      most = max(most, ProcessInfo.currentRss);
      clock.stop();
      final grew = (most - before) >> 20;
      debugPrint(
        'Update took ${clock.elapsed}, pinged ${vpn.batches}, grew by $grew MiB',
      );
      return (came: came, took: clock.elapsed, grew: grew);
    }

    onEachEngine('does not wait for the dead where one answers', (
      glitch,
    ) async {
      await subscribe(glitch);

      final updated = await update(glitch);

      expect(updated.came, isTrue);
      expect(vpn.batches, [8]);
      expect(updated.took, lessThan(_pingLimit));
    }, overrides: overrides);

    onEachEngine('stops after 48 when every ping is refused', (glitch) async {
      await subscribe(glitch);
      silent.answers = true;
      await glitch.pingAt('refused.glitch.test');

      final updated = await update(glitch);

      expect(updated.came, isFalse);
      expect(vpn.batches, [8, 8, 8, 8, 8, 8]);
      expect(silent.asked, isNotEmpty);
      expect(updated.grew, lessThan(_searchLimitMiB));
    }, overrides: overrides);

    onEachEngine(
      'spends about half a minute on silent servers in batches of eight',
      (glitch) async {
        await subscribe(glitch);
        known.answers = false;

        final updated = await update(glitch);

        expect(updated.came, isFalse);
        expect(vpn.batches, everyElement(8));
        expect(vpn.batches.length, inInclusiveRange(2, 6));
        expect(silent.asked, isNotEmpty);
        expect(updated.took, greaterThanOrEqualTo(const Duration(seconds: 29)));
        expect(updated.took, lessThan(const Duration(seconds: 35)));
        expect(updated.grew, lessThan(_searchLimitMiB));
      },
      overrides: overrides,
      timeout: const Duration(seconds: 50),
    );
  });
}
