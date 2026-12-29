// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show GlitchVpnCore, PingResult, VpnEngine;

import '../support/engines_host.dart';
import '../support/xray_server.dart';

/// Reproduce two possible shuffles without leaving CI to chance. The first
/// two rounds miss every live server, then the next press finds one in round two.
class _EightAtOnce extends VpnService {
  int presses = 0;

  @override
  Stream<PingResult> measurePings(
    List<String> links, {
    required String probeUrl,
    VpnEngine? engine,
    bool checkCut = false,
  }) {
    if (links.length != 300) {
      return super.measurePings(
        links,
        probeUrl: probeUrl,
        engine: engine,
        checkCut: checkCut,
      );
    }
    final silent =
        links.indexed.where((entry) => !entry.$2.contains('#Live')).toList();
    final live =
        links.indexed.where((entry) => entry.$2.contains('#Live')).toList();
    expect(silent, hasLength(250));
    final first = ++presses == 1 ? 250 : 8;
    final order = [...silent.take(first), ...live, ...silent.skip(first)];
    return GlitchVpnCore.measurePings(
      [for (final entry in order) entry.$2],
      engine: engine,
      probeUrl: probeUrl,
      checkCut: checkCut,
      concurrency: 8,
    ).map(
      (ping) => PingResult(
        index: order[ping.index].$1,
        engine: ping.engine,
        alive: ping.alive,
        delayMs: ping.delayMs,
        error: ping.error,
      ),
    );
  }
}

void main() {
  onEachEngine(
    'Auto opens a page within two presses with 250 silent servers out of 300',
    (glitch) async {
      final silent = await startSilentServer('Silent');
      final harbor = await XrayServer.start('Live');
      await glitch.addSubscription([silent]);
      await glitch.pingsCome();
      await glitch.fillSubscription([
        for (var index = 1; index < 250; index++) '$silent$index',
        for (var index = 0; index < 50; index++) '${harbor.link}$index',
      ]);
      await glitch.chooseAuto();
      await glitch.connect();
      expect(glitch.pool.first, startsWith('Silent'));
      await glitch.disconnect();
      await glitch.connect();
      expect(glitch.pool.first, startsWith('Live'));
      expect(await glitch.open('news.example'), harbor.page);
    },
    overrides: [
      vpnServiceProvider.overrideWith((ref) {
        final service = _EightAtOnce();
        ref.onDispose(service.dispose);
        return service;
      }),
    ],
    timeout: const Duration(seconds: 60),
  );

  onEachEngine('opens a site through the chosen server', (glitch) async {
    final harbor = await XrayServer.start('Harbor 01');
    final kestrel = await XrayServer.start('Kestrel 02');
    await glitch.addSubscription([harbor.link, kestrel.link]);
    await glitch.choose(kestrel);
    await glitch.connect();
    expect(await glitch.open('news.example'), kestrel.page);
    expect(await kestrel.asked(), ['news.example']);
    expect(await harbor.asked(), isEmpty);
  });

  onEachEngine('opens a site through Auto at once when the first server of a '
      'measured list is dead', (glitch) async {
    final silent = await startSilentServer('Osprey 00');
    // Far enough for the first traffic to come before the engine's own check.
    const delay = Duration(milliseconds: 300);
    final harbor = await XrayServer.start('Harbor 01', delay: delay);
    await glitch.addSubscription([silent, harbor.link]);
    await glitch.pingsCome();
    await glitch.chooseAuto();
    await glitch.connect();
    // Asked before the site, which the engine's own check could open too.
    expect(glitch.pool, ['Harbor 01', 'Osprey 00']);
    expect(await glitch.open('news.example'), harbor.page);
  });

  onEachEngine('opens a site through Auto from the first `linkUp` on when the '
      'first server is dead and nothing was measured', (glitch) async {
    final stopped = await stoppedServer('Osprey 00');
    // Far enough for the connect to come before the first ping.
    const delay = Duration(milliseconds: 300);
    final harbor = await XrayServer.start('Harbor 01', delay: delay);
    await glitch.addSubscription([stopped, harbor.link]);
    await glitch.chooseAuto();
    await glitch.connect();
    expect(glitch.pool, ['Osprey 00', 'Harbor 01']);
    await glitch.carries();
    expect(await glitch.open('news.example'), harbor.page);
  });

  onEachEngine('opens nothing for a program that does not give the login', (
    glitch,
  ) async {
    final harbor = await XrayServer.start('Harbor 01');
    await glitch.addSubscription([harbor.link]);
    await glitch.askForLogin('person', 'made-up');
    await glitch.connect();
    expect(
      await glitch.open('news.example', login: 'person:made-up'),
      harbor.page,
    );
    expect(await glitch.refuses('news.example', login: 'person:other'), isTrue);
    expect(await glitch.refuses('news.example'), isTrue);
    expect(await harbor.asked(), ['news.example']);
  });

  onEachEngine('leaves nothing running after a Disconnect in the middle of a '
      'change of server', (glitch) async {
    final harbor = await XrayServer.start('Harbor 01');
    final kestrel = await XrayServer.start('Kestrel 02');
    await glitch.addSubscription([harbor.link, kestrel.link]);
    await glitch.choose(harbor);
    await glitch.connect();
    expect(await glitch.open('news.example'), harbor.page);
    final change = glitch.choose(kestrel);
    await glitch.changing();
    await glitch.disconnect();
    await change;
    expect(await glitch.listens(glitch.port), isFalse);
  });

  onEachEngine('moves to another port while connected, and leaves the first', (
    glitch,
  ) async {
    final harbor = await XrayServer.start('Harbor 01');
    await glitch.addSubscription([harbor.link]);
    await glitch.connect();
    final first = glitch.port;
    await glitch.moveToAnotherPort();
    expect(glitch.port, isNot(first));
    expect(await glitch.open('news.example'), harbor.page);
    expect(await glitch.listens(first), isFalse);
  });

  const tuic = 'tuic://$madeUpUser:made-up@127.0.0.1:443#Heron%2003';
  onEachEngine(
    engines: [VpnEngine.xray],
    "leaves out of a provider's Auto the server its engine cannot carry",
    (glitch) async {
      final harbor = await XrayServer.start('Harbor 01');
      expect(await glitch.addSubscription([harbor.link, tuic]), 2);
      await glitch.chooseAuto();
      await glitch.connect();
      expect(glitch.pool, ['Harbor 01']);
      expect(await glitch.open('news.example'), harbor.page);
    },
  );
}
