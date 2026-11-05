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
) => _parse(json, tally: null);

/// Reads a provider's profile, keeping every entry the app will apply and
/// counting the others in [RuleGroupContent.droppedEntryCount]: an entry the
/// parser cannot type, a matcher the core refuses, an `app` sent to `reject`, a
/// `direct` that covers the whole address space.
/// A profile left with nothing to apply is refused as [RoutingProfileEmpty].
///
/// Whole-profile faults stay refusals: text that is not JSON, a document that is
/// not an object, a rule list that is not a list.
Result<RuleGroupContent, RoutingProfileFailure> readProviderProfile(
  String json,
) {
  final tally = _DroppedEntries();
  final RuleGroupContent content;
  switch (_parse(json, tally: tally)) {
    case Ok(:final value):
      content = value;
    case Err(:final failure):
      return Err(failure);
  }

  final kept = <RuleSpec>[];
  for (final rule in content.rules) {
    if (ruleFault(rule.kind, rule.value, rule.outcome) == null &&
        !_sendsEverythingDirect(rule)) {
      kept.add(rule);
    } else {
      tally.count++;
    }
  }
  final read = content.withRules(kept).withDroppedEntries(tally.count);
  return read.isEmpty ? const Err(RoutingProfileEmpty()) : Ok(read);
}

class _DroppedEntries {
  int count = 0;
}

Result<RuleGroupContent, RoutingProfileFailure> _parse(
  String json, {
  required _DroppedEntries? tally,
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
  final parsed =
      _isLegacy(decoded)
          ? _parseLegacy(decoded, tally)
          : _parseNative(decoded, tally);
  if (tally == null) {
    if (parsed case Ok(:final value) when value.isEmpty) {
      return const Err(RoutingProfileEmpty());
    }
  }
  return parsed;
}

/// A provider's profile may not take the whole network out of the tunnel: a
/// response altered on the way would otherwise send everything direct.
bool _sendsEverythingDirect(RuleSpec rule) =>
    rule.outcome == RuleOutcome.direct &&
    rule.kind == RuleKind.ip &&
    coversWholeAddressSpace(rule.value);

bool _isLegacy(Map<String, Object?> map) =>
    !_nativeKeys.any(map.containsKey) && _legacyKeys.any(map.containsKey);

Result<RuleGroupContent, RoutingProfileFailure> _parseNative(
  Map<String, Object?> map,
  _DroppedEntries? tally,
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
    dnsServers = _encodeStrings(_stringsOf(dns['servers']));
    dnsDirectServers = _encodeStrings(_stringsOf(dns['directServers']));
  }

  return Ok(
    RuleGroupContent(
      rules: rules,
      name: _text(map['name']),
      geoipUrl: _text(map['geoip']),
      geositeUrl: _text(map['geosite']),
      domainStrategy: _strategy(map['domainStrategy']),
      dnsServers: dnsServers,
      dnsDirectServers: dnsDirectServers,
    ),
  );
}

Result<RuleGroupContent, RoutingProfileFailure> _parseLegacy(
  Map<String, Object?> map,
  _DroppedEntries? tally,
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
      geoipUrl: _text(map['Geoipurl']),
      geositeUrl: _text(map['Geositeurl']),
      domainStrategy: _strategy(map['DomainStrategy']),
      dnsServers: _encodeStrings(
        _pick(map, const ['RemoteDNSDomain', 'RemoteDNSIP', 'RemoteDns']),
      ),
      dnsDirectServers: _encodeStrings(
        _pick(map, const ['DomesticDNSDomain', 'DomesticDNSIP', 'DomesticDns']),
      ),
    ),
  );
}

Result<void, RoutingProfileFailure> _classifyInto(
  Object? raw,
  RuleOutcome outcome,
  List<RuleSpec> into,
  _DroppedEntries? tally,
) {
  if (raw == null) return const Ok(null);
  if (raw is! List) return const Err(RoutingProfileMalformed());

  for (final entry in raw) {
    if (entry is! String) {
      if (tally == null) return const Err(RoutingProfileMalformed());
      tally.count++;
      continue;
    }
    switch (_classify(entry, outcome)) {
      case Ok(:final value):
        into.add(value);
      case Err(:final failure):
        if (tally == null) return Err(failure);
        tally.count++;
    }
  }
  return const Ok(null);
}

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
  if (matcher.contains(':')) return Err(RoutingRuleUnclassified(entry));
  return Ok(RuleSpec(kind: RuleKind.domain, value: matcher, outcome: outcome));
}

List<String> _pick(Map<String, Object?> map, List<String> keys) => [
  for (final key in keys)
    if (_text(map[key]) case final value?) value,
];

List<String> _stringsOf(Object? value) {
  if (value is! List) return const [];
  return [
    for (final entry in value)
      if (entry is String && entry.trim().isNotEmpty) entry.trim(),
  ];
}

String? _encodeStrings(List<String> values) =>
    values.isEmpty ? null : jsonEncode(values);

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String? _strategy(Object? value) => _text(value)?.toLowerCase();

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
