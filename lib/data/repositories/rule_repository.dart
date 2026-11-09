// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals;

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../geo/geo_defaults.dart';
import '../geo/geo_rule_validation.dart';
import '../net/update_routes.dart' show UpdateOwner, updateOwnerOf;
import '../sources/routing_link_import.dart';
import '../sources/routing_profile.dart' show encodeRoutingProfile;
import '../sources/rule_content.dart';
import '../sources/rule_values.dart';
import 'repository_failure.dart';
import 'route_target.dart';
import 'store_failure.dart';

class RuleGroupWithRules {
  const RuleGroupWithRules({
    required this.group,
    required this.rules,
    this.providerName,
    this.subscriptionOrigin,
    this.targets = const {},
  });

  final RuleGroup group;
  final List<RoutingRule> rules;

  /// What each `route` rule of [rules] names, by rule id.
  final Map<int, RouteTarget> targets;
  final String? providerName;

  /// The address the provider's subscription is served from, which a provider's
  /// stored resolvers are held to when a session reads them. Null for the user's
  /// own group and for a provider with no subscription.
  final Uri? subscriptionOrigin;

  /// Null for the user's own group.
  String? get label => group.name ?? providerName;

  /// How many entries of the provider's profile the app leaves out: the parked
  /// profile's count while one waits for the user, else the applied one's.
  int get leftOutEntries {
    final parked = group.pendingProfile;
    if (parked == null) return group.droppedEntryCount;
    return RuleGroupContent.fromCanonicalJson(parked)?.droppedEntryCount ??
        group.droppedEntryCount;
  }
}

/// Where the rules made from a provider's app list start in the group's order,
/// past the profile's, whose own order starts at 0. It assumes a profile of
/// fewer than a million rules; the parser bounds no count, only the response
/// (`maximumPayloadBytes`), and a larger profile would interleave the two.
const _appListSortOffset = 1000000;

/// A group the user switched off takes no delivery: refusing it is not a
/// failure the user is told about.
enum ProviderGroupReplacement { replaced, refusedSwitchedOff }

class RuleRepository {
  RuleRepository(this._db);

  final AppDatabase _db;

  Stream<List<RuleGroupWithRules>> watchGroups() =>
      _joined().watch().map(_group).reportingReadFailures();

  Future<List<RuleGroupWithRules>> loadGroups() =>
      guardedRead(() async => _group(await _joined().get()));

  /// Whose servers may carry a download of what [groupId] names; null when no
  /// such group is stored, since there is then nothing to download.
  Future<UpdateOwner?> downloadOwnerOf(int groupId) => guardedRead(() async {
    final group =
        await (_db.select(_db.ruleGroups)
          ..where((g) => g.id.equals(groupId))).getSingleOrNull();
    return group == null ? null : updateOwnerOf(group.providerId);
  });

  Future<int> defaultGroupId() => guardedRead(
    () async =>
        (await (_db.select(_db.ruleGroups)
              ..where((g) => g.isDefault.equals(true))).getSingle())
            .id,
  );

  Future<Result<void, RepositoryFailure>> addRule({
    required int groupId,
    required RuleKind kind,
    required String value,
    required RuleOutcome outcome,
    RouteTarget? target,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final present = await _present(groupId);
      if (present case Err()) return present;

      final applicable = _applicable(kind, value, outcome, target);
      if (applicable case Err()) return applicable;

      final ruleId = await _db
          .into(_db.rules)
          .insert(
            RulesCompanion.insert(
              groupId: groupId,
              kind: kind,
              value: value.trim(),
              outcome: outcome,
              sortIndex: Value(await _nextIndex(groupId)),
            ),
          );
      await _writeTarget(ruleId, outcome, target);
      await recordGeoTagChecks(_db, groupId: groupId);
      return const Ok(null);
    }),
  );

  Future<Result<void, RepositoryFailure>> updateRule(
    int ruleId, {
    RuleKind? kind,
    String? value,
    RuleOutcome? outcome,
    RouteTarget? target,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final rule = await _findRule(ruleId);
      if (rule == null) return Err(RuleMissing(ruleId));

      final present = await _present(rule.groupId);
      if (present case Err()) return present;

      final finalOutcome = outcome ?? rule.outcome;
      final keptTarget =
          finalOutcome == RuleOutcome.route && target == null
              ? await _storedTarget(ruleId)
              : target;
      final applicable = _applicable(
        kind ?? rule.kind,
        value ?? rule.value,
        finalOutcome,
        keptTarget,
      );
      if (applicable case Err()) return applicable;

      await (_db.update(_db.rules)..where((r) => r.id.equals(ruleId))).write(
        RulesCompanion(
          kind: Value.absentIfNull(kind),
          value: Value.absentIfNull(value?.trim()),
          outcome: Value.absentIfNull(outcome),
        ),
      );
      if (outcome != null || target != null) {
        await _writeTarget(ruleId, finalOutcome, keptTarget);
      }
      await recordGeoTagChecks(_db, groupId: rule.groupId);
      return const Ok(null);
    }),
  );

  Future<Result<void, RepositoryFailure>> deleteRule(int ruleId) =>
      guardedWrite(
        () => _db.transaction<Result<void, RepositoryFailure>>(() async {
          final rule = await _findRule(ruleId);
          if (rule == null) return Err(RuleMissing(ruleId));

          final present = await _present(rule.groupId);
          if (present case Err()) return present;

          await (_db.delete(_db.rules)..where((r) => r.id.equals(ruleId))).go();
          return const Ok(null);
        }),
      );

  /// Every group answers to this one, a provider's included: the switch is how
  /// the user turns a delivered group off without losing what it holds.
  Future<Result<void, RepositoryFailure>> setGroupEnabled(
    int groupId,
    bool enabled,
  ) => guardedWrite(() async {
    if (await _findGroup(groupId) == null) {
      return Err(RuleGroupMissing(groupId));
    }

    await (_db.update(_db.ruleGroups)..where(
      (g) => g.id.equals(groupId),
    )).write(RuleGroupsCompanion(enabled: Value(enabled)));
    return const Ok(null);
  });

  /// Only a provider's group has a scope to widen: the user's own already act
  /// on every server. No response writes this; only the user does.
  Future<Result<void, RepositoryFailure>> setAppliesToAllServers(
    int groupId,
    bool everywhere,
  ) => guardedWrite(() async {
    final group = await _findGroup(groupId);
    if (group == null) return Err(RuleGroupMissing(groupId));
    if (group.providerId == null) {
      return const Err(RuleGroupAppliesEverywhere());
    }

    await (_db.update(_db.ruleGroups)..where(
      (g) => g.id.equals(groupId),
    )).write(RuleGroupsCompanion(appliesToAllServers: Value(everywhere)));
    return const Ok(null);
  });

  /// Numbers the groups in the order given, from zero; a group the list leaves
  /// out follows it in the order it had, and an id that names no group is
  /// ignored, so a list read before a group arrived cannot lose it.
  Future<Result<void, RepositoryFailure>> reorderGroups(List<int> ids) =>
      guardedWrite(
        () => _db.transaction<Result<void, RepositoryFailure>>(() async {
          final groups =
              await (_db.select(_db.ruleGroups)..orderBy([
                (g) => OrderingTerm.asc(g.position),
                (g) => OrderingTerm.asc(g.id),
              ])).get();
          final known = {for (final group in groups) group.id};
          final listed = [
            for (final id in ids)
              if (known.contains(id)) id,
          ];
          final rest = [
            for (final group in groups)
              if (!listed.contains(group.id)) group.id,
          ];
          for (final (place, id) in [...listed, ...rest].indexed) {
            await (_db.update(_db.ruleGroups)..where(
              (g) => g.id.equals(id),
            )).write(RuleGroupsCompanion(position: Value(place)));
          }
          return const Ok(null);
        }),
      );

  Future<Result<void, RepositoryFailure>> setGroupDnsServers(
    int groupId,
    String? json,
  ) => _writeGroupDns(groupId, RuleGroupsCompanion(dnsServers: Value(json)));

  Future<Result<void, RepositoryFailure>> setGroupDnsDirectServers(
    int groupId,
    String? json,
  ) => _writeGroupDns(
    groupId,
    RuleGroupsCompanion(dnsDirectServers: Value(json)),
  );

  Future<Result<void, RepositoryFailure>> setGroupDomainStrategy(
    int groupId,
    String? strategy,
  ) => _writeGroupDns(
    groupId,
    RuleGroupsCompanion(domainStrategy: Value(strategy)),
  );

  /// Records are the user's own and never come with a profile, so only the
  /// default group holds them.
  Future<Result<void, RepositoryFailure>> setGroupDnsHosts(
    int groupId,
    String? json,
  ) => guardedWrite(() async {
    final group = await _findGroup(groupId);
    if (group == null) return Err(RuleGroupMissing(groupId));
    if (!group.isDefault) return const Err(RecordsOnlyInDefaultGroup());

    await (_db.update(_db.ruleGroups)..where(
      (g) => g.id.equals(groupId),
    )).write(RuleGroupsCompanion(dnsHosts: Value(json)));
    return const Ok(null);
  });

  Future<Result<void, RepositoryFailure>> _writeGroupDns(
    int groupId,
    RuleGroupsCompanion values,
  ) => guardedWrite(() async {
    if (await _findGroup(groupId) == null) {
      return Err(RuleGroupMissing(groupId));
    }
    await (_db.update(_db.ruleGroups)
      ..where((g) => g.id.equals(groupId))).write(values);
    return const Ok(null);
  });

  /// Writes both values as given — required so a caller cannot clear one URL
  /// by accident while meaning to update the other.
  Future<Result<void, RepositoryFailure>> setUserGeoUrls({
    required String? geoipUrl,
    required String? geositeUrl,
  }) => guardedWrite(() async {
    if (!_isFetchableOrAbsent(geoipUrl) || !_isFetchableOrAbsent(geositeUrl)) {
      return const Err(UrlSchemeUnsupported());
    }

    return _db.transaction<Result<void, RepositoryFailure>>(() async {
      await (_db.update(_db.ruleGroups)
        ..where((g) => g.isDefault.equals(true))).write(
        RuleGroupsCompanion(
          geoipUrl: Value(geoipUrl),
          geositeUrl: Value(geositeUrl),
        ),
      );
      await recordGeoTagChecks(_db, groupId: await defaultGroupId());
      return const Ok(null);
    });
  });

  /// Replaces a group's rules of one [outcome] with the given ones, in order —
  /// the write the text view commits. Each rule is re-validated the way
  /// [addRule] validates one, so a malformed matcher or an `app`->`reject` takes
  /// the whole batch down rather than landing a broken set.
  Future<Result<void, RepositoryFailure>> replaceGroupRulesForOutcome(
    int groupId,
    RuleOutcome outcome,
    List<(RuleKind, String)> rules,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      if (await _findGroup(groupId) == null) {
        return Err(RuleGroupMissing(groupId));
      }

      for (final (kind, value) in rules) {
        final applicable = _applicable(kind, value, outcome, null);
        if (applicable case Err()) return applicable;
      }

      await (_db.delete(_db.rules)..where(
        (r) => r.groupId.equals(groupId) & r.outcome.equalsValue(outcome),
      )).go();

      final start = await _nextIndex(groupId);
      await _db.batch((batch) {
        batch.insertAll(_db.rules, [
          for (final (index, (kind, value)) in rules.indexed)
            RulesCompanion.insert(
              groupId: groupId,
              kind: kind,
              value: value.trim(),
              outcome: outcome,
              sortIndex: Value(start + index),
            ),
        ]);
      });
      await recordGeoTagChecks(_db, groupId: groupId);

      return const Ok(null);
    }),
  );

  /// Adds a rule group of the user's own with no rules, named [name]. Another
  /// group's name, or none, refuses it as for a group made from a link.
  Future<Result<int, RepositoryFailure>> createEmptyGroup(
    String name, {
    required String defaultGroupTitle,
  }) => createGroupFromRoutingLink(
    const RoutingLinkImport(rules: []),
    name,
    defaultGroupTitle: defaultGroupTitle,
  );

  /// The group as the routing profile document `routing.md` defines, the one a
  /// provider serves, so it comes back in by a link or a file.
  Future<Result<String, RepositoryFailure>> exportGroup(int groupId) =>
      guardedRead<Result<String, RepositoryFailure>>(() async {
        final entry =
            (await loadGroups())
                .where((entry) => entry.group.id == groupId)
                .firstOrNull;
        if (entry == null) return Err(RuleGroupMissing(groupId));
        final group = entry.group;
        return Ok(
          encodeRoutingProfile(
            RuleGroupContent(
              name: group.isDefault ? null : entry.label,
              geoipUrl: group.geoipUrl,
              geositeUrl: group.geositeUrl,
              domainStrategy: group.domainStrategy,
              dnsServers: group.dnsServers,
              dnsDirectServers: group.dnsDirectServers,
              rules: [
                for (final rule in entry.rules)
                  RuleSpec(
                    kind: rule.kind,
                    value: rule.value,
                    outcome: rule.outcome,
                  ),
              ],
            ),
            dnsHosts: group.isDefault ? group.dnsHosts : null,
          ),
        );
      });

  /// Adds a rule group of the user's own holding what a routing link's profile
  /// carries, named [name]. The link attaches to no subscription and writes
  /// nothing else: its resolvers and domain strategy ride on the new group.
  ///
  /// The import is judged again here, whatever produced it, since it waits in a
  /// drawer: a rule the core refuses, a geo address that is not https off the
  /// user's network, a resolver list that is not what [linkResolvers] keeps as
  /// written, and a domain strategy the engine does not list each refuse it
  /// whole. A name another group answers to, or an empty one, refuses it too;
  /// the default group answers to [defaultGroupTitle], the words it is drawn
  /// under, since it holds no name of its own.
  Future<Result<int, RepositoryFailure>> createGroupFromRoutingLink(
    RoutingLinkImport link,
    String name, {
    required String defaultGroupTitle,
  }) => guardedWrite(() async {
    if (_refusedImport(link) case final failure?) return Err(failure);

    return _db.transaction<Result<int, RepositoryFailure>>(() async {
      final named = await _freeName(
        name,
        exceptGroupId: null,
        defaultGroupTitle: defaultGroupTitle,
      );
      final String label;
      switch (named) {
        case Err(:final failure):
          return Err(failure);
        case Ok(:final value):
          label = value;
      }

      final strategy = link.domainStrategy?.trim().toLowerCase();
      final group = await _db
          .into(_db.ruleGroups)
          .insertReturning(
            RuleGroupsCompanion.insert(
              name: Value(label),
              position: Value(await _nextPosition()),
              geoipUrl: Value(link.geoipUrl),
              geositeUrl: Value(link.geositeUrl),
              domainStrategy: Value(strategy),
              dnsServers: Value(
                link.dnsServers.isEmpty ? null : jsonEncode(link.dnsServers),
              ),
              dnsDirectServers: Value(
                link.dnsDirectServers.isEmpty
                    ? null
                    : jsonEncode(link.dnsDirectServers),
              ),
            ),
          );
      await _db.batch((batch) {
        batch.insertAll(_db.rules, [
          for (final (index, rule) in link.rules.indexed)
            RulesCompanion.insert(
              groupId: group.id,
              kind: rule.kind,
              value: rule.value.trim(),
              outcome: rule.outcome,
              sortIndex: Value(index),
            ),
        ]);
      });
      await recordGeoTagChecks(_db, groupId: group.id);
      return Ok(group.id);
    });
  });

  RepositoryFailure? _refusedImport(RoutingLinkImport link) {
    for (final rule in link.rules) {
      final fault = ruleFault(rule.kind, rule.value, rule.outcome);
      if (_ruleFailure(fault, rule.value) case final failure?) return failure;
    }
    for (final (kind, url) in [
      (GeoAddressKind.geoip, link.geoipUrl),
      (GeoAddressKind.geosite, link.geositeUrl),
    ]) {
      if (url != null && !linkGeoAddressAllowed(url)) {
        return GeoAddressRefused(kind);
      }
    }
    for (final (role, resolvers) in [
      (ResolverRole.servers, link.dnsServers),
      (ResolverRole.directServers, link.dnsDirectServers),
    ]) {
      if (!_resolversKeptAsWritten(resolvers)) return ResolverListRefused(role);
    }
    final strategy = link.domainStrategy;
    if (strategy != null && !linkDomainStrategyAllowed(strategy)) {
      return const DomainStrategyRefused();
    }
    return null;
  }

  /// A list holds only what [linkResolvers] keeps as written: nothing local, no
  /// fragment, no repeat. An empty list is nothing set, which is allowed.
  bool _resolversKeptAsWritten(List<String> resolvers) {
    final (:kept, :refused, :altered) = linkResolvers(resolvers);
    return refused.isEmpty && altered.isEmpty && listEquals(kept, resolvers);
  }

  /// Renames a group of the user's own that was made from a link. The default
  /// group is labelled from i18n and a provider's by its own name, so neither
  /// takes one.
  Future<Result<void, RepositoryFailure>> renameGroup(
    int groupId,
    String name, {
    required String defaultGroupTitle,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final owned = await _ownedGroup(groupId);
      if (owned case Err()) return owned;

      final named = await _freeName(
        name,
        exceptGroupId: groupId,
        defaultGroupTitle: defaultGroupTitle,
      );
      final String label;
      switch (named) {
        case Err(:final failure):
          return Err(failure);
        case Ok(:final value):
          label = value;
      }

      await (_db.update(_db.ruleGroups)..where(
        (g) => g.id.equals(groupId),
      )).write(RuleGroupsCompanion(name: Value(label)));
      return const Ok(null);
    }),
  );

  /// Deletes a group of the user's own that was made from a link, its rules with
  /// it.
  Future<Result<void, RepositoryFailure>> deleteGroup(int groupId) =>
      guardedWrite(
        () => _db.transaction<Result<void, RepositoryFailure>>(() async {
          final owned = await _ownedGroup(groupId);
          if (owned case Err()) return owned;

          await (_db.delete(_db.ruleGroups)
            ..where((g) => g.id.equals(groupId))).go();
          return const Ok(null);
        }),
      );

  /// A group the user may rename and delete: their own, and not the default one.
  Future<Result<void, RepositoryFailure>> _ownedGroup(int groupId) async {
    final group = await _findGroup(groupId);
    if (group == null) return Err(RuleGroupMissing(groupId));
    if (group.providerId case final providerId?) {
      return Err(RuleGroupIsManaged(await _providerName(providerId)));
    }
    if (group.isDefault) return const Err(RuleGroupIsDefault());
    return const Ok(null);
  }

  /// [name] trimmed and clamped to the room a label has, if no group other than
  /// [exceptGroupId] answers to it, without regard to case. The default group
  /// answers to [defaultGroupTitle], so two cards never read the same.
  Future<Result<String, RepositoryFailure>> _freeName(
    String name, {
    required int? exceptGroupId,
    required String defaultGroupTitle,
  }) async {
    final clamped = clampedForDisplay(
      name.trim(),
      maximum: Providers.nameLimit,
    );
    if (clamped.isEmpty) return const Err(RuleGroupNameEmpty());

    final wanted = clamped.toLowerCase();
    for (final entry in _group(await _joined().get())) {
      if (entry.group.id == exceptGroupId) continue;
      final label = entry.group.isDefault ? defaultGroupTitle : entry.label;
      if (label?.trim().toLowerCase() == wanted) {
        return const Err(RuleGroupNameTaken());
      }
    }
    return Ok(clamped);
  }

  /// The rules and the metadata around them are replaced together, and the
  /// enabled switch is left alone because it is the user's rather than the
  /// provider's. The switch is read in the same transaction as the write, so a
  /// group switched off while its profile was being fetched still refuses it.
  /// What was parked for the user's tap is superseded, and the digest of what
  /// landed is kept to compare the next delivery with.
  Future<Result<ProviderGroupReplacement, RepositoryFailure>>
  replaceProviderGroup(
    int providerId,
    RuleGroupContent content,
  ) => guardedWrite(
    () => _db.transaction<Result<ProviderGroupReplacement, RepositoryFailure>>(
      () async {
        if (await _findProvider(providerId) == null) {
          return Err(ProviderMissing(providerId));
        }
        final existing = await _findProviderGroup(providerId);
        if (existing?.enabled == false) {
          return const Ok(ProviderGroupReplacement.refusedSwitchedOff);
        }
        if (_refusedContent(content) case final failure?) return Err(failure);

        await _writeContent(providerId, existing, content);
        return const Ok(ProviderGroupReplacement.replaced);
      },
    ),
  );

  /// Holds a profile that arrived over http until the user applies it; what is
  /// applied stays in force meanwhile. The group is made, empty, when the
  /// provider has none yet. A group switched off takes nothing.
  Future<Result<ProviderGroupReplacement, RepositoryFailure>>
  parkProviderProfile(int providerId, RuleGroupContent content) => guardedWrite(
    () => _db.transaction<Result<ProviderGroupReplacement, RepositoryFailure>>(
      () async {
        if (await _findProvider(providerId) == null) {
          return Err(ProviderMissing(providerId));
        }
        final existing = await _findProviderGroup(providerId);
        if (existing?.enabled == false) {
          return const Ok(ProviderGroupReplacement.refusedSwitchedOff);
        }
        if (_refusedContent(content) case final failure?) return Err(failure);

        // A list parked beside an earlier profile still waits for the tap.
        final waiting = _parkedContent(existing)?.appRules;
        await _writeParked(
          providerId,
          existing,
          waiting == null || content.appRules != null
              ? content
              : content.withAppRules(waiting),
        );
        return const Ok(ProviderGroupReplacement.replaced);
      },
    ),
  );

  /// Holds the rules a provider's per-app list made until the user applies
  /// them, in the same parked JSON as its profile; what is applied stays in
  /// force. Where no profile waits, the group's applied one is parked beside the
  /// list, so the tap changes only the list. A list the group already applies
  /// leaves nothing waiting, and an empty one is a removal that waits. A group
  /// switched off takes a list but not a removal of it, as
  /// [replaceProviderAppList] does.
  Future<Result<ProviderGroupReplacement, RepositoryFailure>>
  parkProviderAppList(
    int providerId,
    List<String> packages, {
    required RuleOutcome outcome,
  }) => guardedWrite(
    () => _db.transaction<Result<ProviderGroupReplacement, RepositoryFailure>>(
      () async {
        if (await _findProvider(providerId) == null) {
          return Err(ProviderMissing(providerId));
        }
        final existing = await _findProviderGroup(providerId);
        final listed = [
          for (final package in packages)
            RuleSpec(kind: RuleKind.app, value: package, outcome: outcome),
        ];
        if (existing?.enabled == false && listed.isNotEmpty) {
          return const Ok(ProviderGroupReplacement.refusedSwitchedOff);
        }

        final appliedList =
            existing == null
                ? const <RuleSpec>[]
                : await _appliedRules(existing.id, fromAppList: true);
        final parked = _parkedContent(existing);
        if (_sameRules(appliedList, listed)) {
          if (parked?.appRules != null) {
            await _writeParked(
              providerId,
              existing,
              parked!.withAppRules(null),
            );
          }
          return const Ok(ProviderGroupReplacement.replaced);
        }

        final profile =
            parked ??
            (existing == null
                ? const RuleGroupContent(rules: [])
                : await _appliedContent(existing));
        await _writeParked(providerId, existing, profile.withAppRules(listed));
        return const Ok(ProviderGroupReplacement.replaced);
      },
    ),
  );

  RuleGroupContent? _parkedContent(RuleGroup? group) {
    final parked = group?.pendingProfile;
    return parked == null ? null : RuleGroupContent.fromCanonicalJson(parked);
  }

  bool _sameRules(List<RuleSpec> a, List<RuleSpec> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].kind != b[i].kind ||
          a[i].value != b[i].value ||
          a[i].outcome != b[i].outcome) {
        return false;
      }
    }
    return true;
  }

  Future<List<RuleSpec>> _appliedRules(
    int groupId, {
    required bool fromAppList,
  }) async => [
    for (final rule
        in await (_db.select(_db.rules)
              ..where(
                (r) =>
                    r.groupId.equals(groupId) &
                    r.fromAppList.equals(fromAppList),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.sortIndex),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get())
      RuleSpec(kind: rule.kind, value: rule.value, outcome: rule.outcome),
  ];

  /// The profile a group applies now, as parked content.
  Future<RuleGroupContent> _appliedContent(RuleGroup group) async =>
      RuleGroupContent(
        rules: await _appliedRules(group.id, fromAppList: false),
        name: group.name,
        geoipUrl: group.geoipUrl,
        geositeUrl: group.geositeUrl,
        domainStrategy: group.domainStrategy,
        dnsServers: group.dnsServers,
        dnsDirectServers: group.dnsDirectServers,
        droppedEntryCount: group.droppedEntryCount,
      );

  /// Writes [content] as the group's parked profile, making the group, empty and
  /// at the end of the order, when the provider has none.
  Future<void> _writeParked(
    int providerId,
    RuleGroup? existing,
    RuleGroupContent content,
  ) async {
    final parked = Value(content.toCanonicalJson());
    if (existing == null) {
      await _db
          .into(_db.ruleGroups)
          .insert(
            RuleGroupsCompanion.insert(
              providerId: Value(providerId),
              position: Value(await _nextProviderGroupPosition()),
              pendingProfile: parked,
            ),
          );
    } else {
      await (_db.update(_db.ruleGroups)..where(
        (g) => g.id.equals(existing.id),
      )).write(RuleGroupsCompanion(pendingProfile: parked));
    }
  }

  /// The user's tap: writes exactly what was parked, as an https delivery
  /// would, and keeps its digest. Whether the group is switched on is not asked,
  /// since the tap is the user's own act.
  Future<Result<void, RepositoryFailure>> applyPendingProfile(int groupId) =>
      guardedWrite(
        () => _db.transaction<Result<void, RepositoryFailure>>(() async {
          final group = await _findGroup(groupId);
          final providerId = group?.providerId;
          final parked = group?.pendingProfile;
          if (group == null || providerId == null || parked == null) {
            return Err(RuleGroupMissing(groupId));
          }

          final content = RuleGroupContent.fromCanonicalJson(parked);
          if (content == null) {
            await (_db.update(_db.ruleGroups)..where(
              (g) => g.id.equals(groupId),
            )).write(const RuleGroupsCompanion(pendingProfile: Value(null)));
            return Err(RuleGroupMissing(groupId));
          }
          if (_refusedContent(content) case final failure?) {
            return Err(failure);
          }

          await _writeContent(providerId, group, content);
          return const Ok(null);
        }),
      );

  /// The digest of the profile last applied over https or by the tap.
  Future<String?> appliedProfileDigest(int providerId) => guardedRead(
    () async => (await _findProviderGroup(providerId))?.profileSha256,
  );

  /// The caller has already left out what the app will not apply, so a rule
  /// that is refused here is a caller's mistake and refuses the write whole,
  /// named by its entry; a geo address that fails is reported without the
  /// URL, which is key material and never rides on a failure.
  RepositoryFailure? _refusedContent(RuleGroupContent content) {
    for (final rule in [...content.rules, ...?content.appRules]) {
      if (_applicable(rule.kind, rule.value, rule.outcome, null) case Err()) {
        return RuleEntryInvalid(rule.value);
      }
    }
    for (final url in [content.geoipUrl, content.geositeUrl]) {
      if (!_isFetchableOrAbsent(url)) return const UrlSchemeUnsupported();
    }
    return null;
  }

  /// Writes [content] into the provider's group, made at the end of the order
  /// when there is none, and leaves the user's own columns — the switch, where
  /// the group applies — as they are. The rules an app list made stay unless
  /// [content] carries a list of its own.
  Future<void> _writeContent(
    int providerId,
    RuleGroup? existing,
    RuleGroupContent content,
  ) async {
    final values = RuleGroupsCompanion(
      providerId: Value(providerId),
      name: Value(_clampedName(content.name)),
      geoipUrl: Value(content.geoipUrl),
      geositeUrl: Value(content.geositeUrl),
      domainStrategy: Value(content.domainStrategy),
      dnsServers: Value(content.dnsServers),
      dnsDirectServers: Value(content.dnsDirectServers),
      droppedEntryCount: Value(content.droppedEntryCount),
      pendingProfile: const Value(null),
      profileSha256: Value(content.digest),
    );

    final int groupId;
    if (existing == null) {
      groupId =
          (await _db
              .into(_db.ruleGroups)
              .insertReturning(
                values.copyWith(
                  position: Value(await _nextProviderGroupPosition()),
                ),
              )).id;
    } else {
      groupId = existing.id;
      await (_db.update(_db.ruleGroups)
        ..where((g) => g.id.equals(groupId))).write(values);
      await (_db.delete(_db.rules)..where(
        (r) => r.groupId.equals(groupId) & r.fromAppList.equals(false),
      )).go();
    }

    await _db.batch((batch) {
      batch.insertAll(_db.rules, [
        for (final (index, rule) in content.rules.indexed)
          RulesCompanion.insert(
            groupId: groupId,
            kind: rule.kind,
            value: rule.value.trim(),
            outcome: rule.outcome,
            sortIndex: Value(index),
          ),
      ]);
    });
    if (content.appRules case final listed?) {
      await (_db.delete(_db.rules)..where(
        (r) => r.groupId.equals(groupId) & r.fromAppList.equals(true),
      )).go();
      await _insertAppRules(groupId, listed);
    }
    await recordGeoTagChecks(_db, groupId: groupId);
  }

  Future<void> _insertAppRules(int groupId, List<RuleSpec> listed) =>
      _db.batch((batch) {
        batch.insertAll(_db.rules, [
          for (final (index, rule) in listed.indexed)
            RulesCompanion.insert(
              groupId: groupId,
              kind: rule.kind,
              value: rule.value,
              outcome: rule.outcome,
              sortIndex: Value(_appListSortOffset + index),
              fromAppList: const Value(true),
            ),
        ]);
      });

  /// Every geo address still spoken for, so a caller can tell which downloads to
  /// keep.
  ///
  /// The built-in pair is always in it. They are what a connect resolves to when
  /// no included group names an address, and what the settings card offers to
  /// re-fetch for any group that names none — so they stay reachable however the
  /// groups are switched, and a sweep that dropped them would delete a file the
  /// next connect needs.
  Future<Set<String>> geoUrlsInUse() => guardedRead(() async {
    final groups = await _db.select(_db.ruleGroups).get();

    return {
      defaultGeoipUrl,
      defaultGeositeUrl,
      for (final group in groups)
        for (final url in [group.geoipUrl, group.geositeUrl])
          if (url?.trim() case final named? when named.isNotEmpty) named,
    };
  });

  /// Replaces only the rules an earlier list made; the profile's stay. An empty
  /// list removes them. A group the user switched off takes the removal and
  /// nothing else, which comes back as refused when there was a list to take,
  /// and a provider with no group gets one, enabled, when there is something to
  /// put in it.
  Future<Result<ProviderGroupReplacement, RepositoryFailure>>
  replaceProviderAppList(
    int providerId,
    List<String> packages, {
    required RuleOutcome outcome,
  }) => guardedWrite(
    () => _db.transaction<Result<ProviderGroupReplacement, RepositoryFailure>>(
      () async {
        if (await _findProvider(providerId) == null) {
          return Err(ProviderMissing(providerId));
        }
        var group = await _findProviderGroup(providerId);
        if (group != null) {
          await (_db.delete(_db.rules)..where(
            (r) => r.groupId.equals(group!.id) & r.fromAppList.equals(true),
          )).go();
        }
        if (packages.isEmpty) {
          return const Ok(ProviderGroupReplacement.replaced);
        }
        if (group?.enabled == false) {
          return const Ok(ProviderGroupReplacement.refusedSwitchedOff);
        }

        group ??= await _db
            .into(_db.ruleGroups)
            .insertReturning(
              RuleGroupsCompanion.insert(
                providerId: Value(providerId),
                position: Value(await _nextProviderGroupPosition()),
              ),
            );
        await _insertAppRules(group.id, [
          for (final package in packages)
            RuleSpec(kind: RuleKind.app, value: package, outcome: outcome),
        ]);
        return const Ok(ProviderGroupReplacement.replaced);
      },
    ),
  );

  /// A provider that never delivered has no group yet, and a first delivery
  /// lands enabled.
  Future<bool> providerGroupSwitchedOff(int providerId) => guardedRead(
    () async => (await _findProviderGroup(providerId))?.enabled == false,
  );

  /// Takes back everything a provider delivered — its rules and the geo, DNS and
  /// strategy that rode with them — and keeps the row.
  ///
  /// The row is what holds [RuleGroups.enabled], and that switch is the user's,
  /// as is where the group applies:
  /// deleting the row would drop their refusal, and the next delivery would
  /// insert a group enabled by default and quietly reinstate rules they had
  /// turned off.
  Future<Result<void, RepositoryFailure>> clearProviderGroup(int providerId) =>
      guardedWrite(() async {
        final group = await _findProviderGroup(providerId);
        if (group == null) return const Ok(null);

        await (_db.delete(_db.rules)
          ..where((r) => r.groupId.equals(group.id))).go();
        await (_db.update(_db.ruleGroups)
          ..where((g) => g.id.equals(group.id))).write(
          const RuleGroupsCompanion(
            name: Value(null),
            geoipUrl: Value(null),
            geositeUrl: Value(null),
            domainStrategy: Value(null),
            dnsServers: Value(null),
            dnsDirectServers: Value(null),
            dnsHosts: Value(null),
            droppedEntryCount: Value(0),
            pendingProfile: Value(null),
            profileSha256: Value(null),
          ),
        );
        return const Ok(null);
      });

  /// The groups come in the user's order, one list for the user's own and the
  /// providers'.
  JoinedSelectStatement<HasResultSet, dynamic> _joined() => _db
    .select(_db.ruleGroups)
    .join([
      leftOuterJoin(
        _db.providers,
        _db.providers.id.equalsExp(_db.ruleGroups.providerId),
      ),
      leftOuterJoin(
        _db.subscriptions,
        _db.subscriptions.providerId.equalsExp(_db.ruleGroups.providerId),
      ),
      leftOuterJoin(_db.rules, _db.rules.groupId.equalsExp(_db.ruleGroups.id)),
      leftOuterJoin(
        _db.ruleTargets,
        _db.ruleTargets.ruleId.equalsExp(_db.rules.id),
      ),
      leftOuterJoin(
        _db.ruleTargetHops,
        _db.ruleTargetHops.ruleId.equalsExp(_db.rules.id),
      ),
    ])..orderBy([
    OrderingTerm.asc(_db.ruleGroups.position),
    OrderingTerm.asc(_db.ruleGroups.id),
    OrderingTerm.asc(_db.rules.sortIndex),
    OrderingTerm.asc(_db.rules.id),
    OrderingTerm.asc(_db.ruleTargetHops.position),
  ]);

  List<RuleGroupWithRules> _group(List<TypedResult> rows) {
    final order = <int, RuleGroup>{};
    final names = <int, String?>{};
    final origins = <int, Uri?>{};
    final grouped = <int, List<RoutingRule>>{};
    final targetRows = <int, RuleTarget>{};
    final hopRows = <int, List<RuleTargetHop>>{};
    final listed = <int>{};

    for (final row in rows) {
      final group = row.readTable(_db.ruleGroups);
      order.putIfAbsent(group.id, () => group);
      names.putIfAbsent(
        group.id,
        () => row.readTableOrNull(_db.providers)?.name,
      );
      final subscriptionUrl = row.readTableOrNull(_db.subscriptions)?.url;
      if (subscriptionUrl != null) {
        origins.putIfAbsent(group.id, () => Uri.tryParse(subscriptionUrl));
      }
      final rule = row.readTableOrNull(_db.rules);
      final bucket = grouped.putIfAbsent(group.id, () => []);
      if (rule == null) continue;
      if (listed.add(rule.id)) bucket.add(rule);
      if (row.readTableOrNull(_db.ruleTargets) case final target?) {
        targetRows[rule.id] = target;
      }
      if (row.readTableOrNull(_db.ruleTargetHops) case final hop?) {
        hopRows.putIfAbsent(rule.id, () => []).add(hop);
      }
    }

    return [
      for (final entry in order.entries)
        RuleGroupWithRules(
          group: entry.value,
          providerName: names[entry.key],
          subscriptionOrigin: origins[entry.key],
          rules: grouped[entry.key] ?? const [],
          targets: {
            for (final rule in grouped[entry.key] ?? const <RoutingRule>[])
              if (targetRows[rule.id] case final row?)
                rule.id: _targetOf(row, hopRows[rule.id] ?? const []),
          },
        ),
    ];
  }

  /// A provider's rules are the user's to edit like any group's; the next
  /// update puts the provider's back.
  Future<Result<void, RepositoryFailure>> _present(int groupId) async {
    if (await _findGroup(groupId) == null) {
      return Err(RuleGroupMissing(groupId));
    }
    return const Ok(null);
  }

  Result<void, RepositoryFailure> _applicable(
    RuleKind kind,
    String value,
    RuleOutcome outcome,
    RouteTarget? target,
  ) {
    final fault = ruleFault(kind, value, outcome);
    if (_ruleFailure(fault, value) case final failure?) return Err(failure);
    if (outcome == RuleOutcome.route && !(target?.isWellFormed ?? false)) {
      return Err(RuleEntryInvalid(value));
    }
    return const Ok(null);
  }

  /// Replaces what the rule names with [target] when it routes, and leaves
  /// nothing behind when it does not.
  Future<void> _writeTarget(
    int ruleId,
    RuleOutcome outcome,
    RouteTarget? target,
  ) async {
    await (_db.delete(_db.ruleTargets)
      ..where((t) => t.ruleId.equals(ruleId))).go();
    await (_db.delete(_db.ruleTargetHops)
      ..where((t) => t.ruleId.equals(ruleId))).go();
    if (outcome != RuleOutcome.route || target == null) return;

    await _db
        .into(_db.ruleTargets)
        .insert(
          RuleTargetsCompanion.insert(
            ruleId: Value(ruleId),
            kind: target.kind,
            serverId: Value(target.serverId),
            providerId: Value(target.providerId),
            name: Value(target.name),
          ),
        );
    for (final (position, hop) in target.hops.indexed) {
      await _db
          .into(_db.ruleTargetHops)
          .insert(
            RuleTargetHopsCompanion.insert(
              ruleId: ruleId,
              position: position,
              serverId: Value(hop.serverId),
              label: Value(hop.label),
            ),
          );
    }
  }

  Future<RouteTarget?> _storedTarget(int ruleId) async {
    final row =
        await (_db.select(_db.ruleTargets)
          ..where((t) => t.ruleId.equals(ruleId))).getSingleOrNull();
    if (row == null) return null;
    final hops =
        await (_db.select(_db.ruleTargetHops)
              ..where((t) => t.ruleId.equals(ruleId))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    return _targetOf(row, hops);
  }

  RouteTarget _targetOf(RuleTarget row, List<RuleTargetHop> hops) => switch (row
      .kind) {
    RuleTargetKind.server => RouteTarget.server(
      serverId: row.serverId,
      name: row.name,
    ),
    RuleTargetKind.group => RouteTarget.group(
      providerId: row.providerId,
      name: row.name,
    ),
    RuleTargetKind.providerName => RouteTarget.providerName(
      providerId: row.providerId,
      name: row.name,
    ),
    RuleTargetKind.chain => RouteTarget.chain([
      for (final hop in hops)
        RouteHop(serverId: hop.serverId, label: hop.label),
    ]),
  };

  RepositoryFailure? _ruleFailure(
    RuleFault? fault,
    String value,
  ) => switch (fault) {
    null => null,
    RuleFault.empty => const RuleValueEmpty(),
    RuleFault.appCannotReject => const AppRuleCannotReject(),
    RuleFault.appCannotRoute || RuleFault.malformed => RuleEntryInvalid(value),
  };

  bool _isFetchableOrAbsent(String? url) => url == null || isFetchableUrl(url);

  /// A delivered group is labelled beside the provider that sent it, so it
  /// gets the room a provider's own name gets.
  String? _clampedName(String? name) =>
      name == null
          ? null
          : clampedForDisplay(name, maximum: Providers.nameLimit);

  /// Where a provider's new group goes: the end of the order, except that a
  /// default group left last stays last, which is the order Standard's choice
  /// of the user's rules over the providers' writes. It moves one place down to
  /// make room.
  Future<int> _nextProviderGroupPosition() async {
    final groups = await _db.select(_db.ruleGroups).get();
    final end = await _nextPosition();
    final last = groups.where((g) => g.position == end - 1).toList();
    // A default group alone is first, not left last.
    if (groups.length < 2 || last.length != 1 || !last.single.isDefault) {
      return end;
    }

    await (_db.update(_db.ruleGroups)..where(
      (g) => g.id.equals(last.single.id),
    )).write(RuleGroupsCompanion(position: Value(end)));
    return end - 1;
  }

  Future<int> _nextPosition() async {
    final groups = await _db.select(_db.ruleGroups).get();
    return groups.fold<int>(
          -1,
          (max, g) => g.position > max ? g.position : max,
        ) +
        1;
  }

  Future<int> _nextIndex(int groupId) async {
    final rules =
        await (_db.select(_db.rules)
          ..where((r) => r.groupId.equals(groupId))).get();
    return rules.fold<int>(
          -1,
          (max, r) => r.sortIndex > max ? r.sortIndex : max,
        ) +
        1;
  }

  Future<RuleGroup?> _findGroup(int id) =>
      (_db.select(_db.ruleGroups)
        ..where((g) => g.id.equals(id))).getSingleOrNull();

  Future<RuleGroup?> _findProviderGroup(int providerId) =>
      (_db.select(_db.ruleGroups)
        ..where((g) => g.providerId.equals(providerId))).getSingleOrNull();

  Future<RoutingRule?> _findRule(int id) =>
      (_db.select(_db.rules)..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<ConfigProvider?> _findProvider(int id) =>
      (_db.select(_db.providers)
        ..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<String> _providerName(int providerId) async =>
      (await (_db.select(_db.providers)
            ..where((p) => p.id.equals(providerId))).getSingle())
          .name;
}
