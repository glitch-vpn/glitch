// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnDnsMode, VpnEngine;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show RuleOutcome;
import '../../../data/live_session.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/link_verdicts.dart';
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
RuleSupportReport ruleSupport(Ref ref) {
  final groups = ref.watch(routingControllerProvider).value?.groups;
  final preferences = ref.watch(preferencesProvider).value;
  final selection = preferences?.selection;
  final providers =
      ref
          .watch(
            storedPoolSourcesProvider(
              favourites:
                  selection == const SelectedBalancer(GroupKey.favourites),
              routeNames: true,
            ),
          )
          ?.groups;
  if (groups == null || preferences == null || providers == null) {
    return const RuleSupportReport(states: {}, engines: {});
  }

  final checked = ref.watch(linkVerdictsProvider);
  // A reload keeps the verdicts already in hand. A failed check has not said
  // whether a route's link is carried, so that route is left unmarked.
  final routesKnown = !checked.hasError;
  final verdicts = routesKnown ? checked.value : LinkVerdicts.empty;
  if (verdicts == null) {
    return const RuleSupportReport(states: {}, engines: {});
  }

  final every = [for (final group in groups) group.source];

  // The session the selection makes: the groups in force on it share one
  // engine and one set of the core's caps, as the connect settles them. A group
  // not in force is judged alone on the engine the settings ask for.
  final parse = ref.watch(storedLinkCacheProvider).parse;
  final reach = ref.watch(selectionReachProvider(selection));
  final inForce =
      reach == null
          ? const <RuleGroupWithRules>[]
          : groupsInForce(groups: every, scope: reach.scope);
  final sessionEngineChoice =
      reach?.engine ?? strategyEngineFor(preferences.engineMode);
  final inForceRoutes = resolveRoutes(
    groups: inForce,
    providers: providers,
    engine: sessionEngineChoice,
    verdicts: verdicts,
    parse: parse,
  );
  final inForceIds = {for (final group in inForce) group.group.id};

  final support = <int, RuleSupportState>{};
  final engines = <int, VpnEngine>{};
  for (final group in groups) {
    final live = inForceIds.contains(group.id);
    final engine =
        live
            ? sessionEngineChoice
            : engineFor(preferences.engineMode) ?? VpnEngine.xray;
    final routes =
        live
            ? inForceRoutes
            : resolveRoutes(
              groups: [group.source],
              providers: providers,
              engine: engine,
              verdicts: verdicts,
              parse: parse,
            );
    final assembled = const RoutingRulesService().assemble(
      engine: engine,
      platform: defaultRoutingPlatform(),
      plan: RoutingPlan(
        groups: [group.source],
        dns: const PlannedDns(mode: VpnDnsMode.normal),
        rules: const {},
        catchAll: preferences.catchAll,
      ),
      scope: const EveryProviderServers({}),
      preferences: preferences,
      routes: routes,
      geoRuleIdsWithoutFile: geoRouteRuleIdsWithoutFile(group.source, routes),
    );
    for (final entry in assembled.ruleSupport) {
      support[entry.ruleId] = entry.support;
      engines[entry.ruleId] = engine;
    }
  }
  if (!routesKnown) {
    for (final group in groups) {
      for (final view in group.rules) {
        if (view.rule.outcome != RuleOutcome.route) continue;
        final state = support[view.rule.id];
        if (state == RuleSupportState.targetMissing ||
            state == RuleSupportState.geoFileMissing) {
          continue;
        }
        support.remove(view.rule.id);
        engines.remove(view.rule.id);
      }
    }
  }
  return RuleSupportReport(states: support, engines: engines);
}

/// What the rule groups are read against: the servers of a session, and whether
/// they are those of Auto across every provider.
class GroupReach {
  const GroupReach({
    required this.scope,
    required this.everyProviderAuto,
    required this.engine,
  });

  final ServerScope scope;
  final bool everyProviderAuto;

  /// Null while the core has not said that one carries every server.
  final VpnEngine? engine;

  /// Whether [group] is switched on and still not in force. One applied to no
  /// servers says that itself.
  bool leavesOut(RuleGroupWithRules group) =>
      group.group.enabled &&
      !(group.serverGroupIds?.isEmpty ?? false) &&
      groupsInForce(groups: [group], scope: scope).isEmpty;
}

/// The reach of a session made on [selection]; null with none, and while its
/// pool is not known.
@riverpod
GroupReach? selectionReach(Ref ref, ServerSelection? selection) {
  final scope = ref.watch(choiceScopeProvider(selection));
  final pool = ref.watch(choicePoolProvider(selection));
  final groups = ref.watch(routingControllerProvider).value?.groups;
  final preferences = ref.watch(preferencesProvider).value;
  final providers =
      ref
          .watch(storedPoolSourcesProvider(favourites: false, routeNames: true))
          ?.groups;
  if (scope == null ||
      pool == null ||
      groups == null ||
      preferences == null ||
      providers == null) {
    return null;
  }
  final servers = [for (final pooled in pool.servers) pooled.parsed];
  final verdicts = ref.watch(linkVerdictsProvider).value ?? LinkVerdicts.empty;
  final fingerprint = pool.fingerprint ?? preferences.tlsFingerprint;
  final targets = routeTargetLinks(
    groupsInForce(
      groups: [for (final group in groups) group.source],
      scope: scope,
    ),
    providers,
    parse: ref.watch(storedLinkCacheProvider).parse,
  );
  final engine = sessionEngine(
    pool: servers,
    named: targets.named,
    firstHops: targets.firstHops,
    laterHops: targets.laterHops,
    available: ref.watch(availableEnginesProvider).value ?? const {},
    mode: preferences.engineMode,
    verdicts: verdicts,
    fingerprint: fingerprint,
  );
  return GroupReach(
    scope: scope,
    everyProviderAuto: selection!.choosesEveryProvider,
    engine:
        engine != null &&
                engineCarriesAll(
                  engine,
                  servers,
                  verdicts,
                  fingerprint: fingerprint,
                )
            ? engine
            : null,
  );
}

/// The reach the groups have now: of the connected session as it was started,
/// and with none, of the stored choice.
@riverpod
GroupReach? currentReach(Ref ref) {
  // Tells of every session put on record.
  ref.watch(handedOverServersProvider);
  final connected = ref.watch(reportedConnectedProvider);
  final active = ref.watch(activeConnectionProvider);
  final session = connected ? active.routing : null;
  final selection =
      session == null
          ? ref.watch(preferencesProvider).value?.selection
          : active.selection;
  final reach = ref.watch(selectionReachProvider(selection));
  if (session == null) return reach;
  return GroupReach(
    scope: session.scope,
    everyProviderAuto: selection?.choosesEveryProvider ?? false,
    engine: reach?.engine,
  );
}

/// What a session on [reach] takes from the rule groups and the settings.
@riverpod
RoutingPlan? reachPlan(Ref ref, GroupReach? reach) {
  final routing = ref.watch(routingControllerProvider).value;
  final preferences = ref.watch(preferencesProvider).value;
  if (reach == null || routing == null || preferences == null) return null;
  return planRouting(
    groups: [for (final group in routing.groups) group.source],
    scope: reach.scope,
    depth: routingDepthOf(preferences),
    preferences: preferences,
    engine: reach.engine ?? strategyEngineFor(preferences.engineMode),
  );
}

@riverpod
RoutingPlan? whatAppliesPlan(Ref ref, ServerSelection? selection) =>
    ref.watch(reachPlanProvider(ref.watch(selectionReachProvider(selection))));

/// What [ruleSupport] answers: each rule's state and the engine it was judged
/// on, which names the engine that ignores it.
class RuleSupportReport {
  const RuleSupportReport({required this.states, required this.engines});

  final Map<int, RuleSupportState> states;
  final Map<int, VpnEngine> engines;
}
