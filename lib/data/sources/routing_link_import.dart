// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/tables.dart';
import '../net/address_policy.dart';
import 'dns_editor_text.dart';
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
///
/// A file the user picked ([readRoutingFile]) may set what they may type
/// themselves, and loses piecemeal whatever the app does not take of it.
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
    this.fromFile = false,
    this.enabled = true,
    this.appliesTo,
    this.dnsRecords = const {},
    this.refusedRecords = 0,
    this.refusedGeoAddresses = const {},
  });

  final bool fromFile;
  final bool enabled;

  /// The names of the providers whose servers the group applies to, as the file
  /// wrote them; null for every server.
  final List<String>? appliesTo;

  /// Each name with its addresses.
  final Map<String, List<String>> dnsRecords;
  final int refusedRecords;
  final Set<GeoAddressKind> refusedGeoAddresses;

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
  return switch (parseRoutingProfile(profileJson)) {
    Ok(:final value) => _readImport(value),
    Err(:final failure) => Err(RoutingLinkProfileRefused(failure)),
  };
}

/// Reads a file the user picked, such as one a group was exported to.
///
/// It may be somebody else's and does not say so, so what it may set beyond a
/// link is what the user may type and the panel shows whole before the group is
/// made: a geo address over `http` or on the home network, a resolver there or
/// with a `#…`, DNS records.
Result<RoutingLinkImport, RoutingLinkRefusal> readRoutingFile(
  String profileJson,
) => switch (parseRoutingFile(profileJson)) {
  Ok(value: (final content, final settings)) => _readImport(
    content,
    file: settings,
  ),
  Err(:final failure) => Err(RoutingLinkProfileRefused(failure)),
};

Result<RoutingLinkImport, RoutingLinkRefusal> _readImport(
  RuleGroupContent profile, {
  RoutingFileSettings? file,
}) {
  final fromFile = file != null;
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

  final refusedGeo = <GeoAddressKind>{};
  for (final (kind, url) in [
    (GeoAddressKind.geoip, profile.geoipUrl),
    (GeoAddressKind.geosite, profile.geositeUrl),
  ]) {
    if (url == null || importedGeoAddressAllowed(url, fromFile: fromFile)) {
      continue;
    }
    if (!fromFile) return Err(RoutingLinkGeoAddressRefused(kind));
    refusedGeo.add(kind);
  }

  final adjustments = <ResolverAdjustment>[];
  final lists = <ResolverRole, List<String>>{};
  for (final (role, written) in [
    (ResolverRole.servers, profile.dnsServers),
    (ResolverRole.directServers, profile.dnsDirectServers),
  ]) {
    final (:kept, :refused, :altered) = importedResolvers(
      storedResolvers(written),
      fromFile: fromFile,
    );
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

  final geoipUrl =
      refusedGeo.contains(GeoAddressKind.geoip)
          ? null
          : profile.geoipUrl?.trim();
  final geositeUrl =
      refusedGeo.contains(GeoAddressKind.geosite)
          ? null
          : profile.geositeUrl?.trim();
  final written = file?.dnsHosts ?? const <String, Object?>{};
  final records = <String, List<String>>{
    for (final MapEntry(key: name, :value) in written.entries)
      if (_recordAddresses(name, value) case final addresses?)
        name.trim(): addresses,
  };

  final kept = RuleGroupContent(
    rules: rules,
    geoipUrl: geoipUrl,
    geositeUrl: geositeUrl,
    domainStrategy: strategy,
    dnsServers: lists[ResolverRole.servers]!.isEmpty ? null : '[]',
    dnsDirectServers: lists[ResolverRole.directServers]!.isEmpty ? null : '[]',
  );
  // What the profile carried may all have been dropped above.
  final holdsMore =
      fromFile &&
      (records.isNotEmpty || geoipUrl != null || geositeUrl != null);
  if (kept.isEmpty && !holdsMore) {
    return const Err(RoutingLinkProfileRefused(RoutingProfileEmpty()));
  }

  return Ok(
    RoutingLinkImport(
      rules: rules,
      profileName: switch (profile.name) {
        final name? => clampedForDisplay(name, maximum: Providers.nameLimit),
        null => null,
      },
      geoipUrl: geoipUrl,
      geositeUrl: geositeUrl,
      dnsServers: lists[ResolverRole.servers]!,
      dnsDirectServers: lists[ResolverRole.directServers]!,
      domainStrategy: strategy,
      resolverAdjustments: adjustments,
      droppedDomainStrategy: droppedStrategy,
      fromFile: fromFile,
      enabled: file?.enabled ?? true,
      appliesTo: file?.appliesTo,
      dnsRecords: records,
      refusedRecords: written.length - records.length,
      refusedGeoAddresses: refusedGeo,
    ),
  );
}

/// [readRoutingLink] on a worker under the payload cap, since a profile is as
/// large as its sender cares to make it. Null when it is over the cap or the
/// worker could not finish, whatever the reason.
Future<Result<RoutingLinkImport, RoutingLinkRefusal>?> readRoutingLinkOnWorker(
  String profileJson,
) => parseOnWorker(profileJson, readRoutingLink);

/// [readRoutingFile] on a worker, as [readRoutingLinkOnWorker] is.
Future<Result<RoutingLinkImport, RoutingLinkRefusal>?> readRoutingFileOnWorker(
  String profileJson,
) => parseOnWorker(profileJson, readRoutingFile);

/// The most resolvers one list of a file gives, and the longest address or name
/// it gives: the panel draws each of them whole.
const maximumFileResolvers = 16;
const maximumFileEntry = 512;

/// Whether an import may name the geo address [url]. A login is refused in a
/// file's: the request would carry it to a device of the home network that the
/// file's author chose.
bool importedGeoAddressAllowed(String url, {required bool fromFile}) =>
    fromFile
        ? isFetchableUrl(url) &&
            url.trim().length <= maximumFileEntry &&
            Uri.parse(url.trim()).userInfo.isEmpty
        : linkGeoAddressAllowed(url);

/// [linkResolvers] for a link; for a file every resolver the user might have
/// typed, as written.
({List<String> kept, List<String> refused, List<String> altered})
importedResolvers(Iterable<String> entries, {required bool fromFile}) {
  final strict = linkResolvers(entries);
  if (!fromFile) return strict;

  final kept = <String>{};
  final refused = <String>[];
  for (final entry in entries) {
    final reads =
        (isDnsServerAddress(entry) || strict.kept.contains(entry)) &&
        entry.length <= maximumFileEntry &&
        !holdsUrlUnsafe(entry) &&
        (!entry.contains('://') || addressHost(entry).isNotEmpty);
    if (reads && (kept.length < maximumFileResolvers || kept.contains(entry))) {
      kept.add(entry);
    } else {
      refused.add(entry);
    }
  }
  return (kept: [...kept], refused: refused, altered: const []);
}

/// Whether [resolver], set as one through the VPN, may be asked outside it: one
/// of the home network, one dialled directly (`+local`), and one whose `#…`
/// names the interface or proxy to dial through.
bool resolverMayBypassVpn(String resolver) =>
    resolver.contains('#') ||
    resolver.split('://').first.toLowerCase().contains('+local') ||
    resolverIsLocal(resolver) != false;

/// Whether a file may set the DNS record [name] to [addresses].
bool fileRecordAllowed(String name, List<String> addresses) =>
    name.length <= maximumFileEntry &&
    isDnsRecordDomain(name) &&
    !holdsUrlUnsafe(name.trim()) &&
    addresses.isNotEmpty &&
    addresses.length <= maximumFileResolvers &&
    addresses.every(isDnsRecordAddress);

/// The addresses of a record as a file wrote them, one or a list; null when the
/// record is not taken.
List<String>? _recordAddresses(String name, Object? written) {
  final entries = written is List ? written : [written];
  final addresses = [
    for (final entry in entries)
      if (entry is String) entry.trim(),
  ];
  return addresses.length == entries.length &&
          fileRecordAllowed(name, addresses)
      ? addresses
      : null;
}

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

/// The host an address names, without scheme, port or path, for a summary that
/// must not show a key riding in the rest. A bare host or IP is its own host.
String addressHost(String address) {
  final trimmed = address.trim();
  final parsed = Uri.tryParse(
    trimmed.contains('://') ? trimmed : 'x://$trimmed',
  );
  return parsed?.host ?? '';
}
