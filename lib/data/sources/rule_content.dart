// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../db/tables.dart';
import 'rule_values.dart';

class RuleSpec {
  const RuleSpec({
    required this.kind,
    required this.value,
    required this.outcome,
  });

  final RuleKind kind;
  final String value;
  final RuleOutcome outcome;
}

extension RuleSpecReach on RuleSpec {
  /// Whether the rule sends traffic outside the VPN: it goes direct, it names an
  /// app or a process (which the user cannot read the reach of), or its network
  /// is the whole address space. A user reads these before adding a profile
  /// that carries them.
  bool get bypassesVpn =>
      outcome == RuleOutcome.direct ||
      kind == RuleKind.app ||
      kind == RuleKind.process ||
      (kind == RuleKind.ip && coversWholeAddressSpace(value));
}

/// What a provider delivers with its rules. The two dns fields are JSON as it
/// sent them — reading them belongs to the routing layer, not to storage.
/// [droppedEntryCount] is how many entries of the profile the app left out.
///
/// [appRules] is the rules of the provider's per-app list when they ride beside
/// the profile, waiting for the user's tap; null leaves the applied ones as
/// they are. They are no part of the profile, so [digest] leaves them out.
class RuleGroupContent {
  const RuleGroupContent({
    required this.rules,
    this.name,
    this.geoipUrl,
    this.geositeUrl,
    this.domainStrategy,
    this.dnsServers,
    this.dnsDirectServers,
    this.droppedEntryCount = 0,
    this.appRules,
  });

  final List<RuleSpec> rules;
  final String? name;
  final String? geoipUrl;
  final String? geositeUrl;
  final String? domainStrategy;
  final String? dnsServers;
  final String? dnsDirectServers;
  final int droppedEntryCount;
  final List<RuleSpec>? appRules;

  /// The name alone is a label, not a setting, and a geo address only serves
  /// rules, so neither counts.
  bool get isEmpty =>
      rules.isEmpty &&
      domainStrategy == null &&
      dnsServers == null &&
      dnsDirectServers == null;

  RuleGroupContent withRules(List<RuleSpec> kept) => RuleGroupContent(
    rules: kept,
    name: name,
    geoipUrl: geoipUrl,
    geositeUrl: geositeUrl,
    domainStrategy: domainStrategy,
    dnsServers: dnsServers,
    dnsDirectServers: dnsDirectServers,
    droppedEntryCount: droppedEntryCount,
    appRules: appRules,
  );

  RuleGroupContent withAppRules(List<RuleSpec>? kept) => RuleGroupContent(
    rules: rules,
    name: name,
    geoipUrl: geoipUrl,
    geositeUrl: geositeUrl,
    domainStrategy: domainStrategy,
    dnsServers: dnsServers,
    dnsDirectServers: dnsDirectServers,
    droppedEntryCount: droppedEntryCount,
    appRules: kept,
  );

  RuleGroupContent withDroppedEntries(int count) => RuleGroupContent(
    rules: rules,
    name: name,
    geoipUrl: geoipUrl,
    geositeUrl: geositeUrl,
    domainStrategy: domainStrategy,
    dnsServers: dnsServers,
    dnsDirectServers: dnsDirectServers,
    droppedEntryCount: count,
    appRules: appRules,
  );

  static Map<String, String> _specJson(RuleSpec rule) => {
    'kind': rule.kind.name,
    'value': rule.value,
    'outcome': rule.outcome.name,
  };

  Map<String, Object?> get _profileFields => {
    'name': name,
    'geoipUrl': geoipUrl,
    'geositeUrl': geositeUrl,
    'domainStrategy': domainStrategy,
    'dnsServers': dnsServers,
    'dnsDirectServers': dnsDirectServers,
    'droppedEntryCount': droppedEntryCount,
    'rules': [for (final rule in rules) _specJson(rule)],
  };

  /// The profile as it is parked: the keys in a fixed order, so the same content
  /// always encodes to the same text, and `appRules` last when there are any
  /// waiting. The two resolver fields stay the JSON strings they are.
  String toCanonicalJson() => jsonEncode({
    ..._profileFields,
    if (appRules case final waiting?)
      'appRules': [for (final rule in waiting) _specJson(rule)],
  });

  /// What the user approves by tapping apply, and what an update is compared
  /// with: the digest of the profile, without the app list beside it.
  String get digest =>
      sha256.convert(utf8.encode(jsonEncode(_profileFields))).toString();

  /// The content [toCanonicalJson] wrote, or null for text that is not one.
  static RuleGroupContent? fromCanonicalJson(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic>) return null;
      final entries = decoded['rules'];
      final count = decoded['droppedEntryCount'];
      if (entries is! List || count is! int) return null;

      List<RuleSpec>? specsOf(List<dynamic> listed) {
        final specs = <RuleSpec>[];
        for (final entry in listed) {
          if (entry is! Map<String, dynamic>) return null;
          final kind = RuleKind.values.asNameMap()[entry['kind']];
          final outcome = RuleOutcome.values.asNameMap()[entry['outcome']];
          final value = entry['value'];
          if (kind == null ||
              outcome == null ||
              outcome == RuleOutcome.route ||
              value is! String) {
            return null;
          }
          specs.add(RuleSpec(kind: kind, value: value, outcome: outcome));
        }
        return specs;
      }

      final specs = specsOf(entries);
      if (specs == null) return null;
      final waiting = decoded['appRules'];
      if (waiting != null && waiting is! List) return null;
      final appSpecs = waiting == null ? null : specsOf(waiting as List);
      if (waiting != null && appSpecs == null) return null;

      String? optional(String key) {
        final value = decoded[key];
        if (value != null && value is! String) throw const FormatException();
        return value as String?;
      }

      return RuleGroupContent(
        rules: specs,
        name: optional('name'),
        geoipUrl: optional('geoipUrl'),
        geositeUrl: optional('geositeUrl'),
        domainStrategy: optional('domainStrategy'),
        dnsServers: optional('dnsServers'),
        dnsDirectServers: optional('dnsDirectServers'),
        droppedEntryCount: count,
        appRules: appSpecs,
      );
    } on FormatException {
      return null;
    }
  }
}
