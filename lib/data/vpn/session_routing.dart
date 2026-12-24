// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../geo/geo_wanted_tags.dart';
import '../repositories/active_connection.dart' show ConnectPool;
import '../repositories/config_repository.dart' show ProviderWithServers;
import '../repositories/route_target.dart';
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';
import '../sources/link_parser.dart';
import '../sources/parsed_server.dart';
import '../sources/rule_values.dart';
import 'installed_apps_source.dart';
import 'route_targets.dart';
import 'routing_plan.dart';
import 'routing_rules_service.dart' show RoutingRulesService;

/// What a session took of the routing, kept with its record so a later change
/// can be compared with it, after a relaunch too.
final class SessionRouting {
  const SessionRouting({
    required this.scope,
    required this.digest,
    this.awaited,
  });

  /// The servers its groups were read for.
  final ServerScope scope;

  /// The [routingDigest] of what it took.
  final String digest;

  /// Set while a rule in force lacks its geo file and the app may still take it
  /// up by itself once the file is there.
  final AwaitedGeoFiles? awaited;

  /// The same session once the app has tried that, which it does only once.
  SessionRouting get spent => SessionRouting(scope: scope, digest: digest);

  Map<String, Object> toJson() => {
    'digest': digest,
    ...switch (scope) {
      ProviderServers(:final providerId) => {'provider': providerId},
      EveryProviderServers(:final providerIds) => {
        'providers': providerIds.toList(),
      },
      UnknownServers() => const {},
    },
    if (awaited case final awaited?) 'awaited': awaited.toJson(),
  };

  /// Null for anything [toJson] does not write.
  static SessionRouting? fromJson(Object? stored) {
    final scope = switch (stored) {
      {'provider': final int providerId} => ProviderServers(providerId),
      {'providers': final List<Object?> ids}
          when ids.every((id) => id is int) =>
        EveryProviderServers(ids.cast<int>().toSet()),
      _ => null,
    };
    if (scope == null) return null;
    return switch (stored) {
      {'digest': final String digest} => SessionRouting(
        scope: scope,
        digest: digest,
        awaited: AwaitedGeoFiles.fromJson((stored as Map)['awaited']),
      ),
      _ => null,
    };
  }
}

/// What a session connected with, against which a new one with the geo files it
/// lacked is held: the app reconnects by itself only onto the same connection
/// with more of the same rules.
final class AwaitedGeoFiles {
  const AwaitedGeoFiles({
    required this.asked,
    required this.connection,
    required this.engine,
    required this.carried,
  });

  /// The [routingDigest] with every rule counted, its file there or not.
  final String asked;

  /// The [connectionDigest].
  final String connection;
  final String engine;

  /// The [carriedRules].
  final Set<String> carried;

  /// Whether a session with [candidate] is this one with rules added.
  bool isWidenedBy(AwaitedGeoFiles candidate) =>
      candidate.asked == asked &&
      candidate.connection == connection &&
      candidate.engine == engine &&
      candidate.carried.length > carried.length &&
      candidate.carried.containsAll(carried);

  Map<String, Object> toJson() => {
    'asked': asked,
    'connection': connection,
    'engine': engine,
    'carried': carried.toList(),
  };

  static AwaitedGeoFiles? fromJson(Object? stored) => switch (stored) {
    {
      'asked': final String asked,
      'connection': final String connection,
      'engine': final String engine,
      'carried': final List<Object?> carried,
    }
        when carried.every((rule) => rule is String) =>
      AwaitedGeoFiles(
        asked: asked,
        connection: connection,
        engine: engine,
        carried: carried.cast<String>().toSet(),
      ),
    _ => null,
  };
}

/// One value for what a session is connected through: the links of [pool] in
/// their order, its strategies, the [fingerprint], the probe address and the
/// links of every target the rules in force name.
String connectionDigest({
  required ConnectPool pool,
  required String? fingerprint,
  required AppPreferences preferences,
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
  required List<ProviderWithServers> providers,
  LinkParseResult Function(String) parse = parseLink,
}) {
  final targets = routeTargetLinks(
    groupsInForce(groups: groups, scope: scope),
    providers,
    parse: parse,
  );
  List<String> links(Iterable<ParsedServer> servers) => [
    for (final server in servers) server.rawLink,
  ];
  return _digestOf([
    links(pool.servers.map((pooled) => pooled.parsed)),
    pool.xrayBalancerStrategy,
    pool.mihomoBalancerStrategy,
    fingerprint,
    preferences.effectiveProbeAddress,
    links(targets.named),
    links(targets.firstHops),
    links(targets.laterHops),
    links(targets.groupMembers),
  ]);
}

/// Every geo and `route` rule of [groups] on [scope] that is in [ruleIds], those
/// the session runs: its matcher, its outcome, the address of its file and the
/// target as [routes] sends it. No stored id is in it, since a refresh of the
/// subscription gives the same rules and servers new ones.
Set<String> carriedRules({
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
  required Set<int> ruleIds,
  required ResolvedRoutes routes,
}) {
  final addressOf = geoAddresses(groups.map((entry) => entry.group));
  final linkOf = {
    for (final server in routes.targets.servers) server.id: server.link,
  };
  final sent = {
    for (final id in linkOf.keys) id: ['server', linkOf[id]],
    for (final group in routes.targets.groups)
      group.id: ['group', for (final id in group.servers) linkOf[id]],
    for (final chain in routes.targets.chains)
      chain.id: ['chain', for (final id in chain.hops) linkOf[id]],
  };
  final inForce = groupsInForce(groups: groups, scope: scope);
  return {
    for (final (place, entry) in inForce.indexed)
      for (final rule in entry.rules)
        if (ruleIds.contains(rule.id) &&
            (_readsGeoFile(rule) || rule.outcome == RuleOutcome.route))
          _digestOf([
            place,
            rule.outcome.name,
            matcherKey(rule.kind, rule.value),
            _readsGeoFile(rule) ? addressOf(entry.group, rule.kind) : null,
            if (rule.outcome == RuleOutcome.route)
              routes.faultOf(rule.id)?.name ??
                  sent[routes.targetOfRule[rule.id]],
          ]),
  };
}

bool _readsGeoFile(RoutingRule rule) =>
    rule.kind == RuleKind.geoip || rule.kind == RuleKind.geosite;

String _digestOf(Object value) =>
    sha256.convert(utf8.encode(jsonEncode(value))).toString();

/// One value for everything a connect on [scope] takes from the rule groups and
/// the settings: two that are equal make the same session. [groups] are all the
/// stored ones, since one that is not in force can still name the geo file
/// another reads.
///
/// [runs] says whether a session gets a geo rule: one without its file is left
/// out, so it changes nothing until the file is there.
///
/// The DNS is taken for every engine, as the one a session runs on is not known
/// after a relaunch.
String routingDigest({
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
  required AppPreferences preferences,
  required bool Function(RoutingRule rule) runs,
}) {
  final inForce = groupsInForce(groups: groups, scope: scope);
  final addressOf = geoAddresses(groups.map((entry) => entry.group));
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
          groups: groups,
          scope: scope,
          depth: routingDepthOf(preferences),
          preferences: preferences,
          engine: engine,
        ),
      ),
    RoutingRulesService.splitTunnelApps(inForce, preferences.catchAll)..sort(),
    for (final entry in inForce)
      if ([
            for (final rule in entry.rules)
              if (rule.kind != RuleKind.app && runs(rule)) rule,
          ]
          case final rules when rules.isNotEmpty)
        _rules(entry, rules, addressOf),
  ];
  return _digestOf(taken);
}

/// [groups] for the [routingDigest], without the app rules that change nothing
/// on this device: those of an app it does not have, and off Android all of
/// them. Where the apps could not be read, every rule stays.
Future<List<RuleGroupWithRules>> withoutIdleAppRules(
  List<RuleGroupWithRules> groups,
  InstalledAppsSource apps,
) async {
  final named = {
    for (final group in groups)
      for (final rule in group.rules)
        if (rule.kind == RuleKind.app) rule.value.trim(),
  };
  if (named.isEmpty) return groups;
  final Set<String> installed;
  switch (await apps.installedPackages(named)) {
    case Ok(:final value):
      installed = value;
    case Err(failure: InstalledAppsUnsupported()):
      installed = const {};
    case Err(failure: InstalledAppsCoreError()):
      return groups;
  }
  return [
    for (final entry in groups)
      RuleGroupWithRules(
        group: entry.group,
        rules: [
          for (final rule in entry.rules)
            if (rule.kind != RuleKind.app ||
                installed.contains(rule.value.trim()))
              rule,
        ],
        providerName: entry.providerName,
        subscriptionOrigin: entry.subscriptionOrigin,
        serverGroupIds: entry.serverGroupIds,
        targets: entry.targets,
      ),
  ];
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
