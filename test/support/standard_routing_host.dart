// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';

import 'fixtures.dart';
import 'geo_downloads.dart';

/// A default group with a rule of each kind beside two provider groups, one
/// of them switched off: every row Standard Routing draws.
final _sampleGroups = [
  ruleGroupWithRules(
    rules: [
      routingRule(1, RuleKind.domain, 'sberbank.ru', RuleOutcome.direct),
      routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.direct),
      routingRule(3, RuleKind.geosite, 'ru', RuleOutcome.direct),
      routingRule(4, RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
      routingRule(5, RuleKind.domain, 'doubleclick.net', RuleOutcome.reject),
      routingRule(6, RuleKind.regexp, r'^x\d+\.example$', RuleOutcome.proxy),
    ],
  ),
  ruleGroupWithRules(
    id: 2,
    provider: true,
    providerId: 1,
    name: 'Example VPN',
    position: 1,
    rules: [
      routingRule(
        11,
        RuleKind.domain,
        'youtube.com',
        RuleOutcome.proxy,
        groupId: 2,
      ),
    ],
  ),
  ruleGroupWithRules(
    id: 3,
    provider: true,
    providerId: 2,
    name: 'Mug VPN',
    position: 2,
    enabled: false,
  ),
];

/// What Standard Routing reads, as plain values, so no stream outlives the
/// tree: [groups], the sample unless given, and the file with the countries'
/// addresses on its way at [geoipTransfer].
List<Override> standardRoutingOverrides({
  List<RuleGroupWithRules>? groups,
  GeoTransfer? geoipTransfer,
}) {
  final shown = groups ?? _sampleGroups;
  final downloads = GeoDownloads();
  if (geoipTransfer != null) downloads.progress(defaultGeoipUrl, geoipTransfer);
  return [
    standardRoutingProvider.overrideWith(
      (ref) => Stream.value(
        StandardProjection.read(
          mode: CatchAll.proxyAll,
          appKind: RuleKind.app,
          groups: shown,
        ),
      ),
    ),
    geoFileWaitsOverride(shown, downloads),
  ];
}
