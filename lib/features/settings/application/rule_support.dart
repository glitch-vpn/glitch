// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnDnsMode, VpnEngine;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/route_targets.dart';
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/routing_rules_service.dart';
import 'routing_notifier.dart';

part 'rule_support.g.dart';

/// Whether each rule would take effect on the engine the settings ask for, as
/// the service that assembles a session answers it: the screen marks a row from
/// this and never decides support itself. A rule of a group that is not in
/// force is judged as well, so switching the group on shows no surprise.
@riverpod
Map<int, RuleSupportState> ruleSupport(Ref ref) {
  final groups = ref.watch(routingControllerProvider).value?.groups;
  final preferences = ref.watch(preferencesProvider).value;
  final providers = ref.watch(configGroupsProvider).value;
  if (groups == null || preferences == null || providers == null) {
    return const {};
  }

  final engine = engineFor(preferences.engineMode) ?? VpnEngine.xray;
  final support = <int, RuleSupportState>{};
  for (final group in groups) {
    final assembled = const RoutingRulesService().assemble(
      engine: engine,
      platform: defaultRoutingPlatform(),
      plan: RoutingPlan(
        groups: [group.source],
        dns: const PlannedDns(mode: VpnDnsMode.normal),
        rules: const {},
        catchAll: preferences.catchAll,
      ),
      scope: const EveryProviderServers(),
      preferences: preferences,
      routes: resolveRoutes(
        groups: [group.source],
        providers: providers,
        engine: engine,
      ),
    );
    for (final entry in assembled.ruleSupport) {
      support[entry.ruleId] = entry.support;
    }
  }
  return support;
}
