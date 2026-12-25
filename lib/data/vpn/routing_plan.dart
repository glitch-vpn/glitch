// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../db/app_database.dart';
import '../db/tables.dart';
import '../net/address_policy.dart';
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';
import '../sources/rule_values.dart';
import 'engine_support.dart';

/// How much of the routing the user steers: Standard shows the user's rules and
/// each provider's on its own servers, Advanced the ordered list with every
/// group's reach and DNS.
enum RoutingDepth { standard, advanced }

/// The depth the stored preferences ask for, on either shell.
RoutingDepth routingDepthOf(AppPreferences preferences) =>
    preferences.desktopAdvanced ? RoutingDepth.advanced : RoutingDepth.standard;

/// The servers a session is made of, as far as a group's reach is concerned.
sealed class ServerScope {
  const ServerScope();

  /// Whether a group reaching the servers of [providerIds] applies to every
  /// server of this scope.
  bool isCoveredBy(Set<int> providerIds);

  /// The provider every server is of; null when there are several, or it is not
  /// known.
  int? get soleProviderId;
}

/// The session's servers all come from one provider.
final class ProviderServers extends ServerScope {
  const ProviderServers(this.providerId);

  final int providerId;

  @override
  bool isCoveredBy(Set<int> providerIds) => providerIds.contains(providerId);

  @override
  int get soleProviderId => providerId;
}

/// Auto across providers: the servers of every provider in the pool, the user's
/// own included. [providerIds] are the providers the pool takes servers from.
final class EveryProviderServers extends ServerScope {
  const EveryProviderServers(this.providerIds);

  final Set<int> providerIds;

  /// A group applies under Auto only where it applies to every provider of the
  /// pool: the balancer may land on any of them, so a group that misses one
  /// would be in force on some of the session's servers and not on others.
  @override
  bool isCoveredBy(Set<int> reached) =>
      providerIds.isNotEmpty && reached.containsAll(providerIds);

  @override
  int? get soleProviderId =>
      providerIds.length == 1 ? providerIds.single : null;
}

/// No record names the servers of the session, so every group with a reach could
/// be in force.
final class UnknownServers extends ServerScope {
  const UnknownServers();

  @override
  bool isCoveredBy(Set<int> providerIds) => providerIds.isNotEmpty;

  @override
  int? get soleProviderId => null;
}

/// The groups a session on [scope] reads, in the order they are read.
///
/// A group is in force when it is enabled and its reach covers the scope. A
/// provider's group reaches its own provider's servers. A group of the user's
/// own reaches every server, or the server groups it was set to; a set left
/// empty reaches none. Under [EveryProviderServers] a group is in force only if
/// it covers every provider of the pool, so a group of one provider is in force
/// there only when the pool holds that provider alone. The set of a user's group
/// is in force in Standard too, where it is not drawn.
List<RuleGroupWithRules> groupsInForce({
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
}) {
  bool applies(RuleGroupWithRules entry) {
    final providerId = entry.group.providerId;
    if (providerId != null) return scope.isCoveredBy({providerId});
    final chosen = entry.serverGroupIds;
    if (chosen == null) return true;
    return scope.isCoveredBy(chosen);
  }

  return [
    for (final group in groups)
      if (group.group.enabled && applies(group)) group,
  ]..sort((a, b) {
    final byPosition = a.group.position.compareTo(b.group.position);
    return byPosition != 0 ? byPosition : a.group.id.compareTo(b.group.id);
  });
}

/// The DNS a session uses, and for each field the group it comes from; a field
/// with no group is the app's or the engine's own.
class PlannedDns {
  const PlannedDns({
    this.servers = const [],
    this.serversFrom,
    this.directServers = const [],
    this.directServersFrom,
    this.domainStrategy = '',
    this.domainStrategyFrom,
    this.hosts = const {},
    required this.mode,
  });

  final List<String> servers;
  final RuleGroupWithRules? serversFrom;
  final List<String> directServers;
  final RuleGroupWithRules? directServersFrom;
  final String domainStrategy;
  final RuleGroupWithRules? domainStrategyFrom;
  final Map<String, List<String>> hosts;
  final VpnDnsMode mode;
}

/// One rule that reaches the engine and the group it was read from.
class PlannedRule {
  const PlannedRule({required this.rule, required this.from});

  final RoutingRule rule;
  final RuleGroupWithRules from;
}

/// Everything a session takes from the rule groups and the settings, decided
/// once: the connect hands it to the core and the screen that explains a
/// session reads the same object.
class RoutingPlan {
  const RoutingPlan({
    required this.groups,
    required this.dns,
    required this.rules,
    required this.catchAll,
  });

  /// The groups in force, in the order the router reads them.
  final List<RuleGroupWithRules> groups;
  final PlannedDns dns;

  /// The rules that decide, per outcome, in reading order. A matcher a higher
  /// group already decided is not listed again.
  final Map<RuleOutcome, List<PlannedRule>> rules;
  final CatchAll catchAll;
}

RoutingPlan planRouting({
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
  required RoutingDepth depth,
  required AppPreferences preferences,
  required VpnEngine engine,
}) {
  final inForce = groupsInForce(groups: groups, scope: scope);
  return RoutingPlan(
    groups: inForce,
    dns: planDns(
      groups: groups,
      scope: scope,
      depth: depth,
      preferences: preferences,
      engine: engine,
    ),
    rules: _mergedRules(inForce, preferences.catchAll),
    catchAll: preferences.catchAll,
  );
}

/// The DNS of [planRouting] alone. With no [engine] it is what was chosen,
/// whichever engine can read it.
PlannedDns planDns({
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
  required RoutingDepth depth,
  required AppPreferences preferences,
  required VpnEngine? engine,
}) {
  final inForce = groupsInForce(groups: groups, scope: scope);
  final defaultGroup =
      inForce.where((group) => group.group.isDefault).firstOrNull;
  return switch (depth) {
    RoutingDepth.advanced => _advancedDns(
      engine,
      preferences,
      inForce,
      defaultGroup,
    ),
    RoutingDepth.standard => _standardDns(
      engine,
      preferences,
      scope,
      inForce,
      defaultGroup,
      groups.where((group) => group.group.isDefault).firstOrNull,
    ),
  };
}

/// The addresses Standard's presets name, which the migration to the schema
/// that stores the choice recognises the same way.
const standardDnsPresets = {
  StandardDns.cloudflare: '1.1.1.1',
  StandardDns.quad9: '9.9.9.9',
  StandardDns.adguard: '94.140.14.14',
  StandardDns.google: '8.8.8.8',
};

PlannedDns _advancedDns(
  VpnEngine? engine,
  AppPreferences preferences,
  List<RuleGroupWithRules> inForce,
  RuleGroupWithRules? defaultGroup,
) {
  final servers = _firstResolvers(
    inForce,
    (group) => _cleanResolvers(engine, group, group.group.dnsServers),
  );
  final direct = _firstResolvers(
    inForce,
    (group) => _cleanResolvers(engine, group, group.group.dnsDirectServers),
  );
  final strategy = _firstStrategy(
    inForce,
    (group) => _cleanStrategy(engine, group.group.domainStrategy),
  );
  return _planned(
    preferences,
    defaultGroup,
    servers: servers,
    direct: direct,
    strategy: strategy,
  );
}

PlannedDns _standardDns(
  VpnEngine? engine,
  AppPreferences preferences,
  ServerScope scope,
  List<RuleGroupWithRules> inForce,
  RuleGroupWithRules? defaultGroup,
  // Custom is the user's own text, so it is read whether or not the default
  // group's rules are switched on.
  RuleGroupWithRules? customDnsGroup,
) {
  final providerId = scope.soleProviderId;
  final providerGroup =
      providerId == null
          ? null
          : inForce
              .where((group) => group.group.providerId == providerId)
              .firstOrNull;
  final choice = preferences.standardDns;

  final ({List<String> value, RuleGroupWithRules? from}) servers;
  switch (choice) {
    case StandardDns.automatic:
      servers = (value: const [], from: null);
    case StandardDns.provider:
      servers = _firstResolvers([
        if (providerGroup != null) providerGroup,
      ], (group) => _cleanResolvers(engine, group, group.group.dnsServers));
    case StandardDns.custom:
      servers = _firstResolvers([
        if (customDnsGroup != null) customDnsGroup,
      ], (group) => _cleanResolvers(engine, group, group.group.dnsServers));
    case StandardDns.cloudflare ||
        StandardDns.quad9 ||
        StandardDns.adguard ||
        StandardDns.google:
      servers = (value: [standardDnsPresets[choice]!], from: null);
  }

  final others = [
    if (choice == StandardDns.provider && providerGroup != null) providerGroup,
    if (defaultGroup != null) defaultGroup,
  ];
  return _planned(
    preferences,
    defaultGroup,
    servers: servers,
    direct: _firstResolvers(
      others,
      (group) => _cleanResolvers(engine, group, group.group.dnsDirectServers),
    ),
    strategy: _firstStrategy(
      others,
      (group) => _cleanStrategy(engine, group.group.domainStrategy),
    ),
  );
}

PlannedDns _planned(
  AppPreferences preferences,
  RuleGroupWithRules? defaultGroup, {
  required ({List<String> value, RuleGroupWithRules? from}) servers,
  required ({List<String> value, RuleGroupWithRules? from}) direct,
  required ({String value, RuleGroupWithRules? from}) strategy,
}) => PlannedDns(
  servers: servers.value,
  serversFrom: servers.from,
  directServers: direct.value,
  directServersFrom: direct.from,
  domainStrategy: strategy.value,
  domainStrategyFrom: strategy.from,
  hosts: defaultGroup == null ? const {} : _hosts(defaultGroup.group.dnsHosts),
  mode: preferences.fakeIp ? VpnDnsMode.fakeIp : VpnDnsMode.normal,
);

/// The first group of [groups] whose [read] answers something, and that answer;
/// with none, [none] and no group.
({List<String> value, RuleGroupWithRules? from}) _firstResolvers(
  List<RuleGroupWithRules> groups,
  List<String> Function(RuleGroupWithRules group) read,
) {
  for (final group in groups) {
    final value = read(group);
    if (value.isNotEmpty) return (value: value, from: group);
  }
  return (value: const [], from: null);
}

({String value, RuleGroupWithRules? from}) _firstStrategy(
  List<RuleGroupWithRules> groups,
  String Function(RuleGroupWithRules group) read,
) {
  for (final group in groups) {
    final value = read(group);
    if (value.isNotEmpty) return (value: value, from: group);
  }
  return (value: '', from: null);
}

/// The [allowedResolvers] of a group that the engine can read: an entry it
/// cannot is left out of any of them.
List<String> _cleanResolvers(
  VpnEngine? engine,
  RuleGroupWithRules group,
  String? stored,
) => [
  for (final resolver in allowedResolvers(group, stored))
    if (engine == null || supportsResolver(engine, resolver)) resolver,
];

/// The resolvers a group may hand an engine. A provider's are held to
/// the policy its subscription's origin sets and lose their `#…` fragment, in
/// whatever the group applies to. Those of the user's own groups stand as
/// typed: what a routing link brings is judged before it is stored.
List<String> allowedResolvers(RuleGroupWithRules group, String? stored) {
  final entries = _stringList(stored);
  if (group.group.providerId == null) return entries;
  return [
    for (final entry in entries)
      if (_withoutFragment(entry) case final resolver
          when resolver.isNotEmpty &&
              resolverAllowed(group.subscriptionOrigin, resolver))
        resolver,
  ];
}

/// A strategy the engine lists, lower-cased; anything else is no strategy.
String _cleanStrategy(VpnEngine? engine, String? stored) {
  final value = stored?.trim().toLowerCase() ?? '';
  final known = engine == null || domainStrategiesFor(engine).contains(value);
  return known ? value : '';
}

/// mihomo reads a nameserver's `#…` as the interface or proxy to dial it
/// through, `#DIRECT` among them. A provider cannot know the user's interfaces
/// and must not move its resolver off the tunnel, so its entries lose the
/// fragment; the user's own keep it.
String _withoutFragment(String resolver) {
  final at = resolver.indexOf('#');
  return at < 0 ? resolver : resolver.substring(0, at).trimRight();
}

/// False for a rule that matches nothing: one the session leaves out, and an
/// `ip` value the core reads as a domain.
bool _canAct(RoutingRule rule) =>
    rule.kind == RuleKind.ip
        ? isWellFormedMatcher(rule.kind, rule.value)
        : reachesSession(rule.kind, rule.value);

/// The ids of the providers' `app:` rules that would undo the user's own in
/// `direct-all`: an `app → direct` for an app they send through the VPN, and
/// every `app → proxy` while they send sites through it or block them and chose
/// no app among [installedApps], since a tunnel of listed apps loses those sites
/// in the rest. Null [installedApps] stands for every app.
Set<int> providerAppRulesGivingWay(
  List<RuleGroupWithRules> inForce,
  CatchAll catchAll, [
  Set<String>? installedApps,
]) {
  if (catchAll == CatchAll.proxyAll) return const {};
  bool isApp(RoutingRule rule) => rule.kind == RuleKind.app;
  final (own, providers) = (<RoutingRule>[], <RoutingRule>[]);
  for (final group in inForce) {
    (group.group.providerId == null ? own : providers).addAll(group.rules);
  }
  // Reversed, so the first rule naming an app decides it.
  final apps = {
    for (final rule in own.reversed.where(isApp))
      if (installedApps?.contains(rule.value.trim()) ?? true)
        rule.value.trim(): rule.outcome,
  };
  final sitesNeedEveryApp =
      !apps.containsValue(RuleOutcome.proxy) &&
      own.any(
        (rule) =>
            !const {RuleKind.app, RuleKind.process}.contains(rule.kind) &&
            rule.outcome != RuleOutcome.direct,
      );
  return {
    for (final rule in providers.where(isApp))
      if (rule.outcome == RuleOutcome.proxy
          ? sitesNeedEveryApp
          : apps[rule.value.trim()] == RuleOutcome.proxy)
        rule.id,
  };
}

Map<RuleOutcome, List<PlannedRule>> _mergedRules(
  List<RuleGroupWithRules> inForce,
  CatchAll catchAll,
) {
  final givingWay = providerAppRulesGivingWay(inForce, catchAll);
  const strength = {
    RuleOutcome.reject: 0,
    RuleOutcome.direct: 1,
    RuleOutcome.route: 2,
    RuleOutcome.proxy: 3,
  };

  // A matcher the first group naming it decides, by the strongest outcome it
  // has there. A process is the exception until the core reads groups for it:
  // the strongest outcome of any group decides. An app goes by its first rule.
  final decided = <String, PlannedRule>{};
  final order = <String>[];
  for (final group in inForce) {
    for (final rule in group.rules) {
      if (!_canAct(rule) || givingWay.contains(rule.id)) continue;
      final key = matcherKey(rule.kind, rule.value);
      final held = decided[key];
      if (held == null) {
        order.add(key);
        decided[key] = PlannedRule(rule: rule, from: group);
      } else if ((rule.kind == RuleKind.process ||
              (rule.kind != RuleKind.app && identical(held.from, group))) &&
          strength[rule.outcome]! < strength[held.rule.outcome]!) {
        decided[key] = PlannedRule(rule: rule, from: group);
      }
    }
  }

  final byOutcome = {
    for (final outcome in RuleOutcome.values) outcome: <PlannedRule>[],
  };
  for (final key in order) {
    final planned = decided[key]!;
    byOutcome[planned.rule.outcome]!.add(planned);
  }
  return byOutcome;
}

/// name → addresses, tolerant of a single-string value; a name or an address
/// that is not a non-empty string is skipped, and a name left with none is
/// dropped. Malformed JSON yields no hosts rather than raising.
Map<String, List<String>> _hosts(String? json) {
  if (json == null) return const {};
  try {
    final decoded = jsonDecode(json);
    if (decoded is Map) {
      final hosts = <String, List<String>>{};
      decoded.forEach((key, value) {
        if (key is! String || key.trim().isEmpty) return;
        final addresses = _addresses(value);
        if (addresses.isNotEmpty) hosts[key.trim()] = addresses;
      });
      return hosts;
    }
  } on FormatException catch (_) {}
  return const {};
}

List<String> _addresses(Object? value) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? const [] : [trimmed];
  }
  if (value is List) {
    return [
      for (final entry in value)
        if (entry is String && entry.trim().isNotEmpty) entry.trim(),
    ];
  }
  return const [];
}

List<String> _stringList(String? json) {
  if (json == null) return const [];
  try {
    final decoded = jsonDecode(json);
    if (decoded is List) {
      return [
        for (final entry in decoded)
          if (entry is String && entry.trim().isNotEmpty) entry.trim(),
      ];
    }
  } on FormatException catch (_) {}
  return const [];
}
