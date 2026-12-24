// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';

import '../support/engines_host.dart';
import '../support/geo_dat_fixtures.dart';

void main() {
  group('Routing', () {
    onEachEngine('keeps ads from the server, beside a country sent direct', (
      glitch,
    ) async {
      final harbor = await glitch.addServer('Harbor 01');
      await glitch.blockAds();
      await glitch.list(
        'ru',
        RuleOutcome.direct,
        kind: StandardEntryKind.country,
      );
      await glitch.connect();
      expect(await glitch.open('ad.doubleclick.net'), isNull);
      expect(await glitch.open('bank.ru'), glitch.internet.page);
      expect(await glitch.open('news.example'), harbor.page);
      expect(harbor.asked, isNot(contains('ad.doubleclick.net')));
    });

    onEachEngine('sends only the listed sites through the VPN', (glitch) async {
      final harbor = await glitch.addServer('Harbor 01');
      await glitch.sendOnlyListedThroughVpn();
      await glitch.list('work.example', RuleOutcome.proxy);
      await glitch.list('tracker.example', RuleOutcome.reject);
      await glitch.connect();
      expect(await glitch.open('work.example'), harbor.page);
      expect(await glitch.open('tracker.example'), isNull);
      expect(await glitch.open('news.example'), glitch.internet.page);
    });

    for (final (fault, held) in [
      ('never came', null),
      ('is cut short', truncatedGeoFile),
    ]) {
      onEachEngine('goes on without a list whose file $fault', (glitch) async {
        final harbor = await glitch.addServer('Harbor 01');
        await glitch.readAdsFromOwnFile(held);
        await glitch.blockAds();
        await glitch.list('bank.example', RuleOutcome.direct);
        await glitch.connect();
        expect(await glitch.open('news.example'), harbor.page);
        expect(await glitch.open('bank.example'), glitch.internet.page);
      });
    }
  });
}
