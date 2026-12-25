// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

@TestOn('android')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'support/another_program.dart';
import 'support/scenario.dart';

const _proxy = '127.0.0.1:10808';

void main() {
  scenario('In Proxy mode a page opens through the proxy with its login alone, '
      'and not after Disconnect', (glitch) async {
    final [harbor] = await glitch.startServers(['Harbor 01']);
    await glitch.openForTheFirstTime();
    await glitch.addSubscription();
    await glitch.finishFirstRun();
    await glitch.set(
      (settings) => settings.setConnectionMode(ConnectionMode.proxy),
    );
    await glitch.set(
      (settings) =>
          settings.setProxyCredentials(login: 'person', password: 'made-up'),
    );
    await runInAndroid(
      'pm grant io.github.glitchvpn.glitch.scenarios '
      'android.permission.POST_NOTIFICATIONS',
    );

    // Android is asked for no VPN: its question would keep Home from this.
    await glitch.pressOn(glitch.control(t.accessibility.connect));
    await glitch.see(find.text(_proxy));
    expect(await _openThroughProxy('person:made-up'), harbor.page);
    expect(await _openThroughProxy('person:other'), isNull);
    expect(await _openThroughProxy(''), isNull);
    expect(await glitch.open(site), isNull, reason: 'the VPN is not on');

    await glitch.pressOn(glitch.control(t.accessibility.disconnect));
    await glitch.see(find.text(t.proxy.notRunning));
    expect(await _openThroughProxy('person:made-up'), isNull);
  });
}

Future<String?> _openThroughProxy(String login) =>
    openInAnotherProgram(site, proxy: '$_proxy $login');
