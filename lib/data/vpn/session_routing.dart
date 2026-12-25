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
import 'engine_support.dart' show storedBalancerStrategy;
import 'installed_apps_source.dart';
import 'route_targets.dart';
import 'routing_plan.dart';
import 'routing_rules_service.dart'
    show
        RoutingPlatform,
        RoutingRulesService,
        defaultRoutingPlatform,
        offerableRuleKinds;

/// What a session took of the routing, kept with its record so a later change
/// can be compared with it, after a relaunch too.
final class SessionRouting {
  const SessionRouting({
    required this.scope,
    required this.digest,
    this.awaited,
    this.engine,
    this.geoLists,
    this.refused,
  });

  /// The servers its groups were read for.
  final ServerScope scope;

  /// The [routingDigest] of what it took.
  final String digest;

  /// Set while a rule in force lacks its geo file and the app may still take it
  /// up by itself once the file is there.
  final AwaitedGeoFiles? awaited;

  /// The engine it runs on, whose settings alone reach it.
  final VpnEngine? engine;

  /// The geo lists it was given, each by the `geoReadOf` of the rules that read
  /// it: the name the core has for it, which is of the contents of its file. Those
  /// the core names as unread are not in force. Null on a record that does not say.
  final Map<String, String>? geoLists;

  /// The [routingDigest] of a change that did not come up in its place, so no
  /// process tries that one again.
  final String? refused;

  /// The same session once the app has tried that, which it does only once.
  SessionRouting get spent => SessionRouting(
    scope: scope,
    digest: digest,
    engine: engine,
    geoLists: geoLists,
    refused: refused,
  );

  SessionRouting refusing(String? change) => SessionRouting(
    scope: scope,
    digest: digest,
    awaited: awaited,
    engine: engine,
    geoLists: geoLists,
    refused: change,
  );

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
    if (engine case final engine?) 'engine': engine.name,
    if (geoLists case final lists?) 'geoLists': lists,
    if (refused case final refused?) 'refused': refused,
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
        engine: VpnEngine.values.asNameMap()[stored['engine']],
        geoLists: switch (stored['geoLists']) {
          final Map<Object?, Object?> lists => {
            for (final MapEntry(:key, :value) in lists.entries)
              '$key': '$value',
          },
          _ => null,
        },
        refused: switch (stored['refused']) {
          final String refused => refused,
          _ => null,
        },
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
  return _digestOf([
    _links(pool.servers.map((pooled) => pooled.parsed)),
    pool.xrayBalancerStrategy,
    pool.mihomoBalancerStrategy,
    fingerprint,
    preferences.effectiveProbeAddress,
    ..._targetLinks(targets),
  ]);
}

List<String> _links(Iterable<ParsedServer> servers) => [
  for (final server in servers) server.rawLink,
];

List<List<String>> _targetLinks(RouteTargetLinks targets) => [
  _links(targets.named),
  _links(targets.firstHops),
  _links(targets.laterHops),
  _links(targets.groupMembers),
];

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

/// One value for everything a person can change that a connect on [scope] takes,
/// from the rule groups, the settings and the servers: two that are equal make
/// the same session. [groups] are all the stored ones, since one that is not in
/// force can still name the geo file another reads.
///
/// [runs] says whether a session gets a geo rule: one without its file is left
/// out, so it changes nothing until the file is there.
///
/// What only one engine reads, the DNS and a balancer's strategy, is taken for
/// [engine], the one the session runs on, and for every engine where that is not
/// known.
///
/// [mode] is the session's, not the stored one, whose change has a path of its
/// own. A proxy's port and login count only in a proxy, and of the app rules only
/// the list an Android tunnel is given, each app in it taken for installed. A
/// rule of a kind [platform] does not carry is left out.
///
/// Of the servers it takes the links the user can edit, their own ones among
/// [serverIds] and behind the targets in force. A provider's links are not in it:
/// an update of the subscription moves them with nobody asking, and the session
/// goes on with those it has. The strategies count only where the session
/// balances, with more than one server in [serverIds].
String routingDigest({
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
  required AppPreferences preferences,
  required List<ProviderWithServers> providers,
  required List<int> serverIds,
  required ConnectionMode mode,
  required VpnEngine? engine,
  required bool Function(RoutingRule rule) runs,
  RoutingPlatform? platform,
}) {
  final onPlatform = platform ?? defaultRoutingPlatform();
  final kinds = offerableRuleKinds(onPlatform);
  final inForce = groupsInForce(groups: groups, scope: scope);
  final addressOf = geoAddresses(groups.map((entry) => entry.group));
  final splitApps =
      mode == ConnectionMode.vpn && onPlatform == RoutingPlatform.android
          ? (RoutingRulesService.splitTunnelApps(inForce, preferences.catchAll)
            ..sort())
          : const <String>[];
  final engines = engine == null ? VpnEngine.values : [engine];
  final proxy = preferences.proxy;
  final taken = [
    preferences.catchAll.name,
    preferences.disableIpv6,
    preferences.disableUdp,
    preferences.engineMode.name,
    _fingerprintOn(scope, providers) ?? preferences.tlsFingerprint,
    if (serverIds.length > 1)
      for (final engine in engines)
        storedBalancerStrategy(
          engine,
          xray: preferences.xrayBalancerStrategy,
          mihomo: preferences.mihomoBalancerStrategy,
        ),
    switch (mode) {
      ConnectionMode.vpn => null,
      ConnectionMode.systemProxy => [proxy.port],
      ConnectionMode.proxy => [
        proxy.port,
        if (proxy.auth) proxy.credentials?.digest,
      ],
    },
    preferences.effectiveProbeAddress,
    _ownLinks(inForce, providers, serverIds),
    for (final engine in engines)
      _dns(
        planDns(
          groups: groups,
          scope: scope,
          depth: routingDepthOf(preferences),
          preferences: preferences,
          engine: engine,
        ),
      ),
    if (splitApps.isNotEmpty) splitApps,
    for (final entry in inForce)
      if ([
            for (final rule in entry.rules)
              if (rule.kind != RuleKind.app &&
                  kinds.contains(rule.kind) &&
                  runs(rule))
                rule,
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

/// The fingerprint the providers of [scope] agree on, as a connect takes it.
String? _fingerprintOn(ServerScope scope, List<ProviderWithServers> providers) {
  final inScope = switch (scope) {
    ProviderServers(:final providerId) => {providerId},
    EveryProviderServers(:final providerIds) => providerIds,
    UnknownServers() => const <int>{},
  };
  final fingerprints = {
    for (final entry in providers)
      if (inScope.contains(entry.provider.id)) entry.provider.fingerprint,
  };
  return fingerprints.length == 1 ? fingerprints.single : null;
}

List<Object> _ownLinks(
  List<RuleGroupWithRules> inForce,
  List<ProviderWithServers> providers,
  List<int> serverIds,
) {
  final own = [
    for (final entry in providers)
      if (entry.provider.kind == ProviderKind.manual) entry,
  ];
  return [
    [
      for (final entry in own)
        for (final server in entry.servers)
          if (serverIds.contains(server.id)) server.rawLink,
    ],
    ..._targetLinks(routeTargetLinks(inForce, own)),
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
