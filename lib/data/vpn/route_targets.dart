// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../db/app_database.dart';
import '../db/tables.dart';
import '../repositories/active_connection.dart';
import '../repositories/config_repository.dart';
import '../repositories/route_target.dart';
import '../repositories/route_target_names.dart';
import '../repositories/rule_repository.dart';
import '../repositories/server_group.dart' show serversToPool;
import '../sources/link_label.dart';
import '../sources/link_parser.dart';
import '../sources/parsed_server.dart';
import 'engine_support.dart';
import 'link_verdicts.dart';

/// Why a rule that routes to a named target is sent to the core as a block.
enum RouteFault {
  /// What it named is gone: a deleted server, a chain that lost a hop, a name
  /// no server of the provider answers to, a provider with no servers.
  missing,

  /// The session's engine cannot carry what it named, or the core's caps are
  /// spent.
  notCarried,
}

/// What the `route` rules in force name, settled for one session: the targets
/// the core is handed, the id each rule's matchers go to, and the rules that go
/// to the core as a block instead.
class ResolvedRoutes {
  const ResolvedRoutes({
    this.targets = const VpnRouteTargets(),
    this.targetOfRule = const {},
    this.faultOfRule = const {},
  });

  static const none = ResolvedRoutes();

  final VpnRouteTargets targets;

  /// The core id of the target of each rule that reaches the core as a route.
  final Map<int, String> targetOfRule;

  /// Each rule sent as a block, and why.
  final Map<int, RouteFault> faultOfRule;

  bool get isEmpty => targets.isEmpty;

  /// What a `route` rule goes as. A rule this resolution never saw is missing,
  /// since it must never fall back to the proxy or to direct.
  RouteFault? faultOf(int ruleId) =>
      targetOfRule.containsKey(ruleId)
          ? null
          : faultOfRule[ruleId] ?? RouteFault.missing;
}

final _routeId = RegExp(r'^[sgnc]\d{1,15}$');

/// Whether [text] is an id `resolveRoutes` gives a target: a server `s12`, a
/// group `g3`, a named group `n7`, a chain `c9`.
bool isRouteId(String text) => _routeId.hasMatch(text);

/// The core's own plumbing tags, which no rule names.
const internalOutboundTags = {'exitecho', 'dns-out'};

final _xrayRouteTag = RegExp(r'^(?:rt|rb|rg|rc)-([a-z0-9]{1,16})(?:-\d+)?$');

/// The id of the target behind one of xray's tags: `rt-s5` the server, `rb-g3`
/// the group's balancer, `rg-g3-0` one of its members, `rc-c9` a chain. Null for
/// any other tag.
String? routeIdOfOutboundTag(String tag) =>
    _xrayRouteTag.firstMatch(tag)?.group(1);

/// The engine a session runs: one that carries the pool, the servers a rule
/// names one by one and every hop of a chain, else the pool's own, whose
/// named servers are then marked not carried. The connect and the marks on
/// the rules table both settle it here, so a row says what the connect will do.
VpnEngine? sessionEngine({
  required List<ParsedServer> pool,
  required List<ParsedServer> named,
  List<ParsedServer> firstHops = const [],
  List<ParsedServer> laterHops = const [],
  required Set<VpnEngine> available,
  required EngineMode mode,
  required LinkVerdicts verdicts,
  String? fingerprint,
}) {
  if (named.isNotEmpty || firstHops.isNotEmpty || laterHops.isNotEmpty) {
    final combined = selectEngine(
      available: candidateEngines(available),
      carriesAll:
          (engine) =>
              engineCarriesAll(
                engine,
                pool,
                verdicts,
                fingerprint: fingerprint,
              ) &&
              engineCarriesAll(engine, named, verdicts) &&
              firstHops.every(
                (hop) => engineCarriesFirstHop(engine, hop, verdicts),
              ) &&
              laterHops.every(
                (hop) => engineCarriesLaterHop(engine, hop, verdicts),
              ),
      mode: mode,
    );
    if (combined != null) return combined;
  }
  return engineForServers(
    pool,
    available,
    mode,
    verdicts: verdicts,
    fingerprint: fingerprint,
  );
}

typedef RouteTargetLinks =
    ({
      List<ParsedServer> named,
      List<ParsedServer> firstHops,
      List<ParsedServer> laterHops,
      List<ParsedServer> groupMembers,
    });

/// Links [sessionEngine] and [resolveRoutes] judge. A chain's first hop is
/// kept apart from the servers a rule names one by one: on xray the first hop
/// has to be chainable, and a named server does not. Group members are
/// filtered on the engine those settle, not counted toward it.
RouteTargetLinks routeTargetLinks(
  List<RuleGroupWithRules> groups,
  List<ProviderWithServers> providers, {
  LinkParseResult Function(String) parse = parseLink,
}) {
  final lookup = _ServerLookup(providers, parse);
  final named = <int>{};
  final firstHops = <int>{};
  final laterHops = <int>{};
  final groupMembers = <int>{};
  final counted = <_StoredTarget>{};
  for (final group in groups) {
    for (final rule in group.rules) {
      if (rule.outcome != RuleOutcome.route) continue;
      final stored = group.targets[rule.id];
      if (stored == null ||
          !counted.add((owner: group.group.providerId, target: stored))) {
        continue;
      }
      final target = lookup.settled(group, stored);
      switch (target.kind) {
        case RuleTargetKind.server:
          if (target.serverId case final id?) named.add(id);
        case RuleTargetKind.chain:
          if (target.hops.firstOrNull?.serverId case final id?) {
            firstHops.add(id);
          }
          laterHops.addAll(
            target.hops.skip(1).map((hop) => hop.serverId).nonNulls,
          );
        case RuleTargetKind.group:
        case RuleTargetKind.providerName:
          groupMembers.addAll(
            lookup.membersOf(group, target).map((saved) => saved.id),
          );
      }
    }
  }

  return (
    named: named.map(lookup.parsed).nonNulls.toList(),
    firstHops: firstHops.map(lookup.parsed).nonNulls.toList(),
    laterHops: laterHops.map(lookup.parsed).nonNulls.toList(),
    groupMembers: groupMembers.map(lookup.parsed).nonNulls.toList(),
  );
}

/// Settles every `route` rule of [groups] against what is stored and what
/// [engine] can carry. Targets that cannot be built are never dropped into the
/// proxy or direct: their rules are faults, and the connect sends them as a
/// block at the same tier.
ResolvedRoutes resolveRoutes({
  required List<RuleGroupWithRules> groups,
  required List<ProviderWithServers> providers,
  required VpnEngine engine,
  required LinkVerdicts verdicts,
  LinkParseResult Function(String) parse = parseLink,
}) {
  final lookup = _ServerLookup(providers, parse);
  final servers = <String, VpnRouteServer>{};
  final routeGroups = <String, VpnRouteGroup>{};
  final chains = <String, VpnRouteChain>{};
  // The core's caps count targets, not rules: rules that name the same servers
  // share the target of the first of them.
  final idOfNamedServers = <String, String>{};
  final idOfHops = <String, String>{};
  final targetOfRule = <int, String>{};
  final faultOfRule = <int, RouteFault>{};

  // A server not yet counted takes a place under the core's cap.
  bool roomFor(Iterable<String> serverIds, {int groupsAdded = 0}) =>
      {...servers.keys, ...serverIds}.length <= VpnRouteTargets.maxServers &&
      routeGroups.length + groupsAdded <= VpnRouteTargets.maxGroups;

  VpnRouteServer? serverTarget(int id) {
    final parsed = lookup.parsed(id);
    if (parsed == null) return null;
    return VpnRouteServer(id: 's$id', link: parsed.rawLink);
  }

  void settle(RuleGroupWithRules group, RoutingRule rule, RouteTarget stored) {
    final target = lookup.settled(group, stored);

    switch (target.kind) {
      case RuleTargetKind.server:
        final id = target.serverId;
        final parsed = id == null ? null : lookup.parsed(id);
        if (id == null || parsed == null) {
          faultOfRule[rule.id] = RouteFault.missing;
        } else if (!engineCarries(engine, parsed, verdicts)) {
          faultOfRule[rule.id] = RouteFault.notCarried;
        } else if (!roomFor(['s$id'])) {
          faultOfRule[rule.id] = RouteFault.notCarried;
        } else {
          servers['s$id'] = serverTarget(id)!;
          targetOfRule[rule.id] = 's$id';
        }
      case RuleTargetKind.group:
      case RuleTargetKind.providerName:
        final members = lookup.membersOf(group, target);
        if (members.isEmpty) {
          faultOfRule[rule.id] = RouteFault.missing;
          return;
        }
        final carried = [
          for (final saved in members)
            if (lookup.parsed(saved.id) case final parsed?
                when engineCarries(engine, parsed, verdicts))
              saved.id,
        ];
        final memberIds = [for (final id in carried) 's$id'];
        final namedServers = memberIds.join(',');
        final id =
            target.kind == RuleTargetKind.group
                ? 'g${target.providerId}'
                : idOfNamedServers[namedServers] ?? 'n${rule.id}';
        final known = routeGroups.containsKey(id);
        if (carried.isEmpty ||
            !roomFor(memberIds, groupsAdded: known ? 0 : 1)) {
          faultOfRule[rule.id] = RouteFault.notCarried;
          return;
        }
        for (final serverId in carried) {
          servers['s$serverId'] = serverTarget(serverId)!;
        }
        routeGroups[id] = VpnRouteGroup(id: id, servers: memberIds);
        if (target.kind == RuleTargetKind.providerName) {
          idOfNamedServers[namedServers] = id;
        }
        targetOfRule[rule.id] = id;
      case RuleTargetKind.chain:
        final ids = [for (final hop in target.hops) hop.serverId];
        final parsed =
            [
              for (final id in ids) id == null ? null : lookup.parsed(id),
            ].whereType<ParsedServer>().toList();
        if (ids.length < minChainHops || parsed.length != ids.length) {
          faultOfRule[rule.id] = RouteFault.missing;
          return;
        }
        // Two names of a profile may stand for one server, and one server may be
        // stored under two names. The core dials no server through itself.
        final carried =
            {for (final hop in parsed) linkWithoutName(hop.rawLink)}.length ==
                parsed.length &&
            engineCarriesFirstHop(engine, parsed.first, verdicts) &&
            parsed
                .skip(1)
                .every((hop) => engineCarriesLaterHop(engine, hop, verdicts));
        final hopIds = [for (final id in ids) 's$id'];
        final hops = hopIds.join(',');
        final id = idOfHops[hops] ?? 'c${rule.id}';
        if (!carried ||
            (!chains.containsKey(id) &&
                chains.length >= VpnRouteTargets.maxChains) ||
            !roomFor(hopIds)) {
          faultOfRule[rule.id] = RouteFault.notCarried;
          return;
        }
        for (final serverId in ids) {
          servers['s$serverId'] = serverTarget(serverId!)!;
        }
        chains[id] = VpnRouteChain(id: id, hops: hopIds);
        idOfHops[hops] = id;
        targetOfRule[rule.id] = id;
    }
  }

  // A profile may hold thousands of rules on one target. A target over the
  // core's caps stays over them, since places are only ever taken.
  final settledRule = <_StoredTarget, int>{};
  for (final group in groups) {
    for (final rule in group.rules) {
      if (rule.outcome != RuleOutcome.route) continue;
      final stored = group.targets[rule.id];
      if (stored == null) {
        faultOfRule[rule.id] = RouteFault.missing;
        continue;
      }
      final first = settledRule.putIfAbsent((
        owner: group.group.providerId,
        target: stored,
      ), () => rule.id);
      if (first == rule.id) {
        settle(group, rule, stored);
      } else if (targetOfRule[first] case final id?) {
        targetOfRule[rule.id] = id;
      } else {
        faultOfRule[rule.id] = faultOfRule[first]!;
      }
    }
  }

  return ResolvedRoutes(
    targets: VpnRouteTargets(
      servers: servers.values.toList(),
      groups: routeGroups.values.toList(),
      chains: chains.values.toList(),
    ),
    targetOfRule: targetOfRule,
    faultOfRule: faultOfRule,
  );
}

/// A rule's target as stored, and the provider of the group that holds the rule,
/// which decides whose names it may use.
typedef _StoredTarget = ({int? owner, RouteTarget target});

class _ServerLookup {
  _ServerLookup(
    List<ProviderWithServers> providers,
    LinkParseResult Function(String) parse,
  ) : _parse = _parsingOnce(parse) {
    for (final provider in providers) {
      _byProvider[provider.provider.id] = provider.servers;
      for (final saved in provider.servers) {
        _byId[saved.id] = saved;
      }
    }
  }

  final _byId = <int, SavedServer>{};
  final _byProvider = <int, List<SavedServer>>{};
  final _parsed = <int, ParsedServer?>{};
  final LinkParseResult Function(String) _parse;

  /// A connect hands over a bare parser, and every rule of a profile asks for
  /// the flags of the same few links.
  static LinkParseResult Function(String) _parsingOnce(
    LinkParseResult Function(String) parse,
  ) {
    final results = <String, LinkParseResult>{};
    return (link) => results[link] ??= parse(link);
  }

  /// Turns the names of [target] into servers. A name only one server has is
  /// that server: a group of one would take a place under the core's cap and
  /// stay out of the engine's choice.
  RouteTarget settled(RuleGroupWithRules group, RouteTarget target) =>
      withNamedServers(target, _namedAmong(group, target), parse: _parse);

  /// The servers a provider's group or a name stands for in a rule of [group].
  List<SavedServer> membersOf(RuleGroupWithRules group, RouteTarget target) =>
      target.kind == RuleTargetKind.group
          ? serversToPool(_serversOf(target.providerId)).toList()
          : serversNamed(
            target.name,
            _namedAmong(group, target),
            parse: _parse,
          );

  /// The servers the names of [target] are looked up among. The user's group
  /// may use any provider's names, as a copy of its rules does; a provider's
  /// group only its own.
  List<SavedServer> _namedAmong(RuleGroupWithRules group, RouteTarget target) {
    final owner = group.group.providerId;
    return owner == null || owner == target.providerId
        ? _serversOf(target.providerId)
        : const [];
  }

  List<SavedServer> _serversOf(int? providerId) =>
      _byProvider[providerId] ?? const [];

  /// The link of a stored server as the core reads it, null when it is gone
  /// or its link no longer parses.
  ParsedServer? parsed(int id) => _parsed.putIfAbsent(id, () {
    final saved = _byId[id];
    if (saved == null) return null;
    return switch (_parse(saved.rawLink)) {
      LinkParsed(:final server) => asPoolLink(server),
      _ => null,
    };
  });
}
