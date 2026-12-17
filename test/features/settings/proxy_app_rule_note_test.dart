// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/rule_support.dart';
import 'package:glitch/features/settings/presentation/what_applies_panel.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnDnsMode;

import '../../support/advanced_routing_host.dart';
import '../../support/fixtures.dart';
import '../../support/panel_host.dart';

class _HeldRouting extends RoutingController {
  _HeldRouting(this._state);

  final RoutingState _state;

  @override
  Stream<RoutingState> build() => Stream.value(_state);
}

void main() {
  testWidgets('What applies names an app rule a proxy leaves out', (
    tester,
  ) async {
    final group = ruleGroupWithRules(
      rules: [
        routingRule(7, RuleKind.app, 'com.example.app', RuleOutcome.direct),
      ],
    );
    final plan = RoutingPlan(
      groups: [group],
      dns: const PlannedDns(mode: VpnDnsMode.normal),
      rules: {
        RuleOutcome.direct: [
          PlannedRule(rule: group.rules.single, from: group),
        ],
      },
      catchAll: CatchAll.proxyAll,
    );
    final host = await pumpPanelHost(
      tester,
      overrides: [
        routingControllerProvider.overrideWith(
          () => _HeldRouting(
            RoutingState(
              groups: [
                routingGroup(
                  id: 1,
                  position: 0,
                  isDefault: true,
                  rules: [
                    ruleView(
                      7,
                      RuleKind.app,
                      'com.example.app',
                      RuleOutcome.direct,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(selection: const SelectedAllProviders()),
          ),
        ),
        configGroupsProvider.overrideWith(
          (ref) => Stream.value(const <ProviderWithServers>[]),
        ),
        whatAppliesPlanProvider.overrideWith((ref, selection) => plan),
        ruleSupportProvider.overrideWith(
          (ref) => const RuleSupportReport(
            states: {7: RuleSupportState.requiresTunnel},
            engines: {},
          ),
        ),
      ],
    );
    unawaited(showWhatApplies(host.context));
    await tester.pump();
    await tester.pump();

    expect(find.text('com.example.app'), findsOneWidget);
    expect(
      find.text(
        AppLocale.en.translations.settings.routing.entryLeftOut.android,
      ),
      findsOneWidget,
    );
  });
}
