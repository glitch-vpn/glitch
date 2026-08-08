// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../sources/rule_values.dart';
import 'repository_failure.dart';
import 'store_failure.dart';
import 'untrusted_input.dart';

class RuleGroupWithRules {
  const RuleGroupWithRules({
    required this.group,
    required this.rules,
    this.providerName,
  });

  final RuleGroup group;
  final List<RoutingRule> rules;
  final String? providerName;
}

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

/// What a provider delivers with its rules. The three dns fields are JSON as it
/// sent them — reading them belongs to the routing layer, not to storage.
class RuleGroupContent {
  const RuleGroupContent({
    required this.rules,
    this.name,
    this.geoipUrl,
    this.geositeUrl,
    this.domainStrategy,
    this.dnsServers,
    this.dnsDirectServers,
    this.dnsHosts,
  });

  final List<RuleSpec> rules;
  final String? name;
  final String? geoipUrl;
  final String? geositeUrl;
  final String? domainStrategy;
  final String? dnsServers;
  final String? dnsDirectServers;
  final String? dnsHosts;
}

class RuleRepository {
  RuleRepository(this._db);

  final AppDatabase _db;

  Stream<List<RuleGroupWithRules>> watchGroups() =>
      _joined().watch().map(_group).reportingReadFailures();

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

    await (_db.update(_db.ruleGroups)
      ..where((g) => g.providerId.isNull())).write(
      RuleGroupsCompanion(
        geoipUrl: Value(geoipUrl),
        geositeUrl: Value(geositeUrl),
      ),
    );
    return const Ok(null);
  });

  /// The rules and the metadata around them are replaced together, and the
  /// enabled switch is left alone because it is the user's rather than the
  /// provider's.
  Future<Result<void, RepositoryFailure>> replaceProviderGroup(
    int providerId,
    RuleGroupContent content,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      if (await _findProvider(providerId) == null) {
        return Err(ProviderMissing(providerId));
      }

      // A delivered group is taken or refused whole, so every entry in it is
      // reported by which one the app would not apply rather than by why — the
      // addresses the provider named its own geo databases at included.
      for (final rule in content.rules) {
        if (_applicable(rule.kind, rule.value, rule.outcome) case Err()) {
          return Err(RuleEntryInvalid(rule.value));
        }
      }
      for (final url in [content.geoipUrl, content.geositeUrl]) {
        if (!_isFetchableOrAbsent(url)) return Err(RuleEntryInvalid(url!));
      }

      final values = RuleGroupsCompanion(
        providerId: Value(providerId),
        name: Value(_clampedName(content.name)),
        geoipUrl: Value(content.geoipUrl),
        geositeUrl: Value(content.geositeUrl),
        domainStrategy: Value(content.domainStrategy),
        dnsServers: Value(content.dnsServers),
        dnsDirectServers: Value(content.dnsDirectServers),
        dnsHosts: Value(content.dnsHosts),
      );

      final existing = await _findProviderGroup(providerId);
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

      return const Ok(null);
    }),
  );

  /// A group that is already gone is the state the caller asked for.
  Future<Result<void, RepositoryFailure>> removeProviderGroup(int providerId) =>
      guardedWrite(() async {
        await (_db.delete(_db.ruleGroups)
          ..where((g) => g.providerId.equals(providerId))).go();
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
    final grouped = <int, List<RoutingRule>>{};

    for (final row in rows) {
      final group = row.readTable(_db.ruleGroups);
      order.putIfAbsent(group.id, () => group);
      names.putIfAbsent(
        group.id,
        () => row.readTableOrNull(_db.providers)?.name,
      );
      final rule = row.readTableOrNull(_db.rules);
      final bucket = grouped.putIfAbsent(group.id, () => []);
      if (rule != null) bucket.add(rule);
    }

    return [
      for (final entry in order.entries)
        RuleGroupWithRules(
          group: entry.value,
          providerName: names[entry.key],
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
  ) {
    if (value.trim().isEmpty) return const Err(RuleValueEmpty());
    if (kind == RuleKind.app && outcome == RuleOutcome.reject) {
      return const Err(AppRuleCannotReject());
    }
    if (!isWellFormedMatcher(kind, value)) return Err(RuleEntryInvalid(value));
    return const Ok(null);
  }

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
