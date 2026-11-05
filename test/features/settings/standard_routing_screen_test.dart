// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.buildSync().settings.routing;

  Future<void> pumpBody(
    WidgetTester tester, {
    required int providerRules,
    VoidCallback? onOpenMode,
  }) async {
    final projection = StandardProjection.read(
      mode: CatchAll.proxyAll,
      appKind: RuleKind.app,
      groups: [
        ruleGroupWithRules(
          rules: [routingRule(1, RuleKind.keyword, 'ads', RuleOutcome.reject)],
        ),
        ruleGroupWithRules(
          id: 2,
          provider: true,
          name: 'Glitch VPN',
          position: 1,
          rules: [
            for (var index = 0; index < providerRules; index++)
              routingRule(
                10 + index,
                RuleKind.domain,
                'site$index.example',
                RuleOutcome.proxy,
                groupId: 2,
              ),
          ],
        ),
      ],
    );
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: StandardRoutingBody(onOpenMode: onOpenMode ?? () {}),
        ),
      ),
      overrides: [
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
        standardRoutingProvider.overrideWith((ref) => Stream.value(projection)),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  testWidgets('the count of rules left to Advanced opens the Mode setting', (
    tester,
  ) async {
    var opened = 0;
    await pumpBody(tester, providerRules: 0, onOpenMode: () => opened++);

    await tester.tap(find.text(labels.moreRules(n: 1)));
    await pumpFrames(tester);

    expect(opened, 1);
  });

  testWidgets('an opened provider group lists ten rules and counts the rest', (
    tester,
  ) async {
    await pumpBody(tester, providerRules: 13);

    await tester.tap(find.text('Glitch VPN'));
    await pumpFrames(tester);

    expect(find.textContaining('.example'), findsNWidgets(10));
    expect(find.text('site9.example'), findsOneWidget);
    expect(find.text('site10.example'), findsNothing);
    expect(find.text(labels.moreRules(n: 3)), findsOneWidget);
  });

  testWidgets('the link under an opened provider group opens Mode', (
    tester,
  ) async {
    var opened = 0;
    await pumpBody(tester, providerRules: 11, onOpenMode: () => opened++);

    await tester.tap(find.text('Glitch VPN'));
    await pumpFrames(tester);
    await tester.tap(find.text(labels.moreRules(n: 1)).last);
    await pumpFrames(tester);

    expect(opened, 1);
  });

  testWidgets('a provider group of ten rules has no link under it', (
    tester,
  ) async {
    await pumpBody(tester, providerRules: 10);

    await tester.tap(find.text('Glitch VPN'));
    await pumpFrames(tester);

    expect(find.textContaining('.example'), findsNWidgets(10));
    expect(find.textContaining('more rule'), findsOneWidget);
  });
}
