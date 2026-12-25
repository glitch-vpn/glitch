// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/geo_files_note.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/geo/geo_file_waits.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fixtures.dart';
import '../../support/geo_downloads.dart';
import '../../support/pump_screen.dart';

const _providerGeositeUrl = 'https://provider.example.com/geosite.dat';

void main() {
  setUpAll(loadAppFonts);

  final t = AppLocale.en.buildSync();
  final unread = find.text(t.geo.refresh.unparseable);

  final groups = [
    ruleGroupWithRules(
      geositeUrl: typedGeositeUrl,
      rules: [
        routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.direct),
        routingRule(2, RuleKind.geosite, 'category-ru', RuleOutcome.direct),
        routingRule(3, RuleKind.geosite, adsGeositeTag, RuleOutcome.reject),
      ],
    ),
    ruleGroupWithRules(
      id: 2,
      provider: true,
      providerId: 1,
      name: 'Example VPN',
      position: 1,
      geositeUrl: _providerGeositeUrl,
      rules: [
        routingRule(11, RuleKind.geoip, 'ru', RuleOutcome.direct, groupId: 2),
        routingRule(
          12,
          RuleKind.geosite,
          'category-ru',
          RuleOutcome.direct,
          groupId: 2,
        ),
      ],
    ),
  ];

  Future<void> pumpStandard(
    WidgetTester tester,
    Map<String, String> lists,
  ) async {
    final downloads = GeoDownloads()..setUnread(lists);
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: StandardRoutingBody(onOpenMode: () {}),
        ),
      ),
      overrides: [
        preferencesProvider.overrideWith(
          (ref) => Stream.value(preferences(desktopAdvanced: false)),
        ),
        availableEnginesProvider.overrideWith(
          (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
        ),
        standardRoutingProvider.overrideWith(
          (ref) => Stream.value(
            StandardProjection.read(
              mode: CatchAll.proxyAll,
              appKind: RuleKind.app,
              groups: groups,
            ),
          ),
        ),
        geoFileWaitsOverride(groups, downloads),
      ],
      size: Size(ShellMode.mobile.frame.width, 2000),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  for (final (what, category) in [
    ('the ads preset', adsGeositeTag),
    ('a country', 'category-ru'),
  ]) {
    testWidgets('$what says that the engine could not read its list', (
      tester,
    ) async {
      await pumpStandard(tester, {'1 geosite:$category': typedGeositeUrl});
      expect(unread, findsOneWidget);
    });
  }

  testWidgets(
    "a provider's group says it closed, and its rule says it once the "
    'group is open',
    (tester) async {
      await pumpStandard(tester, {
        '2 geosite:category-ru': _providerGeositeUrl,
      });
      expect(unread, findsOneWidget);

      await tester.tap(find.text('Example VPN'));
      await tester.pumpAndSettle();
      expect(unread, findsNWidgets(2));
    },
  );

  testWidgets('no row says it while every list runs', (tester) async {
    await pumpStandard(tester, const {});
    expect(unread, findsNothing);
  });

  testWidgets(
    'Home says it of a file that is there, not that it has not come',
    (tester) async {
      await pumpScreen(
        tester,
        const Center(child: GeoFilesNote(wait: GeoFileFailed(geoListUnread))),
      );
      expect(unread, findsOneWidget);
      expect(find.text(t.subscription.geoFilesNotDownloaded), findsNothing);
    },
  );
}
