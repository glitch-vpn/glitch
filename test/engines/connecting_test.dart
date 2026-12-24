// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/engines_host.dart';

void main() {
  group('Connecting', () {
    onEachEngine('opens a site through the chosen server', (glitch) async {
      final harbor = await glitch.addServer('Harbor 01');
      final kestrel = await glitch.addServer('Kestrel 02');
      await glitch.choose(kestrel);
      await glitch.connect();
      expect(await glitch.open('news.example'), kestrel.page);
      expect(harbor.asked, isEmpty);
    });

    const tuic = 'tuic://$madeUpUser:made-up@127.0.0.1:443#Heron%2003';
    onEachEngine(
      engines: [VpnEngine.xray],
      "is refused for a provider's Auto with a server the engine cannot carry",
      (glitch) async {
        await glitch.addServer('Harbor 01');
        await glitch.addLink(tuic);
        await glitch.chooseAuto();
        await expectLater(
          glitch.connect(),
          throwsA(
            isA<StateError>().having(
              (refusal) => refusal.message,
              'reason',
              contains('not supported by xray'),
            ),
          ),
        );
      },
    );
  });
}
