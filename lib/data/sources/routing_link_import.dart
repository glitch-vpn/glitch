// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/tables.dart';
import '../net/address_policy.dart';
import 'payload_limit.dart';
import 'routing_profile.dart';
import 'rule_content.dart';
import 'rule_values.dart';

/// How much of an entry a refusal or an adjustment keeps to be drawn.
const linkEntryLimit = 64;

enum GeoAddressKind { geoip, geosite }

/// Which of a profile's two resolver lists an entry belongs to.
enum ResolverRole { servers, directServers }

enum ResolverAdjustmentKind {
  /// Local to the user's network, or not a shape that could be read as public.
  dropped,

  /// Kept without the `#…` that mihomo reads as the interface or proxy to dial
  /// through, `#DIRECT` leaving the tunnel.
  fragmentRemoved,
}

/// A resolver the link wrote that the import did not take as written.
class ResolverAdjustment {
  ResolverAdjustment({
    required this.role,
    required String entry,
    required this.kind,
  }) : entry = clampedForDisplay(entry, maximum: linkEntryLimit);

  final ResolverRole role;

  /// As the link wrote it, clamped to be drawn.
  final String entry;
  final ResolverAdjustmentKind kind;
}

/// What a routing link's profile would put in a rule group of its own. Every
/// field is already held to the checks a provider's profile passes, and to the
/// strictest case of them, since the link has no subscription to vouch for it.
/// A profile is taken or refused whole, except for the two fields a provider's
/// loses piecemeal: the resolvers and the domain strategy, which are named in
/// [resolverAdjustments] and [droppedDomainStrategy].
class RoutingLinkImport {
  const RoutingLinkImport({
    required this.rules,
    this.profileName,
    this.geoipUrl,
    this.geositeUrl,
    this.dnsServers = const [],
    this.dnsDirectServers = const [],
    this.domainStrategy,
    this.resolverAdjustments = const [],
    this.droppedDomainStrategy,
  });

  /// In the profile's order.
  final List<RuleSpec> rules;

  /// The profile's own name, clamped to be drawn.
  final String? profileName;
  final String? geoipUrl;
  final String? geositeUrl;

  /// Without any `#…` fragment, as a provider's are.
  final List<String> dnsServers;
  final List<String> dnsDirectServers;
  final String? domainStrategy;
  final List<ResolverAdjustment> resolverAdjustments;

  /// As the link wrote it, clamped to be drawn.
  final String? droppedDomainStrategy;

  /// What the group is called when the user changes nothing: the profile's name,
  /// else the host of the first geo address it names.
  String? get suggestedName {
    final named = profileName?.trim();
    if (named != null && named.isNotEmpty) return named;
    for (final url in [geoipUrl, geositeUrl]) {
      if (url == null) continue;
      final host = addressHost(url);
      if (host.isNotEmpty) return host;
    }
    return null;
  }
}

sealed class RoutingLinkRefusal {
  const RoutingLinkRefusal();
}

/// The profile is not one: not JSON, a shape of rules the parser cannot type, or
/// nothing at all to apply.
final class RoutingLinkProfileRefused extends RoutingLinkRefusal {
  const RoutingLinkProfileRefused(this.failure);

  final RoutingProfileFailure failure;
}

/// A rule the app would not apply. Rule values are matchers rather than
/// credentials, so the entry is named.
final class RoutingLinkRuleRefused extends RoutingLinkRefusal {
  RoutingLinkRuleRefused(String entry)
    : entry = clampedForDisplay(entry, maximum: linkEntryLimit);

  final String entry;
}

/// A geo address the app would not dial. Named by which, never by address: it is
/// key material and rides on no failure.
final class RoutingLinkGeoAddressRefused extends RoutingLinkRefusal {
  const RoutingLinkGeoAddressRefused(this.kind);

  final GeoAddressKind kind;
}

/// Reads a link's profile into what its group would hold.
///
/// A link has no subscription to vouch for it, so every address it names is held
/// to the strictest case of a provider's: https only, and none on the user's own
/// network. The rules go through the same classification and matcher check as a
/// provider's, and a rule the core refuses refuses the profile whole.
Result<RoutingLinkImport, RoutingLinkRefusal> readRoutingLink(
  String profileJson,
) {
  final parsed = parseRoutingProfile(profileJson);
  final RuleGroupContent profile;
  switch (parsed) {
    case Ok(:final value):
      profile = value;
    case Err(:final failure):
      return Err(RoutingLinkProfileRefused(failure));
  }

  final rules = <RuleSpec>[];
  final seen = <String>{};
  for (final rule in profile.rules) {
    if (ruleFault(rule.kind, rule.value, rule.outcome) != null) {
      return Err(RoutingLinkRuleRefused(rule.value));
    }
    // The parser reads the lists in the order reject, direct, proxy, which is
    // the order the engine lets them win, so the first of a matcher the profile
    // repeats is the one that would have applied.
    if (!seen.add(matcherKey(rule.kind, rule.value))) continue;
    rules.add(
      RuleSpec(
        kind: rule.kind,
        value: rule.value.trim(),
        outcome: rule.outcome,
      ),
    );
  }

  for (final (kind, url) in [
    (GeoAddressKind.geoip, profile.geoipUrl),
    (GeoAddressKind.geosite, profile.geositeUrl),
  ]) {
    if (url != null && !linkGeoAddressAllowed(url)) {
      return Err(RoutingLinkGeoAddressRefused(kind));
    }
  }

  final adjustments = <ResolverAdjustment>[];
  final lists = <ResolverRole, List<String>>{};
  for (final (role, written) in [
    (ResolverRole.servers, profile.dnsServers),
    (ResolverRole.directServers, profile.dnsDirectServers),
  ]) {
    final (:kept, :refused, :altered) = linkResolvers(storedResolvers(written));
    adjustments.addAll([
      for (final entry in refused)
        ResolverAdjustment(
          role: role,
          entry: entry,
          kind: ResolverAdjustmentKind.dropped,
        ),
      for (final entry in altered)
        ResolverAdjustment(
          role: role,
          entry: entry,
          kind: ResolverAdjustmentKind.fragmentRemoved,
        ),
    ]);
    lists[role] = kept;
  }

  String? strategy;
  String? droppedStrategy;
  if (profile.domainStrategy case final written?) {
    if (linkDomainStrategyAllowed(written)) {
      strategy = written.trim().toLowerCase();
    } else {
      droppedStrategy = clampedForDisplay(written, maximum: linkEntryLimit);
    }
  }

  final kept = RuleGroupContent(
    rules: rules,
    geoipUrl: profile.geoipUrl,
    geositeUrl: profile.geositeUrl,
    domainStrategy: strategy,
    dnsServers: lists[ResolverRole.servers]!.isEmpty ? null : '[]',
    dnsDirectServers: lists[ResolverRole.directServers]!.isEmpty ? null : '[]',
  );
  // What the profile carried may all have been dropped above.
  if (kept.isEmpty) {
    return const Err(RoutingLinkProfileRefused(RoutingProfileEmpty()));
  }

  return Ok(
    RoutingLinkImport(
      rules: rules,
      profileName: switch (profile.name) {
        final name? => clampedForDisplay(name, maximum: Providers.nameLimit),
        null => null,
      },
      geoipUrl: profile.geoipUrl?.trim(),
      geositeUrl: profile.geositeUrl?.trim(),
      dnsServers: lists[ResolverRole.servers]!,
      dnsDirectServers: lists[ResolverRole.directServers]!,
      domainStrategy: strategy,
      resolverAdjustments: adjustments,
      droppedDomainStrategy: droppedStrategy,
    ),
  );
}

/// [readRoutingLink] on a worker under the payload cap, since a profile is as
/// large as its sender cares to make it. Null when it is over the cap or the
/// worker could not finish, whatever the reason.
Future<Result<RoutingLinkImport, RoutingLinkRefusal>?> readRoutingLinkOnWorker(
  String profileJson,
) => parseOnWorker(profileJson, readRoutingLink);

/// A link's geo address is dialled with nothing vouching for it: https, on a
/// host outside the user's own network.
bool linkGeoAddressAllowed(String url) {
  if (!isFetchableUrl(url)) return false;
  final address = Uri.parse(url.trim());
  return address.scheme == 'https' &&
      isAsciiHost(address.host) &&
      !isLocalHost(address.host);
}

/// A resolver survives only when it is positively known to be public and is
/// encrypted or travels through the tunnel, and loses its `#…` fragment.
/// [refused] and [altered] hold each entry as written.
({List<String> kept, List<String> refused, List<String> altered}) linkResolvers(
  Iterable<String> entries,
) {
  final kept = <String>[];
  final refused = <String>[];
  final altered = <String>[];
  for (final entry in entries) {
    final at = entry.indexOf('#');
    final bare = (at < 0 ? entry : entry.substring(0, at)).trim();
    if (bare.isEmpty || !resolverAllowed(null, bare)) {
      refused.add(entry);
      continue;
    }
    if (at >= 0) altered.add(entry);
    if (!kept.contains(bare)) kept.add(bare);
  }
  return (kept: kept, refused: refused, altered: altered);
}

/// Only what the engine that reads a strategy lists.
bool linkDomainStrategyAllowed(String strategy) =>
    domainStrategiesFor(VpnEngine.xray).contains(strategy.trim().toLowerCase());

/// A resolver list as the store keeps it: a JSON array of strings.
List<String> storedResolvers(String? encoded) {
  if (encoded == null) return const [];
  try {
    final decoded = jsonDecode(encoded);
    if (decoded is! List) return const [];
    return [
      for (final entry in decoded)
        if (entry is String && entry.trim().isNotEmpty) entry.trim(),
    ];
  } on FormatException {
    return const [];
  }
}

/// The host an address names, without scheme, port or path, for a summary that
/// must not show a key riding in the rest. A bare host or IP is its own host.
String addressHost(String address) {
  final trimmed = address.trim();
  final parsed = Uri.tryParse(
    trimmed.contains('://') ? trimmed : 'x://$trimmed',
  );
  return parsed?.host ?? '';
}
