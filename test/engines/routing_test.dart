// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';

import '../support/engines_host.dart';
import '../support/geo_dat_fixtures.dart';
import '../support/xray_server.dart';

void main() {
  onEachEngine('keeps ads from the server, beside a country sent direct', (
    glitch,
  ) async {
    final harbor = await XrayServer.start('Harbor 01');
    await glitch.addSubscription([harbor.link]);
    await glitch.list('ru', RuleOutcome.direct);
    await glitch.connect();
    expect(await glitch.open('ad.doubleclick.net'), harbor.page);

    await glitch.blockAds();
    await glitch.connect();
    expect(await glitch.open('ad.doubleclick.net'), isNull);
    expect(await glitch.open('bank.ru'), Glitch.directPage);
    expect(await glitch.open('news.example'), harbor.page);
    expect(await harbor.asked(), ['ad.doubleclick.net', 'news.example']);
    expect(glitch.askedDirectly, ['bank.ru']);
  });

  onEachEngine('sends only the listed sites through the VPN', (glitch) async {
    final harbor = await XrayServer.start('Harbor 01');
    await glitch.addSubscription([harbor.link]);
    await glitch.sendOnlyListedThroughVpn();
    await glitch.list('work.example', RuleOutcome.proxy);
    await glitch.connect();
    expect(await glitch.open('tracker.example'), Glitch.directPage);

    await glitch.list('tracker.example', RuleOutcome.reject);
    await glitch.connect();
    expect(await glitch.open('tracker.example'), isNull);
    expect(await glitch.open('work.example'), harbor.page);
    expect(await glitch.open('news.example'), Glitch.directPage);
    expect(await harbor.asked(), ['work.example']);
    expect(glitch.askedDirectly, ['tracker.example', 'news.example']);
  });

  onEachEngine('sends the site a rule names through the server of the rule, '
      'and the rest through the chosen one', (glitch) async {
    final harbor = await XrayServer.start('Harbor 01');
    final kestrel = await XrayServer.start('Kestrel 02');
    await glitch.addSubscription([harbor.link, kestrel.link]);
    await glitch.choose(harbor);
    await glitch.sendThrough(kestrel, 'work.example');
    await glitch.connect();
    expect(await glitch.open('work.example'), kestrel.page);
    expect(await glitch.open('news.example'), harbor.page);
    expect(await kestrel.asked(), ['work.example']);
    expect(await harbor.asked(), ['news.example']);
  });

  onEachEngine('names in a recording the way each site went', (glitch) async {
    final harbor = await XrayServer.start('Harbor 01');
    await glitch.addSubscription([harbor.link]);
    await glitch.list('bank.example', RuleOutcome.direct);
    await glitch.list('tracker.example', RuleOutcome.reject);
    await glitch.connect();
    await glitch.record();
    await glitch.open('news.example');
    await glitch.open('bank.example');
    await glitch.open('tracker.example');
    expect(await glitch.recorded(3), {
      'news.example': ProxyOutcome,
      'bank.example': DirectOutcome,
      'tracker.example': BlockOutcome,
    });
  });

  final adsList = recordOf(adsGeositeTag, [
    [
      // The domain and everything under it.
      ...[8, 2],
      ...[18, 'ads.example'.length, ...utf8.encode('ads.example')],
    ],
  ]);
  onEachEngine('goes on without a list whose file has not come or is cut '
      'short, and blocks by it once it is there', (glitch) async {
    final harbor = await XrayServer.start('Harbor 01');
    await glitch.addSubscription([harbor.link]);
    await glitch.readAdsFrom(adsList);
    await glitch.blockAds();
    await glitch.list('bank.example', RuleOutcome.direct);
    Future<void> goesOnThenBlocks() async {
      await glitch.connect();
      expect(await glitch.open('ads.example'), harbor.page);
      expect(await glitch.open('bank.example'), Glitch.directPage);
      await glitch.adsCome();
      await glitch.connect();
      expect(await glitch.open('ads.example'), isNull);
      expect(await glitch.open('news.example'), harbor.page);
    }

    await goesOnThenBlocks();
    await glitch.cutFilesShort();
    await goesOnThenBlocks();
    const once = ['ads.example', 'news.example'];
    expect(await harbor.asked(), [...once, ...once]);
  });
}
