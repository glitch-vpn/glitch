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
  void collect(
    RuleKind kind,
    String? Function(RuleGroup group) urlOf,
    String builtIn,
  ) {
    final shared = _sharedUrl(allGroups, urlOf) ?? builtIn;
    for (final entry in allGroups) {
      final tags = {
        for (final rule in entry.rules)
          if (rule.kind == kind && rule.value.trim().isNotEmpty)
            geoRuleTag(kind, rule.value),
      };
      if (tags.isEmpty) continue;
      wanted
          .putIfAbsent(_named(urlOf(entry.group)) ?? shared, () => {})
          .addAll(tags);
    }
  }

  collect(RuleKind.geoip, (group) => group.geoipUrl, defaultGeoipUrl);
  collect(RuleKind.geosite, (group) => group.geositeUrl, defaultGeositeUrl);
  return wanted;
}

/// The address the default group names, which a group naming none reads.
String? _sharedUrl(
  Iterable<RuleGroupWithRules> groups,
  String? Function(RuleGroup group) urlOf,
) {
  for (final entry in groups) {
    if (!entry.group.isDefault) continue;
    if (_named(urlOf(entry.group)) case final url?) return url;
  }
  return null;
}

String? _named(String? url) {
  final trimmed = url?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
