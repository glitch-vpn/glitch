// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../db/app_database.dart';
import '../db/tables.dart';
import '../geo/geo_file_tags.dart';
import '../geo/geo_file_waits.dart' show connectNeedsGeoFile, waitsForGeoFile;
import '../geo/geo_rule_validation.dart';
import '../geo/geo_wanted_tags.dart';
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';
import '../sources/rule_values.dart';
import 'route_targets.dart';
import 'routing_plan.dart';

/// Where the assembled routing will run. A data-layer input rather than a sniff
/// inside the assembler: platform resolution is isolated to
/// [defaultRoutingPlatform], and everything downstream is a pure function of the
/// platform it is handed.
enum RoutingPlatform { android, desktop }

/// The one place the running platform is resolved for routing. Android is its
/// own split-tunnel world; every other target is treated as desktop. Callers
/// take this at a boundary and pass it in — the assembler above stays a pure
/// function of the platform it is handed.
RoutingPlatform defaultRoutingPlatform() =>
    defaultTargetPlatform == TargetPlatform.android
        ? RoutingPlatform.android
        : RoutingPlatform.desktop;

/// The rule kinds a routing group offers for editing on [platform]. `app` is
/// Android's split-tunnel handle and appears there only; `process` is the
/// desktop exe matcher and is withheld on Android, where `app` already covers
/// it (`docs/map/vpn.md`). Every other kind is offered everywhere. This is the
/// offer set, not the support set: whether an offered rule then takes effect on
/// the active engine is [RuleSupport], resolved at assembly.
List<RuleKind> offerableRuleKinds(RoutingPlatform platform) => [
  for (final kind in _offerOrder)
    if (_offerable(kind, platform)) kind,
];

/// The order the dropdown lists them in: free-form matchers first, then the
/// address and geo matchers, then the platform-specific app/process handles.
const _offerOrder = <RuleKind>[
  RuleKind.domain,
  RuleKind.full,
  RuleKind.keyword,
  RuleKind.regexp,
  RuleKind.ip,
  RuleKind.geosite,
  RuleKind.geoip,
  RuleKind.app,
  RuleKind.process,
];

bool _offerable(RuleKind kind, RoutingPlatform platform) => switch (kind) {
  RuleKind.app => platform == RoutingPlatform.android,
  RuleKind.process => platform == RoutingPlatform.desktop,
  RuleKind.domain ||
  RuleKind.full ||
  RuleKind.keyword ||
  RuleKind.regexp ||
  RuleKind.geosite ||
  RuleKind.geoip ||
  RuleKind.ip => true,
};

/// Whether a single rule can take effect on the current engine and platform.
/// The UI shows an unsupported rule as such instead of implying it works.
class RuleSupport {
  const RuleSupport({required this.ruleId, required this.support});

  final int ruleId;
  final RuleSupportState support;
}

/// Whether a rule takes effect in the session, and if not, why.
enum RuleSupportState {
  supported,

  /// An Android app rule needs the VPN interface to admit or exclude a package.
  requiresTunnel,

  /// The engine or the platform has no equivalent of the rule's kind.
  notCarried,

  /// A geo rule left out because the file it resolves against is missing.
  geoFileMissing,

  /// A rule that routes to a named target that no longer exists. The session
  /// blocks what it matches.
  targetMissing,
}

/// Everything the connect call needs that comes out of the plan and the
/// settings: the tiers and kill-switches ([routing]), the DNS ([dns], always
/// present), the xray router strategy, and the native split tunnel derived from
/// `app:` rules.
class AssembledRouting {
  const AssembledRouting({
    this.routing,
    this.catchAll = CatchAll.proxyAll,
    this.dns,
    this.domainStrategy = '',
    this.splitTunnelingType,
    this.splitTunnelingApps = const [],
    this.ruleSupport = const [],
  });

  final VpnRouting? routing;

  /// Where the session sends the traffic no rule takes: [routing]'s mode.
  final CatchAll catchAll;
  final VpnDns? dns;
  final String domainStrategy;
  final SplitTunnelingType? splitTunnelingType;
  final List<String> splitTunnelingApps;
  final List<RuleSupport> ruleSupport;
}

/// What a connect needs of the installed apps, from the rules it assembles.
enum InstalledAppsNeed {
  /// No rule sends an app through the tunnel, so no whitelist is made.
  none,

  /// A whitelist may be made; without the installed apps the other rules'
  /// fallback applies.
  fallbackOnUnknown,

  /// The user's own `app → proxy` rule in `direct-all` is the whitelist, and
  /// dropping it unchecked would send that app outside the tunnel.
  refuseOnUnknown,
}

/// This app's own package ids. A split tunnel never names them, from whatever
/// rule: an allowed own process routes the engine's connection into the tunnel
/// it carries. Also copied in `android/app/build.gradle.kts` (`applicationId`
/// and the debug build's `.debug` suffix) and in `playPageUrl`
/// (`lib/data/updates/app_update.dart`).
const ownPackageIds = {
  'io.github.glitchvpn.glitch',
  'io.github.glitchvpn.glitch.debug',
};

/// The executable names of this app on Windows, lowercase: the binary
/// (`BINARY_NAME` in `windows/CMakeLists.txt`, `MyAppExeName` in
/// `installer/inno/glitch_vpn.iss`) and `glitch_vpn.exe`, which the installer
/// removes from an install of the proprietary layout.
const ownExecutableNames = {'glitch.exe', 'glitch_vpn.exe'};

/// The geo files a session reads, one list per half, in the order the router
/// reads the groups that name them, and for each group the place in that list
/// of the file its rules resolve against. Engine-agnostic — the caller gates on
/// the engine before acting on it.
class GeoInputs {
  const GeoInputs({
    this.geoip = const [],
    this.geosite = const [],
    this.geoipFileOfGroup = const {},
    this.geositeFileOfGroup = const {},
  });

  final List<GeoFileTags> geoip;
  final List<GeoFileTags> geosite;

  /// Rule group id to the index in [geoip] / [geosite] of that group's file. A
  /// group with no rule of the half is absent.
  final Map<int, int> geoipFileOfGroup;
  final Map<int, int> geositeFileOfGroup;
}

/// Only [included] contributes tags. An enabled default group still supplies
/// the shared addresses in [allGroups] when its rules exclude this session.
GeoInputs resolveGeoInputs(
  List<RuleGroupWithRules> included, {
  Iterable<RuleGroupWithRules>? allGroups,
}) {
  final addressOf = geoAddresses(
    (allGroups ?? included).map((entry) => entry.group),
  );
  final geoip = _geoFiles(included, RuleKind.geoip, addressOf);
  final geosite = _geoFiles(included, RuleKind.geosite, addressOf);
  return GeoInputs(
    geoip: geoip.files,
    geosite: geosite.files,
    geoipFileOfGroup: geoip.fileOfGroup,
    geositeFileOfGroup: geosite.fileOfGroup,
  );
}

/// [groups] with every `geoip:` and `geosite:` rule moved into the namespace of
/// its group's file, and left out when the file's own tags lack it or the file
/// was skipped. [geoipFiles] and [geositeFiles] are what the pipeline built, one
/// per file asked for.
List<RuleGroupWithRules> resolveGeoRules(
  List<RuleGroupWithRules> groups, {
  required GeoInputs inputs,
  required List<GeoFileSlice> geoipFiles,
  required List<GeoFileSlice> geositeFiles,
}) {
  RoutingRule? resolved(RuleGroup group, RoutingRule rule) {
    final half = _geoHalfOf(rule.kind, inputs, geoipFiles, geositeFiles);
    if (half == null) return rule;
    final file = _builtFileOf(half, group.id);
    final namespace = file?.namespace;
    if (file == null || namespace == null) return null;
    if (!file.tags.contains('$namespace${geoRuleTag(rule.kind, rule.value)}')) {
      return null;
    }

    final value = rule.value.trim();
    final inverse = rule.kind == RuleKind.geoip && value.startsWith('!');
    final code = inverse ? value.substring(1) : value;
    return rule.copyWith(value: '${inverse ? '!' : ''}$namespace$code');
  }

  return [
    for (final group in groups)
      RuleGroupWithRules(
        group: group.group,
        rules: [
          for (final rule in group.rules)
            if (resolved(group.group, rule) case final kept?) kept,
        ],
        providerName: group.providerName,
        subscriptionOrigin: group.subscriptionOrigin,
        serverGroupIds: group.serverGroupIds,
        targets: group.targets,
      ),
  ];
}

/// The rules of [before] that must refuse the connect, since the session would
/// run without them: a `route` rule of the user's own that [after], the same
/// groups run through [resolveGeoRules], no longer holds, and a `route` rule or
/// any rule of a provider's group that makes no matcher. Left out, their sites
/// would fall to the catch-all, which is direct under direct-all. A geo rule
/// that lost its file or its code is otherwise not one, a provider's `route`
/// rule included: [geoRuleIdsWithoutFile] and `validateGeoRules` answer for it.
List<RoutingRule> unbuildableRules(
  List<RuleGroupWithRules> before,
  List<RuleGroupWithRules> after,
) {
  final resolved = {
    for (final group in after)
      for (final rule in group.rules) rule.id: rule,
  };
  bool isUnbuildable(RuleGroupWithRules group, RoutingRule rule) {
    final isRoute = rule.outcome == RuleOutcome.route;
    final isOwn = group.group.providerId == null;
    if (!isRoute && isOwn) return false;
    if (rule.kind == RuleKind.app || rule.value.trim().isEmpty) return false;
    return switch (resolved[rule.id]) {
      null => isRoute && isOwn,
      final kept => _matcherOf(kept) == null,
    };
  }

  return [
    for (final group in before)
      for (final rule in group.rules)
        if (isUnbuildable(group, rule)) rule,
  ];
}

/// What a tier holds for [rule], whose geo code already stands in its file's
/// namespace. `app:` is null — it never reaches a tier, and neither does a
/// matcher [reachesSession] stops. `ip` is emitted bare; every other kind
/// carries its matcher prefix.
String? _matcherOf(RoutingRule rule) {
  final value = rule.value.trim();
  if (!reachesSession(
    rule.kind,
    value,
    longestGeoCode: maximumNamespacedGeoCodeLength,
  )) {
    return null;
  }
  return switch (rule.kind) {
    RuleKind.geosite => 'geosite:$value',
    RuleKind.geoip => 'geoip:$value',
    RuleKind.domain => 'domain:$value',
    RuleKind.full => 'full:$value',
    RuleKind.keyword => 'keyword:$value',
    RuleKind.regexp => 'regexp:$value',
    RuleKind.process => 'process:$value',
    RuleKind.ip => value,
    RuleKind.app => null,
  };
}

/// The ids of the `geoip:` and `geosite:` rules of [included] whose group's file
/// is not there to resolve against, because the build failed or skipped it.
/// [resolveGeoRules] leaves these out, and the session's `ruleSupport` lists
/// them, and so are those on a code the file lacks only until a download brings
/// it. A rule with no value, or whose tag the source never listed, is not one.
Set<int> geoRuleIdsWithoutFile(
  List<RuleGroupWithRules> included, {
  required GeoInputs inputs,
  required List<GeoFileSlice> geoipFiles,
  required List<GeoFileSlice> geositeFiles,
}) {
  final ids = <int>{};
  for (final group in included) {
    for (final rule in group.rules) {
      if (rule.value.trim().isEmpty) continue;
      final half = _geoHalfOf(rule.kind, inputs, geoipFiles, geositeFiles);
      if (half == null) continue;
      final file = _builtFileOf(half, group.group.id);
      if (file?.namespace == null ||
          file!.waiting.contains(geoRuleTag(rule.kind, rule.value))) {
        ids.add(rule.id);
      }
    }
  }
  return ids;
}

/// The ids of a provider's `route` rules in [group] whose geo file is missing.
/// Such a rule is left out of the session whatever became of its target, so it
/// blocks nothing.
Set<int> geoRouteRuleIdsWithoutFile(
  RuleGroupWithRules group,
  ResolvedRoutes routes,
) => {
  if (group.group.providerId != null)
    for (final rule in group.rules)
      if (rule.outcome == RuleOutcome.route &&
          waitsForGeoFile(rule) &&
          routes.faultOf(rule.id) == RouteFault.missing)
        rule.id,
};

/// The files a geo [kind] resolves against, null for a kind that is not geo.
({Map<int, int> fileOfGroup, List<GeoFileSlice> built})? _geoHalfOf(
  RuleKind kind,
  GeoInputs inputs,
  List<GeoFileSlice> geoipFiles,
  List<GeoFileSlice> geositeFiles,
) => switch (kind) {
  RuleKind.geoip => (fileOfGroup: inputs.geoipFileOfGroup, built: geoipFiles),
  RuleKind.geosite => (
    fileOfGroup: inputs.geositeFileOfGroup,
    built: geositeFiles,
  ),
  RuleKind.domain ||
  RuleKind.full ||
  RuleKind.keyword ||
  RuleKind.regexp ||
  RuleKind.ip ||
  RuleKind.app ||
  RuleKind.process => null,
};

GeoFileSlice? _builtFileOf(
  ({Map<int, int> fileOfGroup, List<GeoFileSlice> built}) half,
  int groupId,
) {
  final index = half.fileOfGroup[groupId];
  if (index == null || index >= half.built.length) return null;
  return half.built[index];
}

({List<GeoFileTags> files, Map<int, int> fileOfGroup}) _geoFiles(
  List<RuleGroupWithRules> included,
  RuleKind kind,
  String Function(RuleGroup group, RuleKind kind) addressOf,
) {
  final tagsByUrl = <String, Set<String>>{};
  final userMustHoldTagsByUrl = <String, Set<String>>{};
  final urlOfGroup = <int, String>{};
  for (final group in included) {
    final tags = <String>{};
    final mustHoldTags = <String>{};
    for (final rule in group.rules) {
      if (rule.kind != kind || rule.value.trim().isEmpty) continue;
      final tag = geoRuleTag(kind, rule.value);
      tags.add(tag);
      if (connectNeedsGeoFile(group.group, rule)) mustHoldTags.add(tag);
    }
    if (tags.isEmpty) continue;

    final file = addressOf(group.group, kind);
    urlOfGroup[group.group.id] = file;
    tagsByUrl.putIfAbsent(file, () => {}).addAll(tags);
    userMustHoldTagsByUrl.putIfAbsent(file, () => {}).addAll(mustHoldTags);
  }
  final urls = tagsByUrl.keys.toList();
  return (
    files: [
      for (final MapEntry(:key, :value) in tagsByUrl.entries)
        GeoFileTags(
          url: key,
          tags: value,
          userMustHoldTags: userMustHoldTagsByUrl[key] ?? const {},
        ),
    ],
    fileOfGroup: {
      for (final MapEntry(:key, :value) in urlOfGroup.entries)
        key: urls.indexOf(value),
    },
  );
}

/// Turns the stored rule groups into the shapes `connect()` takes. Pure and
/// synchronous: it buckets and orders, and leaves reject-beats-direct and the
/// cross-tier resolution to the core.
class RoutingRulesService {
  const RoutingRulesService();

  /// [plan] is what is in force; the tiers are its groups in order, and the DNS
  /// and the router strategy are the plan's. [scope] says whose `on` list can
  /// act: only the provider the session's servers all come from.
  AssembledRouting assemble({
    required VpnEngine engine,
    required RoutingPlatform platform,
    required RoutingPlan plan,
    required ServerScope scope,
    required AppPreferences preferences,
    // The apps installed on the device; null when they could not be read, which
    // leaves a whitelist with no app in it.
    Set<String>? installedApps,
    // The geo rules left out of the groups above for want of their file.
    Set<int> geoRuleIdsWithoutFile = const {},
    // What the `route` rules name, settled against the session's engine.
    ResolvedRoutes routes = ResolvedRoutes.none,
  }) {
    final included = plan.groups;
    final hasAndroidTunnel =
        platform == RoutingPlatform.android &&
        preferences.connectionMode == ConnectionMode.vpn;
    final split =
        hasAndroidTunnel
            ? _splitTunnel(
              appOutcomes(included, scope),
              plan.catchAll,
              installedApps,
            )
            : null;

    // Only listed apps enter a whitelisted tun, so a `direct-all` catch-all
    // would send them out direct; the tiers are still read first.
    final tunHoldsListedAppsOnly =
        split != null &&
        split.type == SplitTunnelingType.whitelist &&
        split.apps.isNotEmpty;
    final catchAll = tunHoldsListedAppsOnly ? CatchAll.proxyAll : plan.catchAll;

    final routing = VpnRouting(
      mode: _modeFor(catchAll),
      tiers: [
        for (final group in included)
          if (_bucket(group.rules, routes) case final tier?) tier,
      ],
      targets: routes.isEmpty ? null : routes.targets,
      localNetworksDirect: true,
      disableIPv6: preferences.disableIpv6,
      disableUDP: preferences.disableUdp,
    );

    return AssembledRouting(
      routing: routing,
      catchAll: catchAll,
      dns: VpnDns(
        mode: plan.dns.mode,
        servers: plan.dns.servers,
        directServers: plan.dns.directServers,
        hosts: plan.dns.hosts,
      ),
      domainStrategy: plan.dns.domainStrategy,
      splitTunnelingType:
          split == null || split.apps.isEmpty ? null : split.type,
      splitTunnelingApps: split?.apps ?? const [],
      ruleSupport: [
        for (final group in included)
          for (final rule in group.rules)
            RuleSupport(
              ruleId: rule.id,
              support: _supportOf(
                rule,
                engine,
                platform,
                hasAndroidTunnel,
                routes,
              ),
            ),
        for (final ruleId in geoRuleIdsWithoutFile)
          RuleSupport(ruleId: ruleId, support: RuleSupportState.geoFileMissing),
      ],
    );
  }

  /// What the connect needs of the installed apps, given the [included] groups.
  static InstalledAppsNeed installedAppsNeed(
    List<RuleGroupWithRules> included,
    CatchAll catchAll,
  ) {
    var needed = InstalledAppsNeed.none;
    for (final group in included) {
      for (final rule in group.rules) {
        if (!_sendsAppThroughTunnel(rule)) continue;
        if (catchAll == CatchAll.directAll && group.group.providerId == null) {
          return InstalledAppsNeed.refuseOnUnknown;
        }
        needed = InstalledAppsNeed.fallbackOnUnknown;
      }
    }
    return needed;
  }

  /// The packages the [included] groups' rules send through the tunnel: the
  /// ones whose installation [installedAppsNeed] asks about.
  static Set<String> packagesSentThroughTunnel(
    List<RuleGroupWithRules> included,
  ) => {
    for (final group in included)
      for (final rule in group.rules)
        if (_sendsAppThroughTunnel(rule) && rule.value.trim().isNotEmpty)
          rule.value.trim(),
  };

  /// What the rules of the [included] groups decide for each app they name on
  /// [scope].
  ///
  /// An app has one answer: the first rule that names it, in the order the
  /// groups are read, decides it, so a lower group's rule for an app a higher
  /// group names never takes it in or out of the tunnel.
  ///
  /// A provider's `on` list is a set of `app → proxy` rules the app list made.
  /// It acts only when the session's servers all come from that provider:
  /// `withOnList` reads it with the other rules, and is null where there is
  /// none. `withoutOnList` leaves every such list out.
  static ({
    Map<String, RuleOutcome>? withOnList,
    Map<String, RuleOutcome> withoutOnList,
  })
  appOutcomes(List<RuleGroupWithRules> included, ServerScope scope) {
    final onListGroup = switch (scope) {
      ProviderServers(:final providerId) =>
        included
            .where(
              (group) =>
                  group.group.providerId == providerId &&
                  group.rules.any(_isOnListRule),
            )
            .firstOrNull,
      EveryProviderServers() || UnknownServers() => null,
    };

    Map<String, RuleOutcome> decide({RuleGroupWithRules? onListGroup}) {
      final decided = <String, RuleOutcome>{};
      for (final group in included) {
        for (final rule in group.rules) {
          final value = rule.value.trim();
          if (rule.kind != RuleKind.app ||
              value.isEmpty ||
              ownPackageIds.contains(value) ||
              (_isOnListRule(rule) && !identical(group, onListGroup))) {
            continue;
          }
          decided.putIfAbsent(value, () => rule.outcome);
        }
      }
      return decided;
    }

    return (
      withOnList: onListGroup == null ? null : decide(onListGroup: onListGroup),
      withoutOnList: decide(),
    );
  }

  /// `app:` rules drive VpnService.Builder, not a tier. In `proxy-all` the tun
  /// is a blacklist and only `app → direct` carries meaning; `direct-all`
  /// inverts both. The opposite outcome is a no-op, so it is skipped.
  ///
  /// With an `on` list the tun is a whitelist whatever the catch-all, so only
  /// apps some rule sends through the tunnel are in it. A whitelist that comes
  /// out empty falls back to the blacklist the other rules form, since an empty
  /// whitelist would let every app in.
  ///
  /// A whitelist holds installed apps only, and one with none left is not
  /// sent. A null [installedApps], the apps unread, counts as none installed.
  ({SplitTunnelingType type, List<String> apps}) _splitTunnel(
    ({
      Map<String, RuleOutcome>? withOnList,
      Map<String, RuleOutcome> withoutOnList,
    })
    outcomes,
    CatchAll catchAll,
    Set<String>? installedApps,
  ) {
    final (:withOnList, :withoutOnList) = outcomes;
    if (withOnList != null || catchAll == CatchAll.directAll) {
      final decided = withOnList ?? withoutOnList;
      final allowed = [
        for (final MapEntry(key: app, value: outcome) in decided.entries)
          if (outcome == RuleOutcome.proxy &&
              (installedApps?.contains(app) ?? false))
            app,
      ];
      if (allowed.isNotEmpty || catchAll == CatchAll.directAll) {
        return (type: SplitTunnelingType.whitelist, apps: allowed);
      }
    }
    return (
      type: SplitTunnelingType.blacklist,
      apps: [
        for (final MapEntry(key: app, value: outcome) in withoutOnList.entries)
          if (outcome == RuleOutcome.direct) app,
      ],
    );
  }

  static bool _sendsAppThroughTunnel(RoutingRule rule) =>
      rule.kind == RuleKind.app && rule.outcome == RuleOutcome.proxy;

  static bool _isOnListRule(RoutingRule rule) =>
      rule.fromAppList && _sendsAppThroughTunnel(rule);

  /// A rule that routes to a target the session cannot reach is a block at its
  /// own tier, never the proxy or direct, since traffic the user sent to one
  /// place must not leave through another. Rules with one target share a route
  /// only while no other route stands between them: between equally specific
  /// matchers the core follows the first.
  VpnRoutingTier? _bucket(List<RoutingRule> rules, ResolvedRoutes routes) {
    final block = <String>[];
    final direct = <String>[];
    final proxy = <String>[];
    final routed = <({String to, List<String> match})>[];

    for (final rule in rules) {
      final matcher = _matcherOf(rule);
      if (matcher == null) continue;
      switch (rule.outcome) {
        case RuleOutcome.reject:
          block.add(matcher);
        case RuleOutcome.direct:
          direct.add(matcher);
        case RuleOutcome.proxy:
          proxy.add(matcher);
        case RuleOutcome.route:
          if (routes.faultOf(rule.id) != null) {
            block.add(matcher);
          } else {
            final to = routes.targetOfRule[rule.id]!;
            if (routed.lastOrNull?.to != to) routed.add((to: to, match: []));
            routed.last.match.add(matcher);
          }
      }
    }

    if (block.isEmpty && direct.isEmpty && proxy.isEmpty && routed.isEmpty) {
      return null;
    }
    return VpnRoutingTier(
      block: block,
      direct: direct,
      routes: [
        for (final (:to, :match) in routed) VpnRoute(to: to, match: match),
      ],
      proxy: proxy,
    );
  }

  RuleSupportState _supportOf(
    RoutingRule rule,
    VpnEngine engine,
    RoutingPlatform platform,
    bool hasAndroidTunnel,
    ResolvedRoutes routes,
  ) {
    if (rule.kind == RuleKind.app &&
        platform == RoutingPlatform.android &&
        !hasAndroidTunnel) {
      return RuleSupportState.requiresTunnel;
    }
    if (rule.outcome == RuleOutcome.route) {
      return switch (routes.faultOf(rule.id)) {
        null => RuleSupportState.supported,
        RouteFault.missing => RuleSupportState.targetMissing,
        RouteFault.notCarried => RuleSupportState.notCarried,
      };
    }
    return _supported(rule.kind, engine, platform)
        ? RuleSupportState.supported
        : RuleSupportState.notCarried;
  }

  String _modeFor(CatchAll catchAll) => switch (catchAll) {
    CatchAll.proxyAll => 'proxy-all',
    CatchAll.directAll => 'direct-all',
  };

  bool _supported(RuleKind kind, VpnEngine engine, RoutingPlatform platform) =>
      switch (kind) {
        RuleKind.app => platform == RoutingPlatform.android,
        RuleKind.process => switch (engine) {
          VpnEngine.xray => platform == RoutingPlatform.desktop,
          VpnEngine.mihomo => platform == RoutingPlatform.desktop,
        },
        RuleKind.geoip ||
        RuleKind.geosite ||
        RuleKind.domain ||
        RuleKind.full ||
        RuleKind.keyword ||
        RuleKind.regexp ||
        RuleKind.ip => true,
      };
}
