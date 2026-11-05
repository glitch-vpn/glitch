// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/tables.dart';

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

/// The two networks that hold every address, as a rule may name them.
const _wholeAddressSpace = {'0.0.0.0/0', '::/0'};

extension RuleSpecReach on RuleSpec {
  /// Whether the rule sends traffic outside the VPN: it goes direct, it names an
  /// app or a process (which the user cannot read the reach of), or its network
  /// is the whole address space. A user reads these before adding a profile
  /// that carries them.
  bool get bypassesVpn =>
      outcome == RuleOutcome.direct ||
      kind == RuleKind.app ||
      kind == RuleKind.process ||
      _wholeAddressSpace.contains(value.trim());
}

/// What a provider delivers with its rules. The two dns fields are JSON as it
/// sent them — reading them belongs to the routing layer, not to storage.
/// [droppedEntryCount] is how many entries of the profile the app left out.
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
  });

  final List<RuleSpec> rules;
  final String? name;
  final String? geoipUrl;
  final String? geositeUrl;
  final String? domainStrategy;
  final String? dnsServers;
  final String? dnsDirectServers;
  final int droppedEntryCount;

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
  );

  RuleGroupContent withDomainStrategy(String? strategy) => RuleGroupContent(
    rules: rules,
    name: name,
    geoipUrl: geoipUrl,
    geositeUrl: geositeUrl,
    domainStrategy: strategy,
    dnsServers: dnsServers,
    dnsDirectServers: dnsDirectServers,
    droppedEntryCount: droppedEntryCount,
  );

  /// Named rather than a `copyWith` because both replacements are meaningfully
  /// null — an emptied list means "fall back to the user's own" — which
  /// `copyWith` cannot say.
  RuleGroupContent withResolvers({
    required String? servers,
    required String? directServers,
  }) => RuleGroupContent(
    rules: rules,
    name: name,
    geoipUrl: geoipUrl,
    geositeUrl: geositeUrl,
    domainStrategy: domainStrategy,
    dnsServers: servers,
    dnsDirectServers: directServers,
    droppedEntryCount: droppedEntryCount,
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
  );
}
