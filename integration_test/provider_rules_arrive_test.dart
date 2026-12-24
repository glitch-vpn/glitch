// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

@TestOn('android')
@Skip('Until #1093 and Riverpod 3.4: no session takes up a geo file by itself')
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';

import '../test/support/geo_dat_fixtures.dart';
import '../tool/fake_provider/vless_server.dart';
import 'support/scenario.dart';

void main() {
  scenario("A provider's rules that arrive while connected take effect "
      'with no press', (glitch) async {
    final [harbor] = await glitch.startServers(['Harbor 01']);
    final file = Completer<List<int>>();
    glitch.provider.giveRules({
      'proxy': ['geosite:work'],
      'geosite': '${glitch.provider.ruleFileUri}',
    });
    await glitch.openForTheFirstTime();
    await glitch.set((settings) => settings.setCatchAll(CatchAll.directAll));
    await glitch.addSubscription();
    await glitch.finishFirstRun();

    glitch.provider.ruleFile = file.future;
    await glitch.connect();
    expect(await glitch.open(site), isNull);

    final taken = rulesTaken(glitch);
    file.complete(listOfWork);
    await taken;
    expect(await glitch.open(site), harbor.page);
  });
}

/// The category `work`, of the site and everything under it.
final listOfWork = recordWithEntry('WORK', [
  ...[8, 2],
  ...[18, siteBehindServer.length, ...ascii.encode(siteBehindServer)],
]);

/// Ends when the running session has changed: Home says «Connected» all along.
Future<void> rulesTaken(Glitch glitch) => glitch.app
    .read(vpnServiceProvider)
    .onSessionChange
    .firstWhere((change) => change is VpnSessionChangeSwitched)
    .timeout(
      const Duration(seconds: 40),
      onTimeout: () => fail('The session did not take up the rules by itself'),
    );
