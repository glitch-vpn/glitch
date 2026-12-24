// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';

import '../support/engines_host.dart';
import '../support/geo_dat_fixtures.dart';
import '../support/xray_server.dart';

/// A domain of a list, matched by the format's [type].
List<int> _domain(int type, List<int> value) => [
  ...[8, type],
  ...lengthDelimited(2, value),
];

void main() {
  Future<XrayServer> blocksBy(Glitch glitch, List<int> entry) async {
    final harbor = await XrayServer.start('Harbor 01');
    await glitch.addSubscription([harbor.link]);
    await glitch.readAdsFrom(recordOf(adsGeositeTag, [entry]));
    await glitch.blockAds();
    await glitch.connect();
    await glitch.adsCome();
    return harbor;
  }

  final emptyDomain = _domain(3, const []);
  for (final (name, entry) in [
    ('a bad expression', _domain(1, utf8.encode('ads('))),
    ('a domain that ends in a dot', _domain(2, utf8.encode('ads.example.'))),
    ('an empty domain', emptyDomain),
    ('a long text that is no text', _domain(2, List.filled(300 * 1024, 0xFF))),
  ]) {
    onEachEngine('connects on one press over a list with $name', (
      glitch,
    ) async {
      final harbor = await blocksBy(glitch, entry);
      await glitch.disconnect();
      await glitch.connect();
      expect(await glitch.open('news.example'), harbor.page);
    });
  }

  onEachEngine('reconnects over a list its engine refuses', (glitch) async {
    final harbor = await blocksBy(glitch, emptyDomain);
    await glitch.connect();
    expect(await glitch.open('news.example'), harbor.page);
  });
}
