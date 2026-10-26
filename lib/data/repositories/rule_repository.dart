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
import '../sources/routing_merge_plan.dart';
import '../sources/rule_content.dart';
import '../sources/rule_values.dart';
import 'repository_failure.dart';
import 'store_failure.dart';

class RuleGroupWithRules {
  const RuleGroupWithRules({
    required this.group,
    required this.rules,
    this.providerName,
    this.subscriptionOrigin,
  });

  final RuleGroup group;
  final List<RoutingRule> rules;
  final String? providerName;

  /// The address the provider's subscription is served from, which a provider's
  /// stored resolvers are held to when a session reads them. Null for the user's
  /// own group and for a provider with no subscription.
  final Uri? subscriptionOrigin;

  /// Null for the user's own group.
  String? get label => group.name ?? providerName;
}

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

  Future<int> userGroupId() => guardedRead(
    () async =>
        (await (_db.select(_db.ruleGroups)
              ..where((g) => g.providerId.isNull())).getSingle())
            .id,
  );

  Future<Result<void, RepositoryFailure>> addRule({
    required int groupId,
    required RuleKind kind,
    required String value,
    required RuleOutcome outcome,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final editable = await _editable(groupId);
      if (editable case Err()) return editable;

      final applicable = _applicable(kind, value, outcome);
      if (applicable case Err()) return applicable;

      await _db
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
      await recordGeoTagChecks(_db, groupId: groupId);
      return const Ok(null);
    }),
  );

  Future<Result<void, RepositoryFailure>> updateRule(
    int ruleId, {
    RuleKind? kind,
    String? value,
    RuleOutcome? outcome,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final rule = await _findRule(ruleId);
      if (rule == null) return Err(RuleMissing(ruleId));

      final editable = await _editable(rule.groupId);
      if (editable case Err()) return editable;

      final applicable = _applicable(
        kind ?? rule.kind,
        value ?? rule.value,
        outcome ?? rule.outcome,
      );
      if (applicable case Err()) return applicable;

      await (_db.update(_db.rules)..where((r) => r.id.equals(ruleId))).write(
        RulesCompanion(
          kind: Value.absentIfNull(kind),
          value: Value.absentIfNull(value?.trim()),
          outcome: Value.absentIfNull(outcome),
        ),
      );
      await recordGeoTagChecks(_db, groupId: rule.groupId);
      return const Ok(null);
    }),
  );

  Future<Result<void, RepositoryFailure>> deleteRule(int ruleId) =>
      guardedWrite(
        () => _db.transaction<Result<void, RepositoryFailure>>(() async {
          final rule = await _findRule(ruleId);
          if (rule == null) return Err(RuleMissing(ruleId));

          final editable = await _editable(rule.groupId);
          if (editable case Err()) return editable;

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
        ..where((g) => g.providerId.isNull())).write(
        RuleGroupsCompanion(
          geoipUrl: Value(geoipUrl),
          geositeUrl: Value(geositeUrl),
        ),
      );
      await recordGeoTagChecks(_db, groupId: await userGroupId());
      return const Ok(null);
    });
  });

  /// Replaces the user group's rules of one [outcome] with the given ones, in
  /// order — the write the text view commits. Only the user's own group is
  /// touched: [_editable] refuses a provider group, so the read-only text view
  /// of a delivered group can never reach here. Each rule is re-validated the
  /// way [addRule] validates one, so a malformed matcher or an `app`→`reject`
  /// takes the whole batch down rather than landing a broken set.
  Future<Result<void, RepositoryFailure>> replaceUserRulesForOutcome(
    RuleOutcome outcome,
    List<(RuleKind, String)> rules,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final group =
          await (_db.select(_db.ruleGroups)
            ..where((g) => g.providerId.isNull())).getSingleOrNull();
      // The user group is seeded at first launch and never deleted, so this
      // guard is unreachable and the id 0 never surfaces.
      if (group == null) return const Err(RuleGroupMissing(0));

      final editable = await _editable(group.id);
      if (editable case Err()) return editable;

      for (final (kind, value) in rules) {
        final applicable = _applicable(kind, value, outcome);
        if (applicable case Err()) return applicable;
      }

      await (_db.delete(_db.rules)..where(
        (r) => r.groupId.equals(group.id) & r.outcome.equalsValue(outcome),
      )).go();

      final start = await _nextIndex(group.id);
      await _db.batch((batch) {
        batch.insertAll(_db.rules, [
          for (final (index, (kind, value)) in rules.indexed)
            RulesCompanion.insert(
              groupId: group.id,
              kind: kind,
              value: value.trim(),
              outcome: outcome,
              sortIndex: Value(start + index),
            ),
        ]);
      });
      await recordGeoTagChecks(_db, groupId: group.id);

      return const Ok(null);
    }),
  );

  /// Writes the link's side of exactly the [kept] rows, in one transaction: a
  /// rule is set to the link's outcome where the user's group holds the matcher
  /// and appended where it does not, a geo address replaces the group's, and a
  /// resolver list or the domain strategy replaces the user's setting, which is
  /// where DNS lives. A `same` row writes nothing, and a provider's group is
  /// never touched.
  ///
  /// The rows wait in a drawer, so each is judged again here, whatever the plan
  /// said, and compared with what its plan read of the user's side: a row whose
  /// user side has moved since refuses the whole write as [RoutingMergeStale].
  /// Nothing is written when any row fails, including a write the store refuses
  /// halfway.
  Future<Result<void, RepositoryFailure>> applyRoutingMerge(
    List<MergeRow> kept,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final group =
          await (_db.select(_db.ruleGroups)
            ..where((g) => g.providerId.isNull())).getSingleOrNull();
      if (group == null) return const Err(RuleGroupMissing(0));

      final rows = [
        for (final row in kept)
          if (row.status != MergeStatus.same) row,
      ];
      for (final row in rows) {
        if (_refusedMergeRow(row) case final failure?) return Err(failure);
      }

      final held =
          await (_db.select(_db.rules)
                ..where((r) => r.groupId.equals(group.id))
                ..orderBy([
                  (r) => OrderingTerm.asc(r.sortIndex),
                  (r) => OrderingTerm.asc(r.id),
                ]))
              .get();
      final heldByKey = <String, List<RoutingRule>>{};
      for (final rule in held) {
        heldByKey
            .putIfAbsent(matcherKey(rule.kind, rule.value), () => [])
            .add(rule);
      }
      final settings =
          await (_db.select(_db.appSettings)
            ..where((s) => s.id.equals(settingsRowId))).getSingle();

      for (final row in rows) {
        if (_userSideMoved(row, group, settings, heldByKey)) {
          return const Err(RoutingMergeStale());
        }
      }

      var nextIndex = await _nextIndex(group.id);
      var groupValues = const RuleGroupsCompanion();
      var settingsValues = const AppSettingsCompanion();
      var writesGroup = false;
      var writesSettings = false;

      for (final row in rows) {
        switch (row) {
          case RuleMergeRow(:final rule):
            final existing = heldByKey[matcherKey(rule.kind, rule.value)];
            if (existing == null) {
              await _db
                  .into(_db.rules)
                  .insert(
                    RulesCompanion.insert(
                      groupId: group.id,
                      kind: rule.kind,
                      value: rule.value.trim(),
                      outcome: rule.outcome,
                      sortIndex: Value(nextIndex++),
                    ),
                  );
            } else {
              final ids = [for (final r in existing) r.id];
              await (_db.update(_db.rules)..where(
                (r) => r.id.isIn(ids),
              )).write(RulesCompanion(outcome: Value(rule.outcome)));
            }
          case GeoAddressMergeRow(:final kind, :final url):
            writesGroup = true;
            groupValues = switch (kind) {
              GeoAddressKind.geoip => groupValues.copyWith(
                geoipUrl: Value(url.trim()),
              ),
              GeoAddressKind.geosite => groupValues.copyWith(
                geositeUrl: Value(url.trim()),
              ),
            };
          case ResolversMergeRow(:final role, :final resolvers):
            writesSettings = true;
            final encoded = Value(jsonEncode(resolvers));
            settingsValues = switch (role) {
              ResolverRole.servers => settingsValues.copyWith(
                dnsServers: encoded,
              ),
              ResolverRole.directServers => settingsValues.copyWith(
                dnsDirectServers: encoded,
              ),
            };
          case DomainStrategyMergeRow(:final strategy):
            writesSettings = true;
            settingsValues = settingsValues.copyWith(
              domainStrategy: Value(strategy.trim().toLowerCase()),
            );
        }
      }

      if (writesGroup) {
        await (_db.update(_db.ruleGroups)
          ..where((g) => g.id.equals(group.id))).write(groupValues);
      }
      if (writesSettings) {
        await (_db.update(_db.appSettings)
          ..where((s) => s.id.equals(settingsRowId))).write(settingsValues);
      }
      await recordGeoTagChecks(_db, groupId: group.id);
      return const Ok(null);
    }),
  );

  /// The checks the plan made, so a row that did not come from a plan, or one
  /// altered on the way, is refused by what it is rather than stored.
  RepositoryFailure? _refusedMergeRow(MergeRow row) => switch (row) {
    RuleMergeRow(:final rule) => _ruleFailure(
      ruleFault(rule.kind, rule.value, rule.outcome),
      rule.value,
    ),
    GeoAddressMergeRow(:final kind, :final url) =>
      linkGeoAddressAllowed(url) ? null : GeoAddressRefused(kind),
    ResolversMergeRow(:final role, :final resolvers) =>
      _resolversAsPlanned(resolvers) ? null : ResolverListRefused(role),
    DomainStrategyMergeRow(:final strategy) =>
      linkDomainStrategyAllowed(strategy)
          ? null
          : const DomainStrategyRefused(),
  };

  /// A list holds only what [linkResolvers] keeps as written: nothing local, no
  /// fragment, no repeat, and at least one entry.
  bool _resolversAsPlanned(List<String> resolvers) {
    final (:kept, :refused, :altered) = linkResolvers(resolvers);
    return kept.isNotEmpty &&
        refused.isEmpty &&
        altered.isEmpty &&
        listEquals(kept, resolvers);
  }

  bool _userSideMoved(
    MergeRow row,
    RuleGroup group,
    Settings settings,
    Map<String, List<RoutingRule>> heldByKey,
  ) => switch (row) {
    RuleMergeRow(:final rule, :final userOutcome) =>
      heldByKey[matcherKey(rule.kind, rule.value)]?.first.outcome !=
          userOutcome,
    GeoAddressMergeRow(:final kind, :final userUrl) =>
      storedGeoAddress(switch (kind) {
            GeoAddressKind.geoip => group.geoipUrl,
            GeoAddressKind.geosite => group.geositeUrl,
          }) !=
          userUrl,
    ResolversMergeRow(:final role, :final userResolvers) =>
      !listEquals(
        storedResolvers(switch (role) {
          ResolverRole.servers => settings.dnsServers,
          ResolverRole.directServers => settings.dnsDirectServers,
        }),
        userResolvers,
      ),
    DomainStrategyMergeRow(:final userStrategy) =>
      storedDomainStrategy(settings.domainStrategy) != userStrategy,
  };

  /// The rules and the metadata around them are replaced together, and the
  /// enabled switch is left alone because it is the user's rather than the
  /// provider's. The switch is read in the same transaction as the write, so a
  /// group switched off while its profile was being fetched still refuses it.
  Future<Result<ProviderGroupReplacement, RepositoryFailure>>
  replaceProviderGroup(
    int providerId,
    RuleGroupContent content,
  ) => guardedWrite(
    () => _db.transaction<
      Result<ProviderGroupReplacement, RepositoryFailure>
    >(() async {
      if (await _findProvider(providerId) == null) {
        return Err(ProviderMissing(providerId));
      }
      final existing = await _findProviderGroup(providerId);
      if (existing?.enabled == false) {
        return const Ok(ProviderGroupReplacement.refusedSwitchedOff);
      }

      // A delivered group is taken or refused whole. A refused rule is reported
      // by which entry the app would not apply; a geo address that fails is
      // reported without the URL, which is key material and never rides on a
      // failure.
      for (final rule in content.rules) {
        if (_applicable(rule.kind, rule.value, rule.outcome) case Err()) {
          return Err(RuleEntryInvalid(rule.value));
        }
      }
      for (final url in [content.geoipUrl, content.geositeUrl]) {
        if (!_isFetchableOrAbsent(url)) {
          return const Err(UrlSchemeUnsupported());
        }
      }

      final values = RuleGroupsCompanion(
        providerId: Value(providerId),
        name: Value(_clampedName(content.name)),
        geoipUrl: Value(content.geoipUrl),
        geositeUrl: Value(content.geositeUrl),
        domainStrategy: Value(content.domainStrategy),
        dnsServers: Value(content.dnsServers),
        dnsDirectServers: Value(content.dnsDirectServers),
      );

      final int groupId;
      if (existing == null) {
        groupId = (await _db.into(_db.ruleGroups).insertReturning(values)).id;
      } else {
        groupId = existing.id;
        await (_db.update(_db.ruleGroups)
          ..where((g) => g.id.equals(groupId))).write(values);
        await (_db.delete(_db.rules)
          ..where((r) => r.groupId.equals(groupId))).go();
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
      await recordGeoTagChecks(_db, groupId: groupId);

      return const Ok(ProviderGroupReplacement.replaced);
    }),
  );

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

  /// A provider that never delivered has no group yet, and a first delivery
  /// lands enabled.
  Future<bool> providerGroupSwitchedOff(int providerId) => guardedRead(
    () async => (await _findProviderGroup(providerId))?.enabled == false,
  );

  /// Takes back everything a provider delivered — its rules and the geo, DNS and
  /// strategy that rode with them — and keeps the row.
  ///
  /// The row is what holds [RuleGroups.enabled], and that switch is the user's:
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
          ),
        );
        return const Ok(null);
      });

  /// sqlite orders NULL first, which is what puts the user's own group ahead of
  /// the groups that came with a provider.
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
    ])..orderBy([
    OrderingTerm.asc(_db.ruleGroups.providerId),
    OrderingTerm.asc(_db.ruleGroups.id),
    OrderingTerm.asc(_db.rules.sortIndex),
    OrderingTerm.asc(_db.rules.id),
  ]);

  List<RuleGroupWithRules> _group(List<TypedResult> rows) {
    final order = <int, RuleGroup>{};
    final names = <int, String?>{};
    final origins = <int, Uri?>{};
    final grouped = <int, List<RoutingRule>>{};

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
      if (rule != null) bucket.add(rule);
    }

    return [
      for (final entry in order.entries)
        RuleGroupWithRules(
          group: entry.value,
          providerName: names[entry.key],
          subscriptionOrigin: origins[entry.key],
          rules: grouped[entry.key] ?? const [],
        ),
    ];
  }

  Future<Result<void, RepositoryFailure>> _editable(int groupId) async {
    final group = await _findGroup(groupId);
    if (group == null) return Err(RuleGroupMissing(groupId));
    if (group.providerId case final providerId?) {
      return Err(RuleGroupIsManaged(await _providerName(providerId)));
    }
    return const Ok(null);
  }

  Result<void, RepositoryFailure> _applicable(
    RuleKind kind,
    String value,
    RuleOutcome outcome,
  ) => switch (_ruleFailure(ruleFault(kind, value, outcome), value)) {
    final failure? => Err(failure),
    null => const Ok(null),
  };

  RepositoryFailure? _ruleFailure(RuleFault? fault, String value) =>
      switch (fault) {
        null => null,
        RuleFault.empty => const RuleValueEmpty(),
        RuleFault.appCannotReject => const AppRuleCannotReject(),
        RuleFault.malformed => RuleEntryInvalid(value),
      };

  bool _isFetchableOrAbsent(String? url) => url == null || isFetchableUrl(url);

  /// A delivered group is labelled beside the provider that sent it, so it
  /// gets the room a provider's own name gets.
  String? _clampedName(String? name) =>
      name == null
          ? null
          : clampedForDisplay(name, maximum: Providers.nameLimit);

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
