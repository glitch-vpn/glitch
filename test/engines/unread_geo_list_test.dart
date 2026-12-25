// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_file_waits.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/engines_host.dart';
import '../support/geo_dat_fixtures.dart';
import '../support/until.dart';
import '../support/xray_server.dart';

/// A domain of a list, matched by the format's [type].
List<int> _domain(int type, List<int> value) => [
  ...[8, type],
  ...lengthDelimited(2, value),
];

final _adsExample = _domain(2, utf8.encode('ads.example'));

/// A country's sites, which a rule of their own reads from the same file.
final _country = recordOf('category-ru', [
  _domain(2, utf8.encode('bank.example')),
]);

Uint8List _adsWith([List<int>? entry]) => datOf([
  recordOf(adsGeositeTag, [_adsExample, if (entry != null) entry]),
  _country,
]);

void main() {
  Future<XrayServer> blocksBy(Glitch glitch, Uint8List file) async {
    final harbor = await XrayServer.start('Harbor 01');
    await glitch.addSubscription([harbor.link]);
    await glitch.readAdsFrom(file);
    await glitch.blockAds();
    await glitch.list('ru', RuleOutcome.reject);
    await glitch.list('plain.example', RuleOutcome.reject);
    await glitch.connect();
    await glitch.adsCome();
    await glitch.connect();
    return harbor;
  }

  // Xray passes over an entry it cannot use and keeps the rest of the list.
  for (final (name, entry, readers) in [
    ('a bad expression', _domain(1, utf8.encode('ads(')), {VpnEngine.xray}),
    (
      'a domain that ends in a dot',
      _domain(2, utf8.encode('other.example.')),
      {VpnEngine.xray},
    ),
    ('an empty domain', _domain(3, const []), {VpnEngine.xray}),
    // A keyword that is in every name.
    ('an entry with nothing in it', const <int>[], const <VpnEngine>{}),
    (
      'a long text that is no text',
      _domain(2, List.filled(300 * 1024, 0xFF)),
      const <VpnEngine>{},
    ),
  ]) {
    for (final engine in VpnEngine.values) {
      onEachEngine(
        engines: [engine],
        'connects on one press over a list with '
        '$name, and every other rule acts',
        (glitch) async {
          final harbor = await blocksBy(glitch, _adsWith(entry));
          await glitch.disconnect();
          await glitch.connect();
          expect(glitch.starts, 1);

          expect(await glitch.open('news.example'), harbor.page);
          expect(await glitch.open('bank.example'), isNull);
          expect(await glitch.open('plain.example'), isNull);
          final reads = readers.contains(engine);
          expect(
            await glitch.open('ads.example'),
            reads ? isNull : harbor.page,
          );
          expect(
            await glitch.adsWait(),
            reads ? isNull : const GeoFileFailed(geoListUnread),
          );
        },
      );
    }
  }

  onEachEngine('takes a mended list up with a reconnect it says is owed', (
    glitch,
  ) async {
    final harbor = await blocksBy(
      glitch,
      _adsWith(_domain(2, List.filled(300 * 1024, 0xFF))),
    );
    expect(await glitch.open('ads.example'), harbor.page);
    expect(glitch.filesChangedSince, isFalse);

    await glitch.adsChangeTo(_adsWith());
    await until(() => glitch.filesChangedSince);
    expect(await glitch.adsWait(), isNull);

    await glitch.connect();
    expect(await glitch.open('ads.example'), isNull);
    expect(await glitch.adsWait(), isNull);
    expect(glitch.filesChangedSince, isFalse);
  });
}
