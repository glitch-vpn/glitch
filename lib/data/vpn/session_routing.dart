// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../db/app_database.dart';
import '../db/tables.dart';
import '../geo/geo_wanted_tags.dart';
import '../repositories/route_target.dart';
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';
import '../sources/rule_values.dart';
import 'routing_plan.dart';
import 'routing_rules_service.dart' show RoutingRulesService;

/// What a session took of the routing, kept with its record so a later change
/// can be compared with it, after a relaunch too.
final class SessionRouting {
  const SessionRouting({required this.scope, required this.digest});

  /// The servers its groups were read for.
  final ServerScope scope;

  /// The [routingDigest] of what it took.
  final String digest;

  Map<String, Object> toJson() => {
    'digest': digest,
    ...switch (scope) {
      ProviderServers(:final providerId) => {'provider': providerId},
      EveryProviderServers(:final providerIds) => {
        'providers': providerIds.toList(),
      },
      UnknownServers() => const {},
    },
  };

  /// Null for anything [toJson] does not write.
  static SessionRouting? fromJson(Object? stored) => switch (stored) {
    {'digest': final String digest, 'provider': final int providerId} =>
      SessionRouting(scope: ProviderServers(providerId), digest: digest),
    {'digest': final String digest, 'providers': final List<Object?> ids}
        when ids.every((id) => id is int) =>
      SessionRouting(
        scope: EveryProviderServers(ids.cast<int>().toSet()),
        digest: digest,
      ),
    _ => null,
  };
}

/// One value for everything a connect on [scope] takes from the rule groups and
/// the settings: two that are equal make the same session. [groups] are all the
/// stored ones, since one that is not in force can still name the geo file
/// another reads.
///
/// [runs] says whether a session gets a geo rule: one without its file is left
/// out, so it changes nothing until the file is there.
///
/// The DNS is taken for every engine, as the one a session runs on is not known
/// after a relaunch. It is planned from the groups in force alone, as the connect
/// plans it, and the two change together (#1029).
String routingDigest({
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
  required AppPreferences preferences,
  required bool Function(RoutingRule rule) runs,
}) {
  final inForce = groupsInForce(groups: groups, scope: scope);
  final addressOf = geoAddresses(groups.map((entry) => entry.group));
  final apps = RoutingRulesService.appOutcomes(inForce, scope);
  final taken = [
    preferences.catchAll.name,
    preferences.disableIpv6,
    preferences.disableUdp,
    preferences.engineMode.name,
    preferences.tlsFingerprint,
    preferences.xrayBalancerStrategy,
    preferences.mihomoBalancerStrategy,
    for (final engine in VpnEngine.values)
      _dns(
        planDns(
          groups: inForce,
          scope: scope,
          depth: routingDepthOf(preferences),
          preferences: preferences,
          engine: engine,
        ),
      ),
    if (apps.withOnList case final outcomes?) _apps(outcomes) else null,
    _apps(apps.withoutOnList),
    for (final entry in inForce)
      if ([
            for (final rule in entry.rules)
              if (rule.kind != RuleKind.app && runs(rule)) rule,
          ]
          case final rules when rules.isNotEmpty)
        _rules(entry, rules, addressOf),
  ];
  return sha256.convert(utf8.encode(jsonEncode(taken))).toString();
}

/// Whether a connect made now gets [rule]: a geo rule needs its category in the
/// file that is held.
bool reachesNextSession(RoutingRule rule) => switch (rule.kind) {
  RuleKind.geoip || RuleKind.geosite => rule.geoTagPresent ?? false,
  RuleKind.domain ||
  RuleKind.full ||
  RuleKind.keyword ||
  RuleKind.regexp ||
  RuleKind.ip ||
  RuleKind.app ||
  RuleKind.process => true,
};

List<Object> _dns(PlannedDns dns) => [
  dns.mode.name,
  dns.servers,
  dns.directServers,
  dns.domainStrategy,
  [
    for (final name in dns.hosts.keys.toList()..sort()) [name, dns.hosts[name]],
  ],
];

List<Object> _apps(Map<String, RuleOutcome> outcomes) => [
  for (final app in outcomes.keys.toList()..sort()) [app, outcomes[app]!.name],
];

/// The rules of one group as the core tells them apart. The order counts only
/// among those that route to a target.
List<Object> _rules(
  RuleGroupWithRules entry,
  List<RoutingRule> rules,
  String Function(RuleGroup group, RuleKind kind) addressOf,
) {
  final matchers = <String>{};
  final routes = <Object>[];
  for (final rule in rules) {
    final key = matcherKey(rule.kind, rule.value);
    final file = switch (rule.kind) {
      RuleKind.geoip || RuleKind.geosite => addressOf(entry.group, rule.kind),
      _ => null,
    };
    if (rule.outcome == RuleOutcome.route) {
      routes.add([key, file, _target(entry.targets[rule.id])]);
    } else {
      matchers.add(jsonEncode([rule.outcome.name, key, file]));
    }
  }
  return [matchers.toList()..sort(), routes];
}

/// Where a `route` rule goes. A name counts only where the target is looked up
/// by it.
List<Object?>? _target(RouteTarget? target) =>
    target == null
        ? null
        : [
          target.kind.name,
          target.serverId,
          target.providerId,
          if (target.kind == RuleTargetKind.providerName) target.name,
          for (final hop in target.hops)
            target.isNamedChain ? hop.label : hop.serverId,
        ];
