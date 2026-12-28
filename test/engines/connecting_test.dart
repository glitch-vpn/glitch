// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/engines_host.dart';
import '../support/xray_server.dart';

void main() {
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
