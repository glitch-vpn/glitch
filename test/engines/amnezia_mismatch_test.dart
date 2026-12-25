// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/awg_forms.dart';
import '../support/awg_server.dart';
import '../support/engines_host.dart';

/// Apart from the other versions' tests, to run beside them: the core gives a
/// silent server twelve seconds.
void main() {
  for (final (client, other) in [('1.5', '3.1'), ('3.1', '1.0')]) {
    onEachEngine(
      'says Reconnecting with an AmneziaWG $client config on a $other server',
      engines: [VpnEngine.mihomo],
      server: 'AWG_SERVER',
      (glitch) async {
        final own = await AwgServer.start(client);
        final server = await AwgServer.start(other);
        await glitch.paste(
          pointedAt(server.conf, own.conf),
          ping: AwgServer.address,
        );
        await glitch.connect();
        await glitch.linkIsLost();
        if (client != '1.5') return;
        // The packets of 1.5 alone go with the handshakes after the first.
        for (final start in ['c0fe01', 'c0fe02', 'c0fe03']) {
          expect(server.datagrams, contains(startsWith(start)));
        }
      },
    );
  }
}
