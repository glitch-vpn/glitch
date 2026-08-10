// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/app_database.dart';
import '../db/tables.dart';
import '../repositories/geo_repository.dart';
import '../repositories/rule_repository.dart';

/// Whether a `geoip:`/`geosite:` rule names a tag its group's geo file carries.
///
/// A tag the file does not contain matches nothing at runtime, so the rule
/// silently does less than it reads — [tagMissing] is how the UI flags it.
/// [unknownNoInventory] is the calm state before the file has been read: a
/// source that has never been fetched must never show a red, so it is kept
/// distinct from [tagMissing].
enum GeoRuleStatus { ok, unknownNoInventory, tagMissing }

/// Validates the `geoip:`/`geosite:` rules of a group against the tag inventory
/// of each source, keyed by rule id. Non-geo rules are not this check's concern
/// and are absent from the result.
///
/// The null-versus-empty distinction is the crux. A null inventory means the
/// source has not been fetched — [GeoRuleStatus.unknownNoInventory], the guard
/// against a false red. An empty set means the file was read and carries the
/// tag nowhere, so it is [GeoRuleStatus.tagMissing]. Matching is
/// case-insensitive: `geoip` files store `RU`/`CN`, rules are lower-case.
Map<int, GeoRuleStatus> validateGeoRules(
  Iterable<RoutingRule> rules, {
  required Set<String>? geoipTags,
  required Set<String>? geositeTags,
}) {
  final geoip = geoipTags == null ? null : _lowerCased(geoipTags);
  final geosite = geositeTags == null ? null : _lowerCased(geositeTags);

  final result = <int, GeoRuleStatus>{};
  for (final rule in rules) {
    switch (rule.kind) {
      case RuleKind.geoip:
        result[rule.id] = _status(geoip, _geoipTag(rule.value));
      case RuleKind.geosite:
        result[rule.id] = _status(geosite, _geositeTag(rule.value));
      case RuleKind.domain ||
          RuleKind.full ||
          RuleKind.keyword ||
          RuleKind.regexp ||
          RuleKind.app ||
          RuleKind.process ||
          RuleKind.ip:
        break;
    }
  }
  return result;
}

/// Resolves a geo source URL to the tags present for [kind], or null when that
/// source has not been fetched — no row, or a row without tags yet. Null is what
/// keeps [validateGeoRules] on its calm path; see [GeoRuleStatus].
typedef GeoInventoryReader =
    Future<Set<String>?> Function(GeoTagKind kind, String url);

/// Reads the inventories of a group's two geo sources and runs [validateGeoRules]
/// over its rules. The settings UI calls this; the pure function above stays
/// testable without a database. A group with no URL for a kind passes a null
/// inventory, so its rules of that kind read as unknown rather than missing.
Future<Map<int, GeoRuleStatus>> validateGroupGeoRules(
  RuleGroupWithRules group,
  GeoInventoryReader readInventory,
) async {
  final geoipUrl = group.group.geoipUrl;
  final geositeUrl = group.group.geositeUrl;
  return validateGeoRules(
    group.rules,
    geoipTags:
        geoipUrl == null ? null : await readInventory(GeoTagKind.ip, geoipUrl),
    geositeTags:
        geositeUrl == null
            ? null
            : await readInventory(GeoTagKind.site, geositeUrl),
  );
}

/// A [GeoInventoryReader] over the stored inventory: the source row is found by
/// URL and its tags of the requested kind returned, or null when the row is
/// absent or carries no tags yet — the distinction the calm state depends on.
GeoInventoryReader storedGeoInventory(GeoRepository geo) => (kind, url) async {
  final source = await geo.sourceByUrl(url);
  if (source == null) return null;
  final tags = await geo.tags(source.id);
  final present = {
    for (final tag in tags)
      if (tag.kind == kind) tag.tag,
  };
  return present.isEmpty ? null : present;
};

GeoRuleStatus _status(Set<String>? inventory, String tag) {
  if (inventory == null) return GeoRuleStatus.unknownNoInventory;
  return inventory.contains(tag) ? GeoRuleStatus.ok : GeoRuleStatus.tagMissing;
}

Set<String> _lowerCased(Set<String> tags) => {
  for (final tag in tags) tag.toLowerCase(),
};

/// The tag a `geoip:` rule tests, lower-cased and without the optional leading
/// `!` — the inverse (`geoip:!ru`) still names the `ru` list.
String _geoipTag(String value) {
  final tag = value.trim().toLowerCase();
  return tag.startsWith('!') ? tag.substring(1) : tag;
}

/// The base tag a `geosite:` rule tests, before any `@attribute`: the attribute
/// (`geosite:cn@ads`) is not a separate list, so the base tag is what must
/// exist. An interior `!` (`geolocation-!cn`) carries no `@` and is kept whole.
String _geositeTag(String value) => value.trim().toLowerCase().split('@').first;
