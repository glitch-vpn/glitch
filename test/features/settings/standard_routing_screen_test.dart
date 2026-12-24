// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/sources/rule_values.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RuleSupportState;
import 'package:glitch/features/settings/application/rule_support.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/add_rule_wizard.dart';
import 'package:glitch/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/panel_host.dart';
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
          name: 'Example VPN',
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

  testWidgets('a country in the other list says that it moves', (tester) async {
    final host = await pumpPanelHost(tester, mode: ShellMode.mobile);
    unawaited(
      showAddRuleWizard(
        host.context,
        host.ref,
        projection: StandardProjection.read(
          mode: CatchAll.proxyAll,
          appKind: RuleKind.app,
          groups: [
            ruleGroupWithRules(
              rules: [
                routingRule(1, RuleKind.geoip, 'cn', RuleOutcome.reject),
                routingRule(2, RuleKind.geosite, 'cn', RuleOutcome.reject),
              ],
            ),
          ],
        ),
      ),
    );
    await pumpFrames(tester);
    await tester.tap(find.text(labels.entryKind.country).last);
    await pumpFrames(tester);

    expect(find.text(labels.wizard.movesHere.block), findsOneWidget);

    await tester.tap(find.text('China'));
    await pumpFrames(tester);
    await tester.tap(find.text(labels.list.block).last);
    await pumpFrames(tester);

    expect(find.text(labels.wizard.movesHere.block), findsNothing);
  });

  testWidgets('an opened provider group lists ten rules and counts the rest', (
    tester,
  ) async {
    await pumpBody(tester, providerRules: 13);

    await tester.tap(find.text('Example VPN'));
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

    await tester.tap(find.text('Example VPN'));
    await pumpFrames(tester);
    await tester.tap(find.text(labels.moreRules(n: 1)).last);
    await pumpFrames(tester);

    expect(opened, 1);
  });

  testWidgets('a provider group of ten rules has no link under it', (
    tester,
  ) async {
    await pumpBody(tester, providerRules: 10);

    await tester.tap(find.text('Example VPN'));
    await pumpFrames(tester);

    expect(find.textContaining('.example'), findsNWidgets(10));
    expect(find.textContaining('more rule'), findsOneWidget);
  });

  testWidgets(
    'a row reads the override a scan of 5000 provider rules would name',
    (tester) async {
      const rules = 5000;
      const entries = 16;
      StandardProjection projection(String provider) => StandardProjection.read(
        mode: CatchAll.proxyAll,
        appKind: RuleKind.app,
        groups: [
          ruleGroupWithRules(
            rules: [
              routingRule(
                1,
                RuleKind.domain,
                'hit.example',
                RuleOutcome.direct,
              ),
              for (var index = 0; index < entries - 1; index++)
                routingRule(
                  2 + index,
                  RuleKind.domain,
                  'miss$index.example',
                  RuleOutcome.direct,
                ),
            ],
          ),
          ruleGroupWithRules(
            id: 2,
            provider: true,
            providerId: 2,
            name: provider,
            position: 1,
            rules: [
              for (var index = 0; index < rules - 1; index++)
                routingRule(
                  100 + index,
                  RuleKind.domain,
                  'p$index.example',
                  RuleOutcome.proxy,
                  groupId: 2,
                ),
              routingRule(
                100 + rules,
                RuleKind.domain,
                'hit.example',
                RuleOutcome.proxy,
                groupId: 2,
              ),
            ],
          ),
        ],
      );

      final initial = projection('North');
      for (final entry in initial.listed) {
        expect(
          initial.overrides[StandardProjection.overrideKeyOf(entry)],
          _scannedOverride(initial, entry),
          reason: entry.value,
        );
      }

      late void Function(StandardProjection) publish;
      await pumpScreen(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: StandardRoutingBody(onOpenMode: () {}),
          ),
        ),
        overrides: [
          preferencesProvider.overrideWith(
            (ref) => Stream.value(preferences()),
          ),
          standardRoutingProvider.overrideWith((ref) {
            final updates = StreamController<StandardProjection>();
            ref.onDispose(updates.close);
            publish = updates.add;
            updates.add(initial);
            return updates.stream;
          }),
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);
      expect(find.text('Overrides North rule'), findsOneWidget);
      expect(find.text('miss0.example'), findsOneWidget);

      publish(projection('South'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Overrides South rule'), findsOneWidget);
      expect(find.text('Overrides North rule'), findsNothing);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets('an empty list in Selected only says all traffic goes direct', (
    tester,
  ) async {
    final projection = StandardProjection.read(
      mode: CatchAll.directAll,
      appKind: RuleKind.app,
      groups: [ruleGroupWithRules()],
    );
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: StandardRoutingBody(onOpenMode: () {}),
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

    expect(find.text(labels.noRulesAllDirect), findsOneWidget);
    expect(find.text(labels.noRules), findsNothing);
  });

  testWidgets('an app rule a proxy leaves out says so', (tester) async {
    final projection = StandardProjection.read(
      mode: CatchAll.proxyAll,
      appKind: RuleKind.app,
      groups: [
        ruleGroupWithRules(
          rules: [
            routingRule(7, RuleKind.app, 'com.example.app', RuleOutcome.direct),
          ],
        ),
      ],
    );
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: StandardRoutingBody(onOpenMode: () {}),
        ),
      ),
      overrides: [
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
        standardRoutingProvider.overrideWith((ref) => Stream.value(projection)),
        ruleSupportProvider.overrideWith(
          (ref) => const RuleSupportReport(
            states: {7: RuleSupportState.requiresTunnel},
            engines: {},
          ),
        ),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);

    expect(find.text(labels.entryLeftOut.proxy), findsOneWidget);
    expect(find.text('com.example.app'), findsOneWidget);
  });
}

String? _scannedOverride(StandardProjection standard, StandardEntry entry) {
  if (standard.priority != StandardPriority.mine) return null;
  final keys = {
    for (final (kind, value) in rulesOfEntry(
      entry.kind,
      entry.value,
      standard.appKind,
    ))
      matcherKey(kind, value),
  };
  for (final provider in standard.providers) {
    if (!provider.group.enabled) continue;
    for (final rule in provider.rules) {
      if (rule.outcome != entry.outcome &&
          keys.contains(matcherKey(rule.kind, rule.value))) {
        return provider.label;
      }
    }
  }
  return null;
}
