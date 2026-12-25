// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

@TestOn('android')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'support/scenario.dart';

void main() {
  scenario('A server that stops answering reads Reconnecting with nothing past '
      'the VPN, and the page opens again once it answers', (glitch) async {
    final [harbor] = await glitch.startServers(['Harbor 01']);
    await glitch.openForTheFirstTime();
    await glitch.addSubscription();
    await glitch.finishFirstRun();
    expect(await glitch.open(outside) ?? await glitch.open(outside), isNotNull);
    await glitch.connect();
    expect(await glitch.open(site), harbor.page);

    harbor.answers = false;
    expect(await glitch.open(site), isNull);
    await glitch.see(find.text(t.connectionInfo.state.reconnecting));
    expect(await glitch.open(outside), isNull);
    await glitch.see(find.text(t.connectionInfo.state.reconnecting));

    harbor.answers = true;
    await glitch.see(find.text(t.connectionInfo.state.connected));
    expect(await glitch.open(site), harbor.page);
  });
}
