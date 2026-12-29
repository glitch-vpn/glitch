// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/tables.dart';
import 'rule_content.dart';
import 'rule_values.dart';

sealed class RoutingProfileFailure {
  const RoutingProfileFailure();
}

final class RoutingProfileTooLarge extends RoutingProfileFailure {
  const RoutingProfileTooLarge();
}

final class RoutingProfileMalformed extends RoutingProfileFailure {
  const RoutingProfileMalformed();

  @override
  String toString() => 'RoutingProfileMalformed()';
}

/// [RuleGroupContent.isEmpty]: nothing to apply. Taking a group's rules back is
/// a withdrawal (`off`, `routing-enable: 0`), not an empty profile.
final class RoutingProfileEmpty extends RoutingProfileFailure {
  const RoutingProfileEmpty();

  @override
  String toString() => 'RoutingProfileEmpty()';
}

/// A rule entry the parser cannot type: an unknown prefix, or a known prefix
/// with nothing after it. Clamped on the way in because it arrives over the
/// wire and lands in a toast.
final class RoutingRuleUnclassified extends RoutingProfileFailure {
  RoutingRuleUnclassified(String entry)
    : entry = clampedForDisplay(entry, maximum: entryLimit);

  static const entryLimit = 64;

  final String entry;

  @override
  String toString() => 'RoutingRuleUnclassified($entry)';
}

/// Reads a decoded routing profile in either of the two documented shapes into
/// the storage-layer [RuleGroupContent]. Detection is by key: a document with a
/// PascalCase key and none of the native shape's keys is the legacy shape.
///
/// Classification only — a rule the routing core would refuse is still typed
/// here. An entry the parser cannot type refuses the profile whole, which is
/// the rule of a routing link; a provider's profile goes through
/// [readProviderProfile] instead.
Result<RuleGroupContent, RoutingProfileFailure> parseRoutingProfile(
  String json,
) => switch (_parse(json, tally: null)) {
  Ok(:final value) when value.isEmpty => const Err(RoutingProfileEmpty()),
  final read => read,
};

/// What the file of a group holds beside the profile a provider serves, under
/// keys no other reader takes. [dnsHosts] is as written, each name with an
/// address or a list of them.
class RoutingFileSettings {
  const RoutingFileSettings({
    this.enabled = true,
    this.appliesTo,
    this.dnsHosts = const {},
  });

  final bool enabled;

  /// The names of the providers whose servers the group applies to; null for
  /// every server.
  final List<String>? appliesTo;
  final Map<String, Object?> dnsHosts;
}

/// Reads a file as [parseRoutingProfile] reads a link, with what
/// [encodeRoutingProfile] writes beside the profile. A profile with nothing to
/// apply is left for the caller to judge, since a file may hold settings alone.
Result<(RuleGroupContent, RoutingFileSettings), RoutingProfileFailure>
parseRoutingFile(String json) {
  final RuleGroupContent content;
  switch (_parse(json, tally: null)) {
    case Ok(:final value):
      content = value;
    case Err(:final failure):
      return Err(failure);
  }

  final map = jsonDecode(json) as Map<String, Object?>;
  final hosts = switch (map['dns']) {
    {'hosts': final Object? written} => written,
    _ => map['DnsHosts'],
  };
  return Ok((
    content,
    RoutingFileSettings(
      enabled: map['enabled'] != false,
      // A scope that does not read applies nowhere rather than everywhere.
      appliesTo: switch (map['appliesTo']) {
        null => null,
        final List<Object?> names => [...names.whereType<String>()],
        _ => const [],
      },
      dnsHosts: hosts is Map<String, Object?> ? hosts : const {},
    ),
  ));
}

/// Reads a provider's profile, keeping every entry the app will apply and
/// counting the others in [RuleGroupContent.droppedEntryCount]: an entry the
/// parser cannot type, a matcher the core refuses, an `app` sent to `reject`, an
/// IPv4 address written as IPv6, a `direct` that covers a whole address family
/// (by one block or by several), a broad site pattern or a negated `geoip` in
/// `direct`. A geo address, resolver or domain strategy of the wrong type
/// counts too. A profile left with nothing to apply is refused as
/// [RoutingProfileEmpty].
///
/// Whole-profile faults stay refusals: text that is not JSON, a document that is
/// not an object, a rule list that is not a list, more than
/// [maximumProfileRules], a `routes` that does not read (leaving one route out
/// would send its sites elsewhere).
Result<RuleGroupContent, RoutingProfileFailure> readProviderProfile(
  String json,
) {
  final tally = _ProviderTally();
  final RuleGroupContent content;
  switch (_parse(json, tally: tally)) {
    case Ok(:final value):
      content = value;
    case Err(:final failure):
      return Err(failure);
  }

  final read = content
      .withRules(_applicable(content.rules, tally))
      .withDroppedEntries(tally.droppedCount);
  return read.isEmpty ? const Err(RoutingProfileEmpty()) : Ok(read);
}

class _ProviderTally {
  int droppedCount = 0;

  /// The entries read as rules, of all the lists together.
  int ruleCount = 0;
}

/// The most rules one profile of a provider may hold, a number chosen here:
/// every start reads each of them again, and a longer list belongs in a geo file.
const maximumProfileRules = 50000;

/// The most resolvers one list of a file or of a provider's profile gives, and
/// the longest address or name it gives: the panel draws each of them whole.
const maximumProfileResolvers = 16;
const maximumProfileEntry = 512;

Result<RuleGroupContent, RoutingProfileFailure> _parse(
  String json, {
  required _ProviderTally? tally,
}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(json);
  } on FormatException {
    return const Err(RoutingProfileMalformed());
  }

  if (decoded is! Map<String, Object?>) {
    return const Err(RoutingProfileMalformed());
  }
  final List<RuleSpec> routes;
  if (decoded.containsKey('routes')) {
    switch (_routesOf(decoded['routes'], tally)) {
      case Ok(:final value):
        routes = value;
      case Err(:final failure):
        return Err(failure);
    }
  } else {
    routes = const [];
  }
  return switch (_isLegacy(decoded)
      ? _parseLegacy(decoded, tally)
      : _parseNative(decoded, tally)) {
    Ok(:final value) when routes.isNotEmpty => Ok(
      value.withRules([...value.rules, ...routes]),
    ),
    final parsed => parsed,
  };
}

/// Whether [rule] fits names that have nothing in common. `direct` is for the
/// sites a provider names, and one like that would take the rest out of the
/// tunnel with them.
bool _matchesUnrelatedSites(RuleSpec rule) {
  const sites = ['vux.dev', 'plim.org', 'norf.net', 'zab.co.uk'];
  return switch (rule.kind) {
    RuleKind.keyword =>
      rule.value.length < 2 ||
          sites.every((site) => site.contains(rule.value.toLowerCase())),
    // xray minds the case of a letter, mihomo does not.
    RuleKind.regexp => [true, false].any((caseSensitive) {
      final pattern = _sitePattern(rule.value, caseSensitive: caseSensitive);
      return pattern == null || sites.every(pattern.hasMatch);
    }),
    _ => false,
  };
}

/// [value] as the engines read it, or null where Dart cannot. Both accept
/// absolute anchors and Unicode categories. Dart needs line anchors on these
/// single-line names and Unicode mode for categories.
RegExp? _sitePattern(String value, {required bool caseSensitive}) {
  final pattern = value.replaceAllMapped(
    _regexpEscape,
    (match) => switch (match[0]) {
      r'\A' => '^',
      r'\z' => r'$',
      _ => match[0]!,
    },
  );
  RegExp? read({required bool unicode}) {
    try {
      return RegExp(pattern, unicode: unicode, caseSensitive: caseSensitive);
    } on FormatException {
      return null;
    }
  }

  final namesCategory = _regexpEscape
      .allMatches(value)
      .any((match) => match[0] == r'\p' || match[0] == r'\P');
  // Some punctuation may only be escaped outside Dart's Unicode mode.
  return read(unicode: true) ?? (namesCategory ? null : read(unicode: false));
}

final _regexpEscape = RegExp(r'\\.');

/// The rules of a provider's profile the app applies, counting each it leaves
/// out. A provider's profile may not take the whole network out of the tunnel:
/// a `direct` block of prefix length zero, `direct` blocks that together cover a
/// family, a negated `geoip` (everything but a country) and a site matcher that
/// fits unrelated names all go. An IPv4 address written as IPv6 goes whatever
/// its outcome.
List<RuleSpec> _applicable(List<RuleSpec> rules, _ProviderTally tally) {
  bool directIp(RuleSpec rule) =>
      rule.kind == RuleKind.ip && rule.outcome == RuleOutcome.direct;

  final kept = <RuleSpec>[];
  for (final rule in rules) {
    final direct = rule.outcome == RuleOutcome.direct;
    final refused =
        ruleFault(rule.kind, rule.value, rule.outcome) != null ||
        (direct && _matchesUnrelatedSites(rule)) ||
        (rule.kind == RuleKind.ip &&
            (isIpv4MappedAddress(rule.value) ||
                (direct && coversWholeAddressSpace(rule.value)))) ||
        (direct &&
            rule.kind == RuleKind.geoip &&
            rule.value.trim().startsWith('!'));
    if (refused) {
      tally.droppedCount++;
    } else {
      kept.add(rule);
    }
  }

  final covered = familiesSpanningPublicSpace([
    for (final rule in kept)
      if (directIp(rule)) rule.value,
  ]);
  if (covered.isEmpty) return kept;

  final remaining = <RuleSpec>[];
  for (final rule in kept) {
    if (directIp(rule) && covered.contains(addressFamilyOf(rule.value))) {
      tally.droppedCount++;
    } else {
      remaining.add(rule);
    }
  }
  return remaining;
}

bool _isLegacy(Map<String, Object?> map) =>
    !_nativeKeys.any(map.containsKey) && _legacyKeys.any(map.containsKey);

Result<RuleGroupContent, RoutingProfileFailure> _parseNative(
  Map<String, Object?> map,
  _ProviderTally? tally,
) {
  final rules = <RuleSpec>[];
  for (final (key, outcome) in const [
    ('reject', RuleOutcome.reject),
    ('direct', RuleOutcome.direct),
    ('proxy', RuleOutcome.proxy),
  ]) {
    if (_classifyInto(map[key], outcome, rules, tally) case Err(
      :final failure,
    )) {
      return Err(failure);
    }
  }

  String? dnsServers, dnsDirectServers;
  if (map['dns'] case final Map dns) {
    dnsServers = _encodeStrings(_stringsOf(dns['servers'], tally));
    dnsDirectServers = _encodeStrings(_stringsOf(dns['directServers'], tally));
  } else if (map['dns'] != null) {
    tally?.droppedCount++;
  }

  return Ok(
    RuleGroupContent(
      rules: rules,
      name: _text(map['name']),
      geoipUrl: _geoAddress(map['geoip'], tally),
      geositeUrl: _geoAddress(map['geosite'], tally),
      domainStrategy: _strategy(map['domainStrategy'], tally),
      dnsServers: dnsServers,
      dnsDirectServers: dnsDirectServers,
    ),
  );
}

Result<RuleGroupContent, RoutingProfileFailure> _parseLegacy(
  Map<String, Object?> map,
  _ProviderTally? tally,
) {
  final rules = <RuleSpec>[];
  for (final (keys, outcome) in const [
    (['BlockSites', 'BlockIp'], RuleOutcome.reject),
    (['DirectSites', 'DirectIp'], RuleOutcome.direct),
    (['ProxySites', 'ProxyIp'], RuleOutcome.proxy),
  ]) {
    for (final key in keys) {
      if (_classifyInto(map[key], outcome, rules, tally) case Err(
        :final failure,
      )) {
        return Err(failure);
      }
    }
  }

  return Ok(
    RuleGroupContent(
      rules: rules,
      name: _text(map['Name']),
      geoipUrl: _geoAddress(map['Geoipurl'], tally),
      geositeUrl: _geoAddress(map['Geositeurl'], tally),
      domainStrategy: _strategy(map['DomainStrategy'], tally),
      dnsServers: _encodeStrings(
        _pick(map, const [
          'RemoteDNSDomain',
          'RemoteDNSIP',
          'RemoteDns',
        ], tally),
      ),
      dnsDirectServers: _encodeStrings(
        _pick(map, const [
          'DomesticDNSDomain',
          'DomesticDNSIP',
          'DomesticDns',
        ], tally),
      ),
    ),
  );
}

/// The most routes one profile may hold, far over the targets a session carries
/// (`VpnRouteTargets`).
const maximumRoutes = 256;

/// The most different entries the `match` lists of one profile may hold
/// together, since each is stored with the names its route goes to.
const maximumRoutedEntries = 10000;

/// The longest name a route may write: a server's, with room for a flag and
/// what stands between the two.
const _maximumRouteName = maximumDisplayedText + 32;

/// The rules of `routes`, the same list in both shapes. A null [tally] is a
/// link or a file, which has no subscription for the names to belong to. An
/// entry two routes hold stays with the first, which the core would follow.
Result<List<RuleSpec>, RoutingProfileFailure> _routesOf(
  Object? routes,
  _ProviderTally? tally,
) {
  if (tally == null) return Err(RoutingRuleUnclassified('routes'));
  if (routes is! List || routes.length > maximumRoutes) {
    return const Err(RoutingProfileMalformed());
  }

  final rules = <RuleSpec>[];
  final seen = <String>{};
  for (final route in routes) {
    if (route is! Map<String, Object?>) {
      return const Err(RoutingProfileMalformed());
    }
    final names = _routeNames(route);
    if (names == null || route['match'] is! List) {
      return const Err(RoutingProfileMalformed());
    }
    final matched = <RuleSpec>[];
    if (_classifyInto(route['match'], RuleOutcome.route, matched, tally)
        case Err(:final failure)) {
      return Err(failure);
    }
    for (final rule in matched) {
      // An entry that is left out later stands for no other.
      final wellFormed = ruleFault(rule.kind, rule.value, rule.outcome) == null;
      if (wellFormed && !seen.add(matcherKey(rule.kind, rule.value))) continue;
      if (rules.length == maximumRoutedEntries) {
        return const Err(RoutingProfileMalformed());
      }
      rules.add(
        RuleSpec(
          kind: rule.kind,
          value: rule.value,
          outcome: rule.outcome,
          routeNames: names,
        ),
      );
    }
  }
  return Ok(rules);
}

/// The one name under `server`, or the two or three different ones under
/// `chain`; null when the route holds neither, both or names that do not read.
List<String>? _routeNames(Map<String, Object?> route) {
  final isChain = route.containsKey('chain');
  if (route.containsKey('server') == isChain) return null;

  final written = isChain ? route['chain'] : [route['server']];
  if (written is! List || written.length > maxChainHops) return null;
  if (isChain && written.length < minChainHops) return null;
  final names = <String>{};
  for (final name in written) {
    if (name is! String) return null;
    final cleaned = cleanedForDisplay(name);
    if (cleaned.isEmpty || cleaned.length > _maximumRouteName) return null;
    if (!names.add(cleaned)) return null;
  }
  return names.toList();
}

Result<void, RoutingProfileFailure> _classifyInto(
  Object? raw,
  RuleOutcome outcome,
  List<RuleSpec> into,
  _ProviderTally? tally,
) {
  if (raw == null) return const Ok(null);
  if (raw is! List) return const Err(RoutingProfileMalformed());

  for (final entry in raw) {
    if (entry is! String) {
      if (tally == null) return const Err(RoutingProfileMalformed());
      tally.droppedCount++;
      continue;
    }
    switch (_classify(entry, outcome)) {
      case Ok(:final value):
        if (tally != null && ++tally.ruleCount > maximumProfileRules) {
          return const Err(RoutingProfileTooLarge());
        }
        into.add(value);
      case Err(:final failure):
        if (tally == null) return Err(failure);
        tally.droppedCount++;
    }
  }
  return const Ok(null);
}

/// A range or a dotted number, which is never a domain, whether or not it
/// parses as an address.
final _numericAddress = RegExp(r'/|^\d+(?:\.\d+)+$');

Result<RuleSpec, RoutingProfileFailure> _classify(
  String entry,
  RuleOutcome outcome,
) {
  final matcher = entry.trim();
  if (matcher.isEmpty) return Err(RoutingRuleUnclassified(entry));

  for (final prefix in _prefixes.entries) {
    if (matcher.startsWith(prefix.key)) {
      final value = matcher.substring(prefix.key.length).trim();
      if (value.isEmpty) return Err(RoutingRuleUnclassified(entry));
      return Ok(RuleSpec(kind: prefix.value, value: value, outcome: outcome));
    }
  }

  // No known prefix: an IP or CIDR if it parses as one, otherwise a bare domain
  // suffix. A colon left over is an unrecognised prefix, since a domain never
  // carries one and every valid IPv6 form is already taken above.
  if (isWellFormedMatcher(RuleKind.ip, matcher)) {
    return Ok(RuleSpec(kind: RuleKind.ip, value: matcher, outcome: outcome));
  }
  if (matcher.contains(':') || _numericAddress.hasMatch(matcher)) {
    return Err(RoutingRuleUnclassified(entry));
  }
  return Ok(RuleSpec(kind: RuleKind.domain, value: matcher, outcome: outcome));
}

List<String> _pick(
  Map<String, Object?> map,
  List<String> keys,
  _ProviderTally? tally,
) {
  final values = <String>[];
  for (final key in keys) {
    if (map[key] == null) continue;
    if (_text(map[key]) case final value?) {
      values.add(value);
    } else {
      tally?.droppedCount++;
    }
  }
  return values;
}

List<String> _stringsOf(Object? value, _ProviderTally? tally) {
  if (value == null) return const [];
  if (value is! List) {
    tally?.droppedCount++;
    return const [];
  }
  final strings = <String>[];
  for (final entry in value) {
    final text = _text(entry);
    final fits =
        tally == null ||
        strings.length < maximumProfileResolvers &&
            (text?.length ?? 0) <= maximumProfileEntry;
    if (text != null && fits) {
      strings.add(text);
    } else {
      tally?.droppedCount++;
    }
  }
  return strings;
}

/// A geo address that is present but not text, or blank, is counted among the
/// entries left out.
String? _geoAddress(Object? value, _ProviderTally? tally) {
  final address = _text(value);
  if (address == null && value != null) tally?.droppedCount++;
  return address;
}

String? _encodeStrings(List<String> values) =>
    values.isEmpty ? null : jsonEncode(values);

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String? _strategy(Object? value, _ProviderTally? tally) {
  final strategy = _text(value)?.toLowerCase();
  if (strategy == null && value != null) tally?.droppedCount++;
  return strategy;
}

/// Writes [content] as the native routing profile, the document a provider
/// serves and `parseRoutingProfile` reads back: the name, the geo addresses and
/// the domain strategy when set, the resolvers under `dns` and the rules under
/// `reject`, `direct` and `proxy` in their order. [dnsHosts] is the stored
/// records, written beside the resolvers when there are any. [enabled] and
/// [appliesTo] are of [RoutingFileSettings], written only when they are not
/// what a new group has.
String encodeRoutingProfile(
  RuleGroupContent content, {
  String? dnsHosts,
  bool enabled = true,
  List<String>? appliesTo,
}) {
  final profile = <String, Object?>{};
  if (content.name != null) profile['name'] = content.name;
  if (content.geoipUrl != null) profile['geoip'] = content.geoipUrl;
  if (content.geositeUrl != null) profile['geosite'] = content.geositeUrl;
  if (content.domainStrategy != null) {
    profile['domainStrategy'] = content.domainStrategy;
  }
  if (!enabled) profile['enabled'] = false;
  if (appliesTo != null) profile['appliesTo'] = appliesTo;

  final dns = <String, Object?>{};
  for (final (key, stored) in [
    ('servers', content.dnsServers),
    ('directServers', content.dnsDirectServers),
    ('hosts', dnsHosts),
  ]) {
    if (stored == null || stored.trim().isEmpty) continue;
    try {
      dns[key] = jsonDecode(stored);
    } on FormatException {
      continue;
    }
  }
  if (dns.isNotEmpty) profile['dns'] = dns;

  for (final (key, outcome) in const [
    ('reject', RuleOutcome.reject),
    ('direct', RuleOutcome.direct),
    ('proxy', RuleOutcome.proxy),
  ]) {
    final entries = [
      for (final rule in content.rules)
        if (rule.outcome == outcome) _entryOf(rule),
    ];
    if (entries.isNotEmpty) profile[key] = entries;
  }

  return const JsonEncoder.withIndent('  ').convert(profile);
}

/// One rule as its entry: an address stands bare, every other kind under the
/// prefix `_prefixes` reads it by.
String _entryOf(RuleSpec rule) {
  if (rule.kind == RuleKind.ip) return rule.value;
  final prefix =
      _prefixes.entries.firstWhere((entry) => entry.value == rule.kind).key;
  return '$prefix${rule.value}';
}

const _prefixes = <String, RuleKind>{
  'geosite:': RuleKind.geosite,
  'geoip:': RuleKind.geoip,
  'domain:': RuleKind.domain,
  'full:': RuleKind.full,
  'keyword:': RuleKind.keyword,
  'regexp:': RuleKind.regexp,
  'process:': RuleKind.process,
  'app:': RuleKind.app,
};

// The fields `_parseNative` reads; a second copy of that list.
const _nativeKeys = {
  'name',
  'reject',
  'direct',
  'proxy',
  'geoip',
  'geosite',
  'domainStrategy',
  'dns',
};

const _legacyKeys = {
  'Name',
  'DomainStrategy',
  'ProxySites',
  'ProxyIp',
  'DirectSites',
  'DirectIp',
  'BlockSites',
  'BlockIp',
  'Geoipurl',
  'Geositeurl',
  'RemoteDNSDomain',
  'RemoteDNSIP',
  'RemoteDns',
  'DomesticDNSDomain',
  'DomesticDNSIP',
  'DomesticDns',
  'DnsHosts',
  'GlobalProxy',
  'FakeDNS',
  'LastUpdated',
};
