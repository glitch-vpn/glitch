// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../db/sql_chunks.dart';
import '../db/tables.dart';
import 'geo_defaults.dart' show builtInGeoFileAt;
import 'geo_wanted_tags.dart' show geoAddresses;

/// Whether a `geoip:`/`geosite:` rule names a tag its group's geo file carries.
///
/// A tag the file does not contain matches nothing at runtime, so the rule
/// silently does less than it reads — [tagMissing] is how the UI flags it.
/// [unknownNoInventory] is the calm state before the file has been read: a
/// source that has never been fetched must never show a red, so it is kept
/// distinct from [tagMissing]. [notHeld] is a tag the source lists whose records
/// the held file was cut without: it exists, and the next download brings it.
enum GeoRuleStatus { ok, unknownNoInventory, tagMissing, notHeld }

/// Validates the `geoip:`/`geosite:` rules of a group against the tag inventory
/// of each source, keyed by rule id. Non-geo rules are not this check's concern
/// and are absent from the result.
///
/// The null-versus-empty distinction is the crux. A null inventory means the
/// source has not been fetched — [GeoRuleStatus.unknownNoInventory], the guard
/// against a false red. An empty set means the file was read and carries the
/// tag nowhere, so it is [GeoRuleStatus.tagMissing]. Matching is
/// case-insensitive: `geoip` files store `RU`/`CN`, rules are lower-case.
///
/// The tags are what the source lists. [geoipHeldTags] and [geositeHeldTags] are
/// the ones the held file carries, null where the held file is the whole source;
/// a listed tag outside them is [GeoRuleStatus.notHeld].
Map<int, GeoRuleStatus> validateGeoRules(
  Iterable<RoutingRule> rules, {
  required Set<String>? geoipTags,
  required Set<String>? geositeTags,
  Set<String>? geoipHeldTags,
  Set<String>? geositeHeldTags,
}) {
  final geoip = geoipTags == null ? null : _lowerCased(geoipTags);
  final geosite = geositeTags == null ? null : _lowerCased(geositeTags);
  final geoipHeld = geoipHeldTags == null ? null : _lowerCased(geoipHeldTags);
  final geositeHeld =
      geositeHeldTags == null ? null : _lowerCased(geositeHeldTags);

  final result = <int, GeoRuleStatus>{};
  for (final rule in rules) {
    switch (rule.kind) {
      case RuleKind.geoip:
        result[rule.id] = _status(
          geoip,
          geoipHeld,
          geoRuleTag(rule.kind, rule.value),
        );
      case RuleKind.geosite:
        result[rule.id] = _status(
          geosite,
          geositeHeld,
          geoRuleTag(rule.kind, rule.value),
        );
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

/// Checks the `geoip:`/`geosite:` rules of the group [groupId] names, of every
/// group that reads [sourceUrl], or of every group when neither is given,
/// against the stored inventory of its sources, and records
/// each verdict on the rule (`Rules.geoTagPresent`). When [ruleId] is given,
/// only that rule is checked. The writes that change a
/// rule, a group's geo addresses or a source's inventory call this, so the
/// screen reads a verdict rather than working one out.
///
/// A source with no tag rows is not fetched yet, and its rules are recorded as
/// unknown rather than missing.
Future<void> recordGeoTagChecks(
  AppDatabase db, {
  int? groupId,
  String? sourceUrl,
  int? ruleId,
}) async {
  final groups = await db.select(db.ruleGroups).get();
  final addressOf = geoAddresses(groups);

  for (final group in groups) {
    if (groupId != null && group.id != groupId) continue;
    final geoipUrl = addressOf(group, RuleKind.geoip);
    final geositeUrl = addressOf(group, RuleKind.geosite);
    if (sourceUrl != null && sourceUrl != geoipUrl && sourceUrl != geositeUrl) {
      continue;
    }
    final rules =
        await (db.select(db.rules)..where((r) {
          if (ruleId != null) return r.id.equals(ruleId);
          return r.groupId.equals(group.id) &
              (r.kind.isInValues(const [RuleKind.geoip, RuleKind.geosite]) |
                  r.geoTagPresent.isNotNull());
        })).get();
    if (rules.isEmpty) continue;

    final wantedIp = <String>{};
    final wantedSite = <String>{};
    for (final rule in rules) {
      switch (rule.kind) {
        case RuleKind.geoip:
          wantedIp.add(geoRuleTag(rule.kind, rule.value));
        case RuleKind.geosite:
          wantedSite.add(geoRuleTag(rule.kind, rule.value));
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

    final geoip =
        wantedIp.isEmpty
            ? null
            : await _storedInventoryForTags(
              db,
              GeoTagKind.ip,
              geoipUrl,
              wantedIp,
            );
    final geosite =
        wantedSite.isEmpty
            ? null
            : await _storedInventoryForTags(
              db,
              GeoTagKind.site,
              geositeUrl,
              wantedSite,
            );
    final verdicts = validateGeoRules(
      rules,
      geoipTags: geoip?.listed,
      geositeTags: geosite?.listed,
      geoipHeldTags: geoip?.held,
      geositeHeldTags: geosite?.held,
    );

    final toTrue = <int>[];
    final toFalse = <int>[];
    final toNull = <int>[];
    for (final rule in rules) {
      final recorded = switch (verdicts[rule.id]) {
        GeoRuleStatus.ok => true,
        GeoRuleStatus.tagMissing => false,
        GeoRuleStatus.unknownNoInventory ||
        GeoRuleStatus.notHeld ||
        null => null,
      };
      if (recorded == rule.geoTagPresent) continue;
      switch (recorded) {
        case true:
          toTrue.add(rule.id);
        case false:
          toFalse.add(rule.id);
        case null:
          toNull.add(rule.id);
      }
    }

    for (final (value, ids) in [
      (true, toTrue),
      (false, toFalse),
      (null, toNull),
    ]) {
      for (final chunk in chunksOf(ids)) {
        await (db.update(db.rules)..where(
          (r) => r.id.isIn(chunk),
        )).write(RulesCompanion(geoTagPresent: Value(value)));
      }
    }
  }
}

/// The verdict recorded on a rule, or null for a rule the check does not
/// concern.
GeoRuleStatus? recordedGeoStatus(RoutingRule rule) => switch (rule.kind) {
  RuleKind.geoip || RuleKind.geosite => switch (rule.geoTagPresent) {
    true => GeoRuleStatus.ok,
    false => GeoRuleStatus.tagMissing,
    null => GeoRuleStatus.unknownNoInventory,
  },
  RuleKind.domain ||
  RuleKind.full ||
  RuleKind.keyword ||
  RuleKind.regexp ||
  RuleKind.app ||
  RuleKind.process ||
  RuleKind.ip => null,
};

/// The matching tags of [kind] stored for the source at [url] among
/// [wantedTags] (lower-cased), and the ones of them the held file carries, or
/// null when the source has no row or no tags yet — the distinction the unknown
/// state depends on. Nothing is waited for at the address of a file the app
/// carries: what neither the carried release nor the fetched one has is missing.
Future<({Set<String> listed, Set<String> held})?> _storedInventoryForTags(
  AppDatabase db,
  GeoTagKind kind,
  String url,
  Set<String> wantedTags,
) async {
  final carried = builtInGeoFileAt(url)?.codes.intersection(wantedTags);
  final source =
      await (db.select(db.geoSources)
        ..where((s) => s.url.equals(url))).getSingleOrNull();
  if (source == null) {
    return carried == null ? null : (listed: carried, held: carried);
  }

  final wantedList = wantedTags.toList();
  final listed = <String>{};
  final held = <String>{...?carried};
  for (final chunk in chunksOf(wantedList)) {
    final rows =
        await (db.select(db.geoTags)..where(
          (t) =>
              t.sourceId.equals(source.id) &
              t.kind.equalsValue(kind) &
              t.tag.lower().isIn(chunk),
        )).get();
    for (final row in rows) {
      listed.add(row.tag);
      if (row.held) held.add(row.tag);
    }
  }
  if (carried != null) return (listed: held, held: held);
  if (listed.isNotEmpty) return (listed: listed, held: held);

  final anyRow =
      await (db.selectOnly(db.geoTags)
            ..addColumns([const Constant(1)])
            ..where(
              db.geoTags.sourceId.equals(source.id) &
                  db.geoTags.kind.equalsValue(kind),
            )
            ..limit(1))
          .getSingleOrNull();
  if (anyRow == null) return null;
  return (listed: const <String>{}, held: const <String>{});
}

GeoRuleStatus _status(Set<String>? inventory, Set<String>? held, String tag) {
  if (inventory == null) return GeoRuleStatus.unknownNoInventory;
  if (!inventory.contains(tag)) return GeoRuleStatus.tagMissing;
  return held == null || held.contains(tag)
      ? GeoRuleStatus.ok
      : GeoRuleStatus.notHeld;
}

Set<String> _lowerCased(Set<String> tags) => {
  for (final tag in tags) tag.toLowerCase(),
};

/// What a `geoip:` or `geosite:` rule reads, lower-cased: the [geoRuleTag] with
/// the `@attribute` that narrows it.
String geoListTag(RuleKind kind, String value) {
  final tag = value.trim().toLowerCase();
  return kind == RuleKind.geoip && tag.startsWith('!') ? tag.substring(1) : tag;
}

/// The list a `geoip:` or `geosite:` rule tests, lower-cased: the one name the
/// slice is cut to, the file's tag set is checked against and the routing
/// screen marks. A `geoip:` loses its optional leading `!` (`geoip:!ru` still
/// names `ru`). A `geosite:` loses its `@attribute` (`geosite:cn@ads` is not a
/// list of its own); an interior `!` (`geolocation-!cn`) is part of the name.
String geoRuleTag(RuleKind kind, String value) {
  final tag = geoListTag(kind, value);
  return switch (kind) {
    RuleKind.geosite => tag.split('@').first,
    RuleKind.geoip ||
    RuleKind.domain ||
    RuleKind.full ||
    RuleKind.keyword ||
    RuleKind.regexp ||
    RuleKind.ip ||
    RuleKind.app ||
    RuleKind.process => tag,
  };
}
