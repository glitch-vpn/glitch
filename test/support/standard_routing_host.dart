// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/settings/application/geo_settings_controller.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';

import 'fixtures.dart';
import 'geo_settings_host.dart';

/// A default group with a rule of each kind beside two provider groups, one
/// of them switched off: every row Standard Routing draws.
final sampleStandardProjection = StandardProjection.read(
  mode: CatchAll.proxyAll,
  appKind: RuleKind.app,
  groups: [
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
  ],
);

GeoSourceView _geoSource({GeoDownload? download}) => GeoSourceView(
  url: 'https://example.com/geo.dat',
  fetchedAt: null,
  bytes: null,
  refusedTooLarge: false,
  download: download,
);

/// What Standard Routing reads, as plain values, so no stream outlives the
/// tree: [projection] and a geo state with the countries' file at
/// [geoipDownload].
List<Override> standardRoutingOverrides({
  StandardProjection? projection,
  GeoDownload? geoipDownload,
}) => [
  standardRoutingProvider.overrideWith(
    (ref) => Stream.value(projection ?? sampleStandardProjection),
  ),
  geoSettingsControllerProvider(
    groupId: 1,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(
    () => StaticGeoSettingsController(
      (_, _) => GeoSettingsState(
        geoip: _geoSource(download: geoipDownload),
        geosite: _geoSource(),
      ),
    ),
  ),
];
