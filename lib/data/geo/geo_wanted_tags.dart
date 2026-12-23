// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/app_database.dart';
import '../db/tables.dart';
import '../repositories/rule_repository.dart';
import 'geo_defaults.dart';
import 'geo_rule_validation.dart' show geoRuleTag;

/// The codes the rules read from each geo address, lower-cased: the union over
/// every stored group, a switched-off one included, so switching a group on
/// finds its categories already held. A group naming no address reads the
/// default group's, else the built-in one, as a connect resolves it. An address
/// no rule reads from is absent.
Map<String, Set<String>> geoTagsWantedByUrl(
  Iterable<RuleGroupWithRules> allGroups,
) {
  final wanted = <String, Set<String>>{};
  final addressOf = geoAddresses(allGroups.map((entry) => entry.group));
  for (final kind in [RuleKind.geoip, RuleKind.geosite]) {
    for (final entry in allGroups) {
      final tags = {
        for (final rule in entry.rules)
          if (rule.kind == kind && rule.value.trim().isNotEmpty)
            geoRuleTag(kind, rule.value),
      };
      if (tags.isEmpty) continue;
      wanted.putIfAbsent(addressOf(entry.group, kind), () => {}).addAll(tags);
    }
  }
  return wanted;
}

/// The address a group's `geoip:` or `geosite:` rules read: its own, else the
/// [inheritedGeoAddress].
String Function(RuleGroup group, RuleKind kind) geoAddresses(
  Iterable<RuleGroup> allGroups,
) =>
    (group, kind) =>
        _named(_urlOf(group, kind)) ?? inheritedGeoAddress(allGroups, kind);

/// The address a group that names none reads: the one the default group of
/// [allGroups] names, else the built-in one.
String inheritedGeoAddress(Iterable<RuleGroup> allGroups, RuleKind kind) {
  final shared = allGroups.where((group) => group.isDefault).firstOrNull;
  return _named(shared == null ? null : _urlOf(shared, kind)) ??
      (kind == RuleKind.geoip ? defaultGeoipUrl : defaultGeositeUrl);
}

String? _urlOf(RuleGroup group, RuleKind kind) =>
    kind == RuleKind.geoip ? group.geoipUrl : group.geositeUrl;

String? _named(String? url) {
  final trimmed = url?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
