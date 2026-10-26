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
import '../net/address_policy.dart';
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';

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
  const RuleSupport({required this.ruleId, required this.supported});

  final int ruleId;
  final bool supported;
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
List<RuleGroupWithRules> includedRuleGroups({
  RuleGroupWithRules? userRules,
  List<RuleGroupWithRules> providerRules = const [],
  required AppPreferences preferences,
}) {
  final user = _ifEnabled(userRules);
  final providers = [
    for (final group in providerRules)
      if (_ifEnabled(group) case final enabled?) enabled,
  ];
  // Every enabled group reaches the engine; the toggle only chooses whether the
  // user's is read first, and the first match across tiers wins.
  return [
    if (preferences.overrideProviderRules && user != null) user,
    ...providers,
    if (!preferences.overrideProviderRules && user != null) user,
  ];
}

RuleGroupWithRules? _ifEnabled(RuleGroupWithRules? group) =>
    group != null && group.group.enabled ? group : null;

/// The geo files a session reads, one list per half, in the order the router
/// reads the groups that name them. Engine-agnostic — the caller gates on the
/// engine before acting on it.
class GeoInputs {
  const GeoInputs({this.geoip = const [], this.geosite = const []});

  final List<GeoFileTags> geoip;
  final List<GeoFileTags> geosite;
}

/// The geo files and the tags taken from each across [included]. A group's
/// `geoip:`/`geosite:` tags, trimmed and deduplicated, come from the file that
/// group names; a group naming none reads the file [_resolveGeoUrl] settles on.
/// Groups naming the same file share one entry, and a half no rule references
/// has none. A tag two files both carry comes from the earlier entry, which is
/// the group read first.
GeoInputs resolveGeoInputs(List<RuleGroupWithRules> included) => GeoInputs(
  geoip: _geoFiles(
    included,
    RuleKind.geoip,
    (group) => group.geoipUrl,
    defaultGeoipUrl,
  ),
  geosite: _geoFiles(
    included,
    RuleKind.geosite,
    (group) => group.geositeUrl,
    defaultGeositeUrl,
  ),
);

List<GeoFileTags> _geoFiles(
  List<RuleGroupWithRules> included,
  RuleKind kind,
  String? Function(RuleGroup group) url,
  String fallback,
) {
  final shared = _resolveGeoUrl(included, url, fallback);
  final tagsByUrl = <String, Set<String>>{};
  final userTagsByUrl = <String, Set<String>>{};
  for (final group in included) {
    final tags = {
      for (final rule in group.rules)
        if (rule.kind == kind && rule.value.trim().isNotEmpty)
          rule.value.trim(),
    };
    if (tags.isEmpty) continue;

    final own = url(group.group)?.trim();
    final file = own == null || own.isEmpty ? shared : own;
    tagsByUrl.putIfAbsent(file, () => {}).addAll(tags);
    if (group.group.providerId == null) {
      userTagsByUrl.putIfAbsent(file, () => {}).addAll(tags);
    }
  }
  return [
    for (final MapEntry(:key, :value) in tagsByUrl.entries)
      GeoFileTags(
        url: key,
        tags: value,
        userTags: userTagsByUrl[key] ?? const {},
      ),
  ];
}

String _resolveGeoUrl(
  List<RuleGroupWithRules> included,
  String? Function(RuleGroup group) url,
  String fallback,
) {
  for (final group in included) {
    if (group.group.providerId == null) {
      final userUrl = url(group.group)?.trim();
      if (userUrl != null && userUrl.isNotEmpty) return userUrl;
    }
  }
  for (final group in included) {
    final groupUrl = url(group.group)?.trim();
    if (groupUrl != null && groupUrl.isNotEmpty) return groupUrl;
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
    RuleGroupWithRules? userRules,
    List<RuleGroupWithRules> providerRules = const [],
    bool spansProviders = false,
    required AppPreferences preferences,
  }) {
    final isAwg = engine == VpnEngine.awg;

    final included = includedRuleGroups(
      userRules: userRules,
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
    // DNS take over — as a whole, field by field, with the user's value as the
    // fallback wherever the provider left one empty. Off (default) or a disabled
    // provider means user-only. This is DNS-scoped: the routing tiers above are
    // governed by `overrideProviderRules`, not by this toggle.
    final providerGroup =
        preferences.allowProviderDnsSettings ? soleProvider : null;

    // Split tunneling is VpnService.Builder, which exists only on Android; on
    // desktop an `app:` intention is a `process:` rule resolved upstream. It is
    // engine-agnostic though — awg included — so it is not gated on the engine.
    final split =
        platform == RoutingPlatform.android
            ? _splitTunnel(included, preferences.catchAll)
            : null;

    // awg is L3: it ignores tiers and reads only `disableIPv6` off the routing,
    // so the other switches that ride VpnRouting are not expressed there.
    final routing =
        isAwg
            ? VpnRouting(disableIPv6: preferences.disableIpv6)
            : VpnRouting(
              mode: _modeFor(preferences.catchAll),
              tiers: [
                for (final group in included)
                  if (_bucket(group.rules) case final tier?) tier,
              ],
              localNetworksDirect: true,
              disableIPv6: preferences.disableIpv6,
              disableUDP: preferences.disableUdp,
            );

    final domainStrategy =
        isAwg
            ? ''
            : _domainStrategy(
              engine,
              preferences.domainStrategy,
              providerGroup?.group.domainStrategy,
            );

    return AssembledRouting(
      routing: routing,
      dns: _dns(preferences, providerGroup),
      domainStrategy: domainStrategy,
      splitTunnelingType:
          split == null || split.apps.isEmpty ? null : split.type,
      splitTunnelingApps: split?.apps ?? const [],
      ruleSupport: [
        for (final group in included)
          for (final rule in group.rules)
            RuleSupport(
              ruleId: rule.id,
              supported: _supported(rule.kind, engine, platform),
            ),
      ],
    );
  }

  /// `app:` rules drive VpnService.Builder, not a tier. In `proxy-all` the tun
  /// is a blacklist and only `app → direct` carries meaning; `direct-all`
  /// inverts both. The opposite outcome is a no-op, so it is skipped.
  ({SplitTunnelingType type, List<String> apps}) _splitTunnel(
    List<RuleGroupWithRules> groups,
    CatchAll catchAll,
  ) {
    final type =
        catchAll == CatchAll.proxyAll
            ? SplitTunnelingType.blacklist
            : SplitTunnelingType.whitelist;
    final meaningful =
        catchAll == CatchAll.proxyAll ? RuleOutcome.direct : RuleOutcome.proxy;

    final apps = <String>{};
    for (final group in groups) {
      for (final rule in group.rules) {
        if (rule.kind == RuleKind.app && rule.outcome == meaningful) {
          final value = rule.value.trim();
          if (value.isNotEmpty) apps.add(value);
        }
      }
    }
    return (type: type, apps: apps.toList());
  }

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

  /// `app:` returns null — it never reaches a tier. `ip` is emitted bare; every
  /// other kind carries its matcher prefix.
  String? _matcher(RuleKind kind, String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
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

  /// Resolvers and `domainStrategy` fall to the provider only when
  /// [providerGroup] is non-null (toggle on, group enabled) and it names the
  /// field; otherwise, and per empty field, the user's stands. `hosts` are
  /// always the user's — providers cannot pin them. Mode is `preferences.fakeIp`
  /// verbatim, so a `VpnDns` is always emitted: dropping it would silently lose
  /// the user's `normal` choice, and even the default fake-ip is stated so the
  /// core is never left to assume. Every column is JSON as stored; one that is
  /// absent or does not parse leaves its part empty rather than raising.
  /// A provider's resolvers lose any `#…` fragment ([_withoutFragment]); the
  /// user's pass through as written, whatever their scheme — mihomo honours
  /// `plain`/`tls://`/`https://`/`quic://`/`tcp://` and xray/awg ignore what
  /// they cannot dial — so the app never downgrades an encrypted resolver to
  /// plaintext by dropping it.
  VpnDns _dns(AppPreferences preferences, RuleGroupWithRules? providerGroup) =>
      VpnDns(
        mode: preferences.fakeIp ? VpnDnsMode.fakeIp : VpnDnsMode.normal,
        servers: _resolvers(
          providerGroup?.group.dnsServers,
          preferences.dnsServers,
          providerGroup?.subscriptionOrigin,
        ),
        directServers: _resolvers(
          providerGroup?.group.dnsDirectServers,
          preferences.dnsDirectServers,
          providerGroup?.subscriptionOrigin,
        ),
        hosts: _hosts(preferences.dnsHosts),
      );

  /// A provider's resolver is read under the policy its subscription's origin
  /// sets, the same one that held it when it arrived. A provider with no known
  /// origin is held to the strictest one.
  List<String> _resolvers(String? providerJson, String? userJson, Uri? origin) {
    if (providerJson != null) {
      final provider = [
        for (final entry in _stringList(providerJson))
          if (_withoutFragment(entry) case final resolver
              when resolver.isNotEmpty && resolverAllowed(origin, resolver))
            resolver,
      ];
      if (provider.isNotEmpty) return provider;
    }
    return _stringList(userJson);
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
