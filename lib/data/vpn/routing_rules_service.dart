// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../db/app_database.dart';
import '../db/tables.dart';
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';

/// Where the assembled routing will run. A data-layer input rather than a
/// sniff: nothing in `data/` reads `Platform.isX`, so the caller states it.
enum RoutingPlatform { android, desktop }

/// Whether a single rule can take effect on the current engine and platform.
/// The UI shows an unsupported rule as such instead of implying it works.
class RuleSupport {
  const RuleSupport({required this.ruleId, required this.supported});

  final int ruleId;
  final bool supported;
}

/// Everything the connect call needs that comes out of the rule groups: the
/// tiers and kill-switches ([routing]), the provider's DNS, the xray router
/// strategy, and the native split tunnel derived from `app:` rules.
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

/// Turns the stored rule groups into the shapes `connect()` takes. Pure and
/// synchronous: it buckets and orders, and leaves reject-beats-direct and the
/// cross-tier resolution to the core.
class RoutingRulesService {
  const RoutingRulesService();

  AssembledRouting assemble({
    required VpnEngine engine,
    required RoutingPlatform platform,
    RuleGroupWithRules? userRules,
    RuleGroupWithRules? providerRules,
    required AppPreferences preferences,
  }) {
    final isAwg = engine == VpnEngine.awg;

    final includeUser =
        userRules != null &&
        preferences.overrideProviderRules &&
        userRules.group.enabled;
    final includeProvider =
        providerRules != null && providerRules.group.enabled;

    final included = <RuleGroupWithRules>[
      if (includeUser) userRules,
      if (includeProvider) providerRules,
    ];

    // Split tunneling is VpnService.Builder, which exists only on Android; on
    // desktop an `app:` intention is a `process:` rule resolved upstream. It is
    // engine-agnostic though — awg included — so it is not gated on the engine.
    final split =
        platform == RoutingPlatform.android
            ? _splitTunnel(included, preferences.catchAll)
            : null;

    // awg is L3: it ignores tiers, so the kill-switches that ride VpnRouting
    // are not expressed there either.
    VpnRouting? routing;
    if (!isAwg) {
      routing = VpnRouting(
        mode: _modeFor(preferences.catchAll),
        tiers: [
          for (final group in included)
            if (_bucket(group.rules) case final tier?) tier,
        ],
        localNetworksDirect: true,
        disableIPv6: preferences.disableIpv6,
        disableUDP: preferences.disableUdp,
      );
    }

    final domainStrategy =
        !isAwg && includeProvider
            ? _domainStrategy(providerRules.group.domainStrategy, engine)
            : '';

    return AssembledRouting(
      routing: routing,
      dns: includeProvider ? _dns(providerRules.group) : null,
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

  String _domainStrategy(String? stored, VpnEngine engine) {
    final value = stored?.trim().toLowerCase();
    if (value == null || value.isEmpty) return '';
    return domainStrategiesFor(engine).contains(value) ? value : '';
  }

  bool _supported(RuleKind kind, VpnEngine engine, RoutingPlatform platform) =>
      switch (kind) {
        RuleKind.app => platform == RoutingPlatform.android,
        RuleKind.process => switch (engine) {
          VpnEngine.awg => false,
          VpnEngine.xray => platform == RoutingPlatform.desktop,
          VpnEngine.mihomo =>
            platform == RoutingPlatform.desktop ||
                platform == RoutingPlatform.android,
        },
        RuleKind.geoip ||
        RuleKind.geosite ||
        RuleKind.domain ||
        RuleKind.full ||
        RuleKind.keyword ||
        RuleKind.regexp ||
        RuleKind.ip => engine != VpnEngine.awg,
      };

  /// The two columns are JSON as the provider sent them. A column that is
  /// absent or does not parse leaves its part empty rather than raising — one
  /// bad field never sinks the rest. `tls://` (DoT) is unsupported and dropped.
  VpnDns? _dns(RuleGroup group) {
    final servers = _resolvers(group.dnsServers);
    final directServers = _resolvers(group.dnsDirectServers);

    if (servers.isEmpty && directServers.isEmpty) return null;
    return VpnDns(servers: servers, directServers: directServers);
  }

  List<String> _resolvers(String? json) => [
    for (final entry in _stringList(json))
      if (!entry.toLowerCase().startsWith('tls://')) entry,
  ];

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
