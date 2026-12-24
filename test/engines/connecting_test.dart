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
