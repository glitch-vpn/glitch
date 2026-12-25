// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

@TestOn('android')
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/tables.dart';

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

    file.complete(listOfWork);
    expect(await openInTime(glitch, site), harbor.page);
  });
}

/// The category `work`, of the site and everything under it.
final listOfWork = recordOf('WORK', [
  [
    ...[8, 2],
    ...[18, siteBehindServer.length, ...ascii.encode(siteBehindServer)],
  ],
]);

/// The page once it opens with nothing pressed, or null when it does not.
Future<String?> openInTime(Glitch glitch, Uri address) async {
  final waited = Stopwatch()..start();
  while (true) {
    final page = await glitch.open(address);
    if (page != null || waited.elapsed > Glitch.patience) return page;
    for (var frame = 0; frame < 20; frame++) {
      await glitch.tester.pump(const Duration(milliseconds: 50));
    }
  }
}
