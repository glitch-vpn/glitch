// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../db/app_database.dart';
import '../db/tables.dart';
import '../geo/geo_defaults.dart';
import '../geo/geo_file_tags.dart';
import '../geo/geo_rule_validation.dart';
import '../net/address_policy.dart';
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';
import '../sources/routing_link_import.dart';
import '../sources/rule_values.dart';
import 'engine_support.dart';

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

  /// The engine or the platform has no equivalent of the rule's kind.
  notCarried,

  /// A geo rule left out because the file it resolves against is missing.
  geoFileMissing,
}

/// Everything the connect call needs that comes out of the rule groups and
/// settings: the tiers and kill-switches ([routing]), the DNS ([dns], always
/// present), the xray router strategy, and the native split tunnel derived from
/// `app:` rules.
class AssembledRouting {
  const AssembledRouting({
    this.routing,
    this.dns,
    this.domainStrategy = '',
    this.splitTunnelingType,
    this.splitTunnelingApps = const [],
    this.ruleSupport = const [],
  });

  final VpnRouting? routing;
  final VpnDns? dns;
  final String domainStrategy;
  final SplitTunnelingType? splitTunnelingType;
  final List<String> splitTunnelingApps;
  final List<RuleSupport> ruleSupport;
}

/// The rule groups that feed a connect, in the order the router reads them. A
/// caller deriving geo inputs must start from this same set, so the files
/// fetched match the tiers assembled.
///
/// [ownRules] are the user's own groups in the order they hold.
List<RuleGroupWithRules> includedRuleGroups({
  List<RuleGroupWithRules> ownRules = const [],
  List<RuleGroupWithRules> providerRules = const [],
  required AppPreferences preferences,
}) {
  final own = _enabled(ownRules);
  final providers = _enabled(providerRules);
  // Every enabled group reaches the engine; the toggle only chooses whether the
  // user's are read first, and the first match across tiers wins.
  return [
    if (preferences.overrideProviderRules) ...own,
    ...providers,
    if (!preferences.overrideProviderRules) ...own,
  ];
}

List<RuleGroupWithRules> _enabled(List<RuleGroupWithRules> groups) => [
  for (final group in groups)
    if (group.group.enabled) group,
];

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
/// it carries.
const _ownPackageIds = {'app.glitch.vpn', 'app.glitch.vpn.debug'};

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

/// The geo files and the tags taken from each across [included]. A group's
/// `geoip:`/`geosite:` tags, read by [geoRuleTag] and deduplicated, come from
/// the file that group names; a group naming none reads the file
/// [_resolveGeoUrl] settles on. Groups naming the same file share one entry,
/// and a half no rule references has none. A group's tags are looked up in its
/// own file only: two files that both carry a tag keep it apart.
GeoInputs resolveGeoInputs(List<RuleGroupWithRules> included) {
  final geoip = _geoFiles(
    included,
    RuleKind.geoip,
    (group) => group.geoipUrl,
    defaultGeoipUrl,
  );
  final geosite = _geoFiles(
    included,
    RuleKind.geosite,
    (group) => group.geositeUrl,
    defaultGeositeUrl,
  );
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
      ),
  ];
}

/// The ids of the `geoip:` and `geosite:` rules of [included] whose group's file
/// is not there to resolve against, because the build failed or skipped it.
/// [resolveGeoRules] leaves these out, and the session's `ruleSupport` lists
/// them. A rule with no value, or whose tag the built file lacks, is not one.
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
      if (_builtFileOf(half, group.group.id)?.namespace == null) {
        ids.add(rule.id);
      }
    }
  }
  return ids;
}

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
  String? Function(RuleGroup group) url,
  String fallback,
) {
  final shared = _resolveGeoUrl(included, url, fallback);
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
      if (rule.outcome != RuleOutcome.direct) mustHoldTags.add(tag);
    }
    if (tags.isEmpty) continue;

    final own = url(group.group)?.trim();
    final file = own == null || own.isEmpty ? shared : own;
    urlOfGroup[group.group.id] = file;
    tagsByUrl.putIfAbsent(file, () => {}).addAll(tags);
    if (group.group.providerId == null) {
      userMustHoldTagsByUrl.putIfAbsent(file, () => {}).addAll(mustHoldTags);
    }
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

String _resolveGeoUrl(
  List<RuleGroupWithRules> included,
  String? Function(RuleGroup group) url,
  String fallback,
) {
  for (final group in included) {
    if (group.group.isDefault) {
      final userUrl = url(group.group)?.trim();
      if (userUrl != null && userUrl.isNotEmpty) return userUrl;
    }
  }
  // An emptied field is the settings card's way of saying "the built-in one",
  // which is what it draws in place of a blank. Reading it as "no geo file"
  // would drop every geo rule at connect while the card still showed an
  // address — and leave the download it names looking unreferenced.
  return fallback;
}

/// Turns the stored rule groups into the shapes `connect()` takes. Pure and
/// synchronous: it buckets and orders, and leaves reject-beats-direct and the
/// cross-tier resolution to the core.
class RoutingRulesService {
  const RoutingRulesService();

  AssembledRouting assemble({
    required VpnEngine engine,
    required RoutingPlatform platform,
    List<RuleGroupWithRules> ownRules = const [],
    List<RuleGroupWithRules> providerRules = const [],
    bool spansProviders = false,
    required AppPreferences preferences,
    // The apps installed on the device; null when they could not be read, which
    // leaves a whitelist with no app in it.
    Set<String>? installedApps,
    // The geo rules left out of the groups above for want of their file.
    Set<int> geoRuleIdsWithoutFile = const {},
  }) {
    final isAwg = engine == VpnEngine.awg;

    final included = includedRuleGroups(
      ownRules: ownRules,
      providerRules: providerRules,
      preferences: preferences,
    );
    // One provider's DNS can take over as a whole; several providers' cannot be
    // merged, so a pool [spansProviders] keeps the user's.
    final soleProvider =
        !spansProviders &&
                providerRules.length == 1 &&
                included.contains(providerRules.single)
            ? providerRules.single
            : null;

    // DNS is user-owned and global. A single toggle lets an enabled provider's
    // DNS take over — as a whole, field by field, with the value of the user's
    // groups as the fallback wherever the provider left one empty. Off (default) or a disabled
    // provider means user-only. This is DNS-scoped: the routing tiers above are
    // governed by `overrideProviderRules`, not by this toggle.
    final providerGroup =
        preferences.allowProviderDnsSettings ? soleProvider : null;

    // Split tunneling is VpnService.Builder, which exists only on Android; on
    // desktop an `app:` intention is a `process:` rule resolved upstream. It is
    // engine-agnostic though — awg included — so it is not gated on the engine.
    final split =
        platform == RoutingPlatform.android
            ? _splitTunnel(
              included,
              preferences.catchAll,
              soleProvider,
              installedApps,
            )
            : null;

    // Only listed apps enter a whitelisted tun, so a `direct-all` catch-all
    // would send them out direct; the tiers are still read first.
    final tunHoldsListedAppsOnly =
        split != null &&
        split.type == SplitTunnelingType.whitelist &&
        split.apps.isNotEmpty;

    // awg is L3: it ignores tiers and reads only `disableIPv6` off the routing,
    // so the other switches that ride VpnRouting are not expressed there.
    final routing =
        isAwg
            ? VpnRouting(disableIPv6: preferences.disableIpv6)
            : VpnRouting(
              mode: _modeFor(
                tunHoldsListedAppsOnly
                    ? CatchAll.proxyAll
                    : preferences.catchAll,
              ),
              tiers: [
                for (final group in included)
                  if (_bucket(group.rules) case final tier?) tier,
              ],
              localNetworksDirect: true,
              disableIPv6: preferences.disableIpv6,
              disableUDP: preferences.disableUdp,
            );

    final ownGroups = [
      for (final group in included)
        if (group.group.providerId == null) group,
    ];
    final domainStrategy =
        isAwg
            ? ''
            : _domainStrategy(
              engine,
              _ownDomainStrategy(ownGroups, preferences.domainStrategy),
              providerGroup?.group.domainStrategy,
            );

    return AssembledRouting(
      routing: routing,
      dns: _dns(engine, preferences, ownGroups, providerGroup),
      domainStrategy: domainStrategy,
      splitTunnelingType:
          split == null || split.apps.isEmpty ? null : split.type,
      splitTunnelingApps: split?.apps ?? const [],
      ruleSupport: [
        for (final group in included)
          for (final rule in group.rules)
            RuleSupport(
              ruleId: rule.id,
              support:
                  _supported(rule.kind, engine, platform)
                      ? RuleSupportState.supported
                      : RuleSupportState.notCarried,
            ),
        for (final ruleId in geoRuleIdsWithoutFile)
          RuleSupport(
            ruleId: ruleId,
            support:
                isAwg
                    ? RuleSupportState.notCarried
                    : RuleSupportState.geoFileMissing,
          ),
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

  /// `app:` rules drive VpnService.Builder, not a tier. In `proxy-all` the tun
  /// is a blacklist and only `app → direct` carries meaning; `direct-all`
  /// inverts both. The opposite outcome is a no-op, so it is skipped.
  ///
  /// A provider's `on` list is a set of `app → proxy` rules the app list made.
  /// It acts only when the session's servers all come from that provider
  /// ([soleProvider]): the tun is then a whitelist whatever the catch-all, so
  /// only apps some rule sends through the tunnel are in it. Anywhere else it is
  /// ignored. A whitelist that comes out empty falls back to the blacklist the
  /// other rules form, since an empty whitelist would let every app in.
  ///
  /// An app has one answer: the first rule that names it, in the order the
  /// groups are read, decides it, so a lower group's rule for an app a higher
  /// group names never takes it in or out of the tunnel.
  ///
  /// A whitelist holds installed apps only, and one with none left is not
  /// sent. A null [installedApps], the apps unread, counts as none installed.
  ({SplitTunnelingType type, List<String> apps}) _splitTunnel(
    List<RuleGroupWithRules> groups,
    CatchAll catchAll,
    RuleGroupWithRules? soleProvider,
    Set<String>? installedApps,
  ) {
    final onlyListed = soleProvider?.rules.any(_isOnListRule) ?? false;

    List<String> appsWhere(RuleOutcome meaningful, {required bool onList}) {
      final decided = <String, RuleOutcome>{};
      for (final group in groups) {
        for (final rule in group.rules) {
          final value = rule.value.trim();
          if (rule.kind != RuleKind.app ||
              value.isEmpty ||
              _ownPackageIds.contains(value)) {
            continue;
          }
          if (!onList && _isOnListRule(rule)) continue;
          decided.putIfAbsent(value, () => rule.outcome);
        }
      }
      return [
        for (final MapEntry(:key, :value) in decided.entries)
          if (value == meaningful) key,
      ];
    }

    if (onlyListed || catchAll == CatchAll.directAll) {
      final allowed = [
        for (final app in appsWhere(RuleOutcome.proxy, onList: onlyListed))
          if (installedApps?.contains(app) ?? false) app,
      ];
      if (allowed.isNotEmpty || catchAll == CatchAll.directAll) {
        return (type: SplitTunnelingType.whitelist, apps: allowed);
      }
    }
    return (
      type: SplitTunnelingType.blacklist,
      apps: appsWhere(RuleOutcome.direct, onList: false),
    );
  }

  static bool _sendsAppThroughTunnel(RoutingRule rule) =>
      rule.kind == RuleKind.app && rule.outcome == RuleOutcome.proxy;

  bool _isOnListRule(RoutingRule rule) =>
      rule.fromAppList && _sendsAppThroughTunnel(rule);

  VpnRoutingTier? _bucket(List<RoutingRule> rules) {
    final block = <String>[];
    final direct = <String>[];
    final proxy = <String>[];

    for (final rule in rules) {
      final matcher = _matcher(rule.kind, rule.value);
      if (matcher == null) continue;
      switch (rule.outcome) {
        case RuleOutcome.reject:
          block.add(matcher);
        case RuleOutcome.direct:
          direct.add(matcher);
        case RuleOutcome.proxy:
          proxy.add(matcher);
      }
    }

    if (block.isEmpty && direct.isEmpty && proxy.isEmpty) return null;
    return VpnRoutingTier(block: block, direct: direct, proxy: proxy);
  }

  /// `app:` returns null — it never reaches a tier, and neither does a matcher
  /// the core would refuse the whole start over. `ip` is emitted bare; every
  /// other kind carries its matcher prefix.
  String? _matcher(RuleKind kind, String value) {
    final trimmed = value.trim();
    if (!isWellFormedMatcher(kind, trimmed)) return null;
    return switch (kind) {
      RuleKind.geosite => 'geosite:$trimmed',
      RuleKind.geoip => 'geoip:$trimmed',
      RuleKind.domain => 'domain:$trimmed',
      RuleKind.full => 'full:$trimmed',
      RuleKind.keyword => 'keyword:$trimmed',
      RuleKind.regexp => 'regexp:$trimmed',
      RuleKind.process => 'process:$trimmed',
      RuleKind.ip => trimmed,
      RuleKind.app => null,
    };
  }

  String _modeFor(CatchAll catchAll) => switch (catchAll) {
    CatchAll.proxyAll => 'proxy-all',
    CatchAll.directAll => 'direct-all',
  };

  /// The strategy of the highest of the user's own included groups that sets
  /// one. The default group, when included, always sets it: its value is the
  /// setting, where the user types it, and unset there is the user's choice of
  /// AsIs, so no group below it overrides it. A group made from a link above it
  /// does; with the default group switched off the setting stands under them.
  String? _ownDomainStrategy(
    List<RuleGroupWithRules> ownGroups,
    String? setting,
  ) {
    for (final group in ownGroups) {
      if (group.group.isDefault) return setting;
      final strategy = _cleanStrategy(group.group.domainStrategy);
      if (strategy != null) return strategy;
    }
    return setting;
  }

  /// The provider's strategy when the toggle put its group in charge and it set
  /// one, otherwise the user's — the same per-field fallback the resolvers use.
  /// Passed through only when [engine] lists it (xray alone); anything else,
  /// including a null/empty value, is `''` (asis).
  String _domainStrategy(
    VpnEngine engine,
    String? userStrategy,
    String? providerStrategy,
  ) {
    final effective =
        _cleanStrategy(providerStrategy) ?? _cleanStrategy(userStrategy);
    if (effective == null) return '';
    return domainStrategiesFor(engine).contains(effective) ? effective : '';
  }

  String? _cleanStrategy(String? stored) {
    final value = stored?.trim().toLowerCase();
    return value == null || value.isEmpty ? null : value;
  }

  bool _supported(RuleKind kind, VpnEngine engine, RoutingPlatform platform) =>
      switch (kind) {
        RuleKind.app => platform == RoutingPlatform.android,
        RuleKind.process => switch (engine) {
          VpnEngine.awg => false,
          VpnEngine.xray => platform == RoutingPlatform.desktop,
          VpnEngine.mihomo => platform == RoutingPlatform.desktop,
        },
        RuleKind.geoip ||
        RuleKind.geosite ||
        RuleKind.domain ||
        RuleKind.full ||
        RuleKind.keyword ||
        RuleKind.regexp ||
        RuleKind.ip => engine != VpnEngine.awg,
      };

  /// Resolvers fall to the provider only when [providerGroup] is non-null
  /// (toggle on, group enabled) and it names the field; otherwise, and per empty
  /// field, [_ownResolvers] answers. `hosts` are
  /// always the user's — providers cannot pin them. Mode is `preferences.fakeIp`
  /// verbatim, so a `VpnDns` is always emitted: dropping it would silently lose
  /// the user's `normal` choice, and even the default fake-ip is stated so the
  /// core is never left to assume. Every column is JSON as stored; one that is
  /// absent or does not parse leaves its part empty rather than raising.
  /// A provider's resolvers lose any `#…` fragment ([_withoutFragment]); the
  /// default group's keep theirs. A resolver whose scheme the session's engine
  /// cannot read ([supportsResolver]) is left out of a provider's, the user's
  /// and a linked group's list alike. Dropping never turns an encrypted resolver into a plaintext one:
  /// the entries that remain are the user's own, and a list left empty is the
  /// engine's default.
  VpnDns _dns(
    VpnEngine engine,
    AppPreferences preferences,
    List<RuleGroupWithRules> ownGroups,
    RuleGroupWithRules? providerGroup,
  ) => VpnDns(
    mode: preferences.fakeIp ? VpnDnsMode.fakeIp : VpnDnsMode.normal,
    servers: _resolvers(
      engine,
      providerGroup?.group.dnsServers,
      _ownResolvers(
        ownGroups,
        preferences.dnsServers,
        (group) => group.dnsServers,
      ),
      providerGroup?.subscriptionOrigin,
    ),
    directServers: _resolvers(
      engine,
      providerGroup?.group.dnsDirectServers,
      _ownResolvers(
        ownGroups,
        preferences.dnsDirectServers,
        (group) => group.dnsDirectServers,
      ),
      providerGroup?.subscriptionOrigin,
    ),
    hosts: _hosts(preferences.dnsHosts),
  );

  /// The resolvers of the highest of the user's own included groups that sets
  /// any. The default group, when included, always sets them: its are the
  /// setting, and none there means the app's own, so no group below it
  /// overrides it. With the default group switched off the setting stands under
  /// the groups made from links. A group made from a routing link is held
  /// to the policy its link was held to when it arrived, read again here so a
  /// row stored earlier does not outlive it.
  List<String> _ownResolvers(
    List<RuleGroupWithRules> ownGroups,
    String? setting,
    String? Function(RuleGroup group) column,
  ) {
    for (final group in ownGroups) {
      if (group.group.isDefault) return _stringList(setting);
      final resolvers = linkResolvers(_stringList(column(group.group))).kept;
      if (resolvers.isNotEmpty) return resolvers;
    }
    return _stringList(setting);
  }

  /// A provider's resolver is read under the policy its subscription's origin
  /// sets, the same one that held it when it arrived. A provider with no known
  /// origin is held to the strictest one.
  List<String> _resolvers(
    VpnEngine engine,
    String? providerJson,
    List<String> ownResolvers,
    Uri? origin,
  ) {
    if (providerJson != null) {
      final provider = [
        for (final entry in _stringList(providerJson))
          if (_withoutFragment(entry) case final resolver
              when resolver.isNotEmpty &&
                  resolverAllowed(origin, resolver) &&
                  supportsResolver(engine, resolver))
            resolver,
      ];
      if (provider.isNotEmpty) return provider;
    }
    return [
      for (final resolver in ownResolvers)
        if (supportsResolver(engine, resolver)) resolver,
    ];
  }

  /// mihomo reads a nameserver's `#…` as the interface or proxy to dial it
  /// through, `#DIRECT` among them. A provider cannot know the user's interfaces
  /// and must not move its resolver off the tunnel, so its entries lose the
  /// fragment; the user's own keep it.
  String _withoutFragment(String resolver) {
    final at = resolver.indexOf('#');
    return at < 0 ? resolver : resolver.substring(0, at).trimRight();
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
}
