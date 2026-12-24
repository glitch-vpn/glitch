// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

@TestOn('android')
@Skip('Until #1119 and Riverpod 3.4: a geo file can take the connect away')
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';

import '../test/support/geo_dat_fixtures.dart';
import '../tool/fake_provider/vless_server.dart';
import 'support/scenario.dart';

void main() {
  scenario("A provider's broken file leaves the VPN on and the next Connect "
      'working', (glitch) async {
    final [harbor] = await glitch.startServers(['Harbor 01']);
    final file = Completer<List<int>>();
    glitch.provider.giveRules({
      'reject': ['geosite:ads'],
      'geosite': '${glitch.provider.ruleFileUri}',
    });
    await glitch.openForTheFirstTime();
    await glitch.addSubscription();
    await glitch.finishFirstRun();

    glitch.provider.ruleFile = file.future;
    await glitch.connect();
    final downloaded = ruleFileDownloaded(glitch);
    file.complete(brokenList);
    await downloaded;
    expect(await glitch.open(site), harbor.page);

    await glitch.disconnect();
    await glitch.connect();
    expect(await glitch.open(site), harbor.page);
  });
}

/// The category `ads` of one site that is cut short: its name is said to be
/// longer than what follows. The list around it is whole.
final brokenList = recordWithEntry('ADS', [
  ...[8, 2],
  ...[18, 99, ...ascii.encode(siteBehindServer)],
]);

/// Ends when the download under way, or the next one, is over.
Future<void> ruleFileDownloaded(Glitch glitch) => glitch.app
    .read(geoPipelineProvider)
    .downloads
    .watch('${glitch.provider.ruleFileUri}')
    .skipWhile((download) => !download.coming)
    .firstWhere((download) => !download.coming)
    .timeout(
      const Duration(seconds: 40),
      onTimeout: () => fail('The app did not download the rule file'),
    );
