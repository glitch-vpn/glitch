// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../net/address_policy.dart';
import '../db/tables.dart';
import 'payload_limit.dart';
import 'routing_profile.dart';
import 'rule_content.dart';
import 'rule_values.dart';

/// How one thing a link carries stands against the user's own routing.
enum MergeStatus {
  /// The user has nothing there.
  added,

  /// The user already holds exactly this.
  same,

  /// The user holds something else. Every conflict starts as the link's side:
  /// the row carries the link's value, and the user's is on it beside.
  conflict,
}

enum GeoAddressKind { geoip, geosite }

/// Which of a profile's two resolver lists a row is.
enum ResolverRole { servers, directServers }

/// One line of the merge: a thing the link carries and what the user holds in
/// its place. Its link-side fields are already held to the checks a provider's
/// profile passes; its user-side fields are what the plan read, so the write can
/// tell that the user changed it since.
sealed class MergeRow {
  const MergeRow(this.status);

  final MergeStatus status;
}

/// A rule. [userOutcome] is what the user's group says about the same matcher,
/// null when it has none.
final class RuleMergeRow extends MergeRow {
  const RuleMergeRow({
    required MergeStatus status,
    required this.rule,
    required this.userOutcome,
  }) : super(status);

  final RuleSpec rule;
  final RuleOutcome? userOutcome;
}

/// A geo database address, whole.
final class GeoAddressMergeRow extends MergeRow {
  const GeoAddressMergeRow({
    required MergeStatus status,
    required this.kind,
    required this.url,
    required this.userUrl,
  }) : super(status);

  final GeoAddressKind kind;
  final String url;
  final String? userUrl;
}

/// A resolver list, whole and without any `#…` fragment, as a provider's is.
final class ResolversMergeRow extends MergeRow {
  const ResolversMergeRow({
    required MergeStatus status,
    required this.role,
    required this.resolvers,
    required this.userResolvers,
  }) : super(status);

  final ResolverRole role;
  final List<String> resolvers;
  final List<String> userResolvers;
}

final class DomainStrategyMergeRow extends MergeRow {
  const DomainStrategyMergeRow({
    required MergeStatus status,
    required this.strategy,
    required this.userStrategy,
  }) : super(status);

  final String strategy;
  final String? userStrategy;
}

enum ResolverAdjustmentKind {
  /// Local to the user's network, or not a shape that could be read as public.
  dropped,

  /// Kept without the `#…` that mihomo reads as the interface or proxy to dial
  /// through, `#DIRECT` leaving the tunnel.
  fragmentRemoved,
}

/// A resolver the link wrote that the plan did not take as written.
class ResolverAdjustment {
  ResolverAdjustment({
    required this.role,
    required String entry,
    required this.kind,
  }) : entry = clampedForDisplay(entry, maximum: entryLimit);

  static const entryLimit = 64;

  final ResolverRole role;

  /// As the link wrote it, clamped to be drawn.
  final String entry;
  final ResolverAdjustmentKind kind;
}

/// What the merge of a link's profile into the user's routing would do. A
/// profile is taken or refused whole as a provider's is, except for the two
/// fields a provider's loses piecemeal: the resolvers and the domain strategy it
/// may not set, which are named in [resolverAdjustments] and
/// [droppedDomainStrategy].
class RoutingMergePlan {
  const RoutingMergePlan({
    required this.rows,
    this.resolverAdjustments = const [],
    this.droppedDomainStrategy,
  });

  /// Rules in the profile's order, then the geo addresses, the resolver lists
  /// and the domain strategy.
  final List<MergeRow> rows;
  final List<ResolverAdjustment> resolverAdjustments;

  /// As the link wrote it, clamped to be drawn.
  final String? droppedDomainStrategy;
}

sealed class RoutingLinkRefusal {
  const RoutingLinkRefusal();
}

/// The profile is not one: not JSON, a shape of rules the parser cannot type, or
/// no rule at all.
final class RoutingLinkProfileRefused extends RoutingLinkRefusal {
  const RoutingLinkProfileRefused(this.failure);

  final RoutingProfileFailure failure;
}

/// A rule the app would not apply. Rule values are matchers rather than
/// credentials, so the entry is named.
final class RoutingLinkRuleRefused extends RoutingLinkRefusal {
  RoutingLinkRuleRefused(String entry)
    : entry = clampedForDisplay(entry, maximum: entryLimit);

  static const entryLimit = 64;

  final String entry;
}

/// A geo address the app would not dial. Named by which, never by address: it is
/// key material and rides on no failure.
final class RoutingLinkGeoAddressRefused extends RoutingLinkRefusal {
  const RoutingLinkGeoAddressRefused(this.kind);

  final GeoAddressKind kind;
}

/// Reads a link's profile against the user's own routing: their rules and geo
/// addresses, which live on their rule group, and their resolvers and domain
/// strategy, which live in the settings.
///
/// A link has no subscription to vouch for it, so every address it names is held
/// to the strictest case of a provider's: https only, and none on the user's own
/// network. The rules go through the same classification and matcher check as a
/// provider's, and a rule the core refuses refuses the profile whole.
Result<RoutingMergePlan, RoutingLinkRefusal> planRoutingMerge({
  required String profileJson,
  required RuleGroup userGroup,
  required List<RoutingRule> userRules,
  required String? userDnsServers,
  required String? userDnsDirectServers,
  required String? userDomainStrategy,
}) {
  final parsed = parseRoutingProfile(profileJson);
  final RuleGroupContent profile;
  switch (parsed) {
    case Ok(:final value):
      profile = value;
    case Err(:final failure):
      return Err(RoutingLinkProfileRefused(failure));
  }

  final heldOutcomes = <String, List<RuleOutcome>>{};
  for (final user in userRules) {
    heldOutcomes
        .putIfAbsent(matcherKey(user.kind, user.value), () => [])
        .add(user.outcome);
  }

  final rows = <MergeRow>[];
  final seen = <String>{};
  for (final rule in profile.rules) {
    if (ruleFault(rule.kind, rule.value, rule.outcome) != null) {
      return Err(RoutingLinkRuleRefused(rule.value));
    }
    final key = matcherKey(rule.kind, rule.value);
    // The parser reads the lists in the order reject, direct, proxy, which is
    // the order the engine lets them win, so the first of a matcher the profile
    // repeats is the one that would have applied.
    if (!seen.add(key)) continue;

    final held = heldOutcomes[key] ?? const <RuleOutcome>[];
    rows.add(
      RuleMergeRow(
        status:
            held.isEmpty
                ? MergeStatus.added
                : held.contains(rule.outcome)
                ? MergeStatus.same
                : MergeStatus.conflict,
        rule: RuleSpec(
          kind: rule.kind,
          value: rule.value.trim(),
          outcome: rule.outcome,
        ),
        userOutcome: held.firstOrNull,
      ),
    );
  }

  for (final (kind, url, stored) in [
    (GeoAddressKind.geoip, profile.geoipUrl, userGroup.geoipUrl),
    (GeoAddressKind.geosite, profile.geositeUrl, userGroup.geositeUrl),
  ]) {
    if (url == null) continue;
    if (!linkGeoAddressAllowed(url)) {
      return Err(RoutingLinkGeoAddressRefused(kind));
    }
    final user = storedGeoAddress(stored);
    rows.add(
      GeoAddressMergeRow(
        status:
            user == null
                ? MergeStatus.added
                : sameGeoAddress(url, user)
                ? MergeStatus.same
                : MergeStatus.conflict,
        kind: kind,
        url: url.trim(),
        userUrl: user,
      ),
    );
  }

  final adjustments = <ResolverAdjustment>[];
  for (final (role, written, stored) in [
    (ResolverRole.servers, profile.dnsServers, userDnsServers),
    (
      ResolverRole.directServers,
      profile.dnsDirectServers,
      userDnsDirectServers,
    ),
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
    if (kept.isEmpty) continue;

    final user = storedResolvers(stored);
    rows.add(
      ResolversMergeRow(
        status:
            user.isEmpty
                ? MergeStatus.added
                : listEquals(kept, user)
                ? MergeStatus.same
                : MergeStatus.conflict,
        role: role,
        resolvers: kept,
        userResolvers: user,
      ),
    );
  }

  String? droppedStrategy;
  if (profile.domainStrategy case final written?) {
    if (linkDomainStrategyAllowed(written)) {
      final user = storedDomainStrategy(userDomainStrategy);
      final strategy = written.trim().toLowerCase();
      rows.add(
        DomainStrategyMergeRow(
          status:
              user == null
                  ? MergeStatus.added
                  : user == strategy
                  ? MergeStatus.same
                  : MergeStatus.conflict,
          strategy: strategy,
          userStrategy: user,
        ),
      );
    } else {
      droppedStrategy = clampedForDisplay(written, maximum: 64);
    }
  }

  return Ok(
    RoutingMergePlan(
      rows: rows,
      resolverAdjustments: adjustments,
      droppedDomainStrategy: droppedStrategy,
    ),
  );
}

/// [planRoutingMerge] on a worker under the payload cap, since a profile is as
/// large as its sender cares to make it. Null when it is over the cap or the
/// worker could not finish, whatever the reason.
Future<Result<RoutingMergePlan, RoutingLinkRefusal>?> planRoutingMergeOnWorker({
  required String profileJson,
  required RuleGroup userGroup,
  required List<RoutingRule> userRules,
  required String? userDnsServers,
  required String? userDnsDirectServers,
  required String? userDomainStrategy,
}) => parseOnWorker(
  profileJson,
  (json) => planRoutingMerge(
    profileJson: json,
    userGroup: userGroup,
    userRules: userRules,
    userDnsServers: userDnsServers,
    userDnsDirectServers: userDnsDirectServers,
    userDomainStrategy: userDomainStrategy,
  ),
);

/// A link's geo address is dialled with nothing vouching for it: https, on a
/// host outside the user's own network.
bool linkGeoAddressAllowed(String url) {
  if (!isFetchableUrl(url)) return false;
  final address = Uri.parse(url.trim());
  return address.scheme == 'https' && !isLocalHost(address.host);
}

/// The same address, the host and the scheme read without regard to case and the
/// rest as written, since a path is case-sensitive.
bool sameGeoAddress(String a, String b) {
  final first = Uri.tryParse(a.trim());
  final second = Uri.tryParse(b.trim());
  return first != null && second != null
      ? first == second
      : a.trim() == b.trim();
}

/// A link has no subscription to vouch for it, so its resolvers are held to the
/// transport of the strictest origin, an https one.
final _strictestOrigin = Uri.parse('https://link.invalid');

/// A resolver survives only when it is positively known to be public and is
/// encrypted or travels through the tunnel, and loses its `#…` fragment. [refused] and [altered] hold each entry as written.
({List<String> kept, List<String> refused, List<String> altered}) linkResolvers(
  Iterable<String> entries,
) {
  final kept = <String>[];
  final refused = <String>[];
  final altered = <String>[];
  for (final entry in entries) {
    final at = entry.indexOf('#');
    final bare = (at < 0 ? entry : entry.substring(0, at)).trim();
    if (bare.isEmpty ||
        resolverIsLocal(bare) != false ||
        !resolverTransportAllowed(_strictestOrigin, bare)) {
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

/// What the plan and the write both read the user's own value as, so a row's
/// user side compares equal to the store until the user changes it.
String? storedGeoAddress(String? stored) =>
    stored == null || stored.trim().isEmpty ? null : stored.trim();

String? storedDomainStrategy(String? stored) =>
    stored == null || stored.trim().isEmpty
        ? null
        : stored.trim().toLowerCase();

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
