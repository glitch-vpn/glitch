// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals;

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/sql_chunks.dart';
import '../db/tables.dart';
import '../geo/geo_defaults.dart';
import '../geo/geo_rule_validation.dart';
import '../net/update_routes.dart' show UpdateOwner, updateOwnerOf;
import '../sources/dns_editor_text.dart';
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
    this.serverGroupIds,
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

  /// The server groups a group of the user's own applies to, by provider id (the
  /// user's own servers are one). Null applies it to every server; an empty set
  /// applies it nowhere, and is never read as every server. Always null on a
  /// provider's group, which applies to its own provider only.
  final Set<int>? serverGroupIds;

  /// A group of the user's own whose set of server groups is empty.
  bool get appliesNowhere => serverGroupIds?.isEmpty ?? false;

  /// Null for the user's own group.
  String? get label => group.name ?? providerName;
}

/// A group's file, and how many of its rules go to a server and stay out of it.
/// The document is null when the rest is nothing to apply.
typedef ExportedGroup = ({String? document, int rulesToServers});

/// What a removed rule took with it: its row and the rows that say where it
/// routes, handed back so [RuleRepository.restoreRules] can put them in again.
class RemovedRule {
  const RemovedRule({
    required this.rule,
    required this.target,
    required this.hops,
  });

  final RoutingRule rule;
  final RuleTarget? target;
  final List<RuleTargetHop> hops;
}

/// Where the rules made from a provider's app list start in the group's order,
/// past the profile's, whose own order starts at 0. It assumes a profile of
/// fewer than a million rules; the parser bounds no count, only the response
/// (`maximumPayloadBytes`), and a larger profile would interleave the two.
const _appListSortOffset = 1000000;

class RuleRepository {
  RuleRepository(this._db);

  final AppDatabase _db;
  final Set<MultiStreamController<List<RuleGroupWithRules>>> _groupWatchers =
      {};
  final Set<MultiStreamController<List<RuleGroupWithRules>>>
  _missedWhilePaused = {};
  StreamSubscription<Set<TableUpdate>>? _groupUpdates;
  List<RuleGroupWithRules>? _latestGroups;
  var _loadingGroups = false;
  var _reloadGroupsPending = false;

  Stream<List<RuleGroupWithRules>> watchGroups() => Stream.multi((controller) {
    _groupWatchers.add(controller);
    if (_latestGroups case final current?) {
      if (controller.isPaused) {
        _missedWhilePaused.add(controller);
      } else {
        controller.add(current);
      }
    }
    if (_groupUpdates == null) {
      _startWatchingGroups();
    } else if (_latestGroups == null && !_loadingGroups) {
      // The last read failed, and nothing else reads before the next write.
      unawaited(_refreshWatchedGroups());
    }
    controller.onResume = () {
      if (_missedWhilePaused.remove(controller)) {
        if (_latestGroups case final current?) {
          controller.add(current);
        }
      }
    };
    controller.onCancel = () {
      _groupWatchers.remove(controller);
      _missedWhilePaused.remove(controller);
      if (_groupWatchers.isEmpty) {
        _stopWatchingGroups();
      }
    };
  });

  Future<List<RuleGroupWithRules>> loadGroups() => guardedRead(_loadGroups);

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

  Future<void> _markEdited(int groupId) async {
    await (_db.update(_db.ruleGroups)..where(
      (group) => group.id.equals(groupId) & group.providerId.isNotNull(),
    )).write(const RuleGroupsCompanion(providerContentEdited: Value(true)));
  }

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
      await _markEdited(groupId);
      await _writeTarget(ruleId, outcome, target);
      if (kind == RuleKind.geoip || kind == RuleKind.geosite) {
        await recordGeoTagChecks(_db, groupId: groupId, ruleId: ruleId);
      }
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
      await _markEdited(rule.groupId);
      final finalKind = kind ?? rule.kind;
      if (finalKind == RuleKind.geoip ||
          finalKind == RuleKind.geosite ||
          rule.geoTagPresent != null) {
        await recordGeoTagChecks(_db, groupId: rule.groupId, ruleId: ruleId);
      }
      return const Ok(null);
    }),
  );

  /// Hands the rows back so an undo can put them in again unchanged.
  Future<Result<RemovedRule, RepositoryFailure>> deleteRule(int ruleId) =>
      guardedWrite(
        () => _db.transaction<Result<RemovedRule, RepositoryFailure>>(() async {
          final rule = await _findRule(ruleId);
          if (rule == null) return Err(RuleMissing(ruleId));

          final present = await _present(rule.groupId);
          if (present case Err(:final failure)) return Err(failure);

          final target =
              await (_db.select(_db.ruleTargets)
                ..where((t) => t.ruleId.equals(ruleId))).getSingleOrNull();
          final hops =
              await (_db.select(_db.ruleTargetHops)
                    ..where((t) => t.ruleId.equals(ruleId))
                    ..orderBy([(t) => OrderingTerm.asc(t.position)]))
                  .get();
          await (_db.delete(_db.rules)..where((r) => r.id.equals(ruleId))).go();
          await _markEdited(rule.groupId);
          return Ok(RemovedRule(rule: rule, target: target, hops: hops));
        }),
      );

  /// Each rule goes back under its own id and sort index, so it lands where it
  /// was, with its target and every hop. A server or provider that went in the
  /// meantime leaves the target missing, as it would have had the rule stayed.
  /// All of them go back or none: a group dropped meanwhile refuses the lot.
  Future<Result<void, RepositoryFailure>> restoreRules(
    List<RemovedRule> removed,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final groupIds = {for (final entry in removed) entry.rule.groupId};
      for (final groupId in groupIds) {
        final present = await _present(groupId);
        if (present case Err()) return present;
      }

      for (final groupId in groupIds) {
        await _markEdited(groupId);
      }
      final serverIds = await _stored(_db.servers, _db.servers.id, {
        for (final entry in removed) ...[
          entry.target?.serverId,
          for (final hop in entry.hops) hop.serverId,
        ],
      });
      final providerIds = await _stored(_db.providers, _db.providers.id, {
        for (final entry in removed) entry.target?.providerId,
      });
      for (final entry in removed) {
        await _db.into(_db.rules).insert(entry.rule.toCompanion(false));
        if (entry.target case final target?) {
          await _db
              .into(_db.ruleTargets)
              .insert(
                target
                    .copyWith(
                      serverId: Value(
                        serverIds.contains(target.serverId)
                            ? target.serverId
                            : null,
                      ),
                      providerId: Value(
                        providerIds.contains(target.providerId)
                            ? target.providerId
                            : null,
                      ),
                    )
                    .toCompanion(false),
              );
        }
        for (final hop in entry.hops) {
          await _db
              .into(_db.ruleTargetHops)
              .insert(
                hop
                    .copyWith(
                      serverId: Value(
                        serverIds.contains(hop.serverId) ? hop.serverId : null,
                      ),
                    )
                    .toCompanion(false),
              );
        }
      }
      // A category can have left the held file while the rule was away.
      for (final groupId in groupIds) {
        await recordGeoTagChecks(_db, groupId: groupId);
      }
      return const Ok(null);
    }),
  );

  /// Which of [ids] still have a row, read by those ids alone: a store can hold
  /// thousands of servers.
  Future<Set<int>> _stored(
    TableInfo<Table, Object?> table,
    GeneratedColumn<int> id,
    Set<int?> ids,
  ) async {
    final rows =
        await (_db.selectOnly(table)
              ..addColumns([id])
              ..where(id.isIn(ids.nonNulls)))
            .get();
    return {for (final row in rows) row.read(id)!};
  }

  /// Every group answers to this one, a provider's included: the switch is how
  /// the user turns a delivered group off without losing what it holds.
  Future<Result<void, RepositoryFailure>> setGroupEnabled(
    int groupId,
    bool enabled,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      if (await _findGroup(groupId) == null) {
        return Err(RuleGroupMissing(groupId));
      }

      await (_db.update(_db.ruleGroups)..where(
        (g) => g.id.equals(groupId),
      )).write(RuleGroupsCompanion(enabled: Value(enabled)));
      // Every group: a category only this one reads leaves the held file while
      // it is off, and the default group's address is read by others while it is
      // on.
      await recordGeoTagChecks(_db);
      return const Ok(null);
    }),
  );

  /// Applies a group of the user's own, the default one included, to every
  /// server. A provider's group applies to its own provider only.
  Future<Result<void, RepositoryFailure>> setGroupAppliesToAllServers(
    int groupId,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final fixed = await _userOwnedScope(groupId);
      if (fixed case Err()) return fixed;

      await (_db.update(_db.ruleGroups)..where(
        (g) => g.id.equals(groupId),
      )).write(const RuleGroupsCompanion(scopedToServerGroups: Value(false)));
      await (_db.delete(_db.ruleGroupScopes)
        ..where((s) => s.groupId.equals(groupId))).go();
      return const Ok(null);
    }),
  );

  /// Applies a group of the user's own, the default one included, to the
  /// servers of exactly [providerIds]: the user's own servers and the providers
  /// are all providers. An empty set applies the group nowhere, never to every
  /// server, and a provider the set names that is gone refuses the write.
  Future<Result<void, RepositoryFailure>> setGroupAppliesToServerGroups(
    int groupId,
    Set<int> providerIds,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final fixed = await _userOwnedScope(groupId);
      if (fixed case Err()) return fixed;

      for (final providerId in providerIds) {
        if (await _findProvider(providerId) == null) {
          return Err(ProviderMissing(providerId));
        }
      }
      await (_db.update(_db.ruleGroups)..where(
        (g) => g.id.equals(groupId),
      )).write(const RuleGroupsCompanion(scopedToServerGroups: Value(true)));
      await (_db.delete(_db.ruleGroupScopes)
        ..where((s) => s.groupId.equals(groupId))).go();
      await _db.batch((batch) {
        batch.insertAll(_db.ruleGroupScopes, [
          for (final providerId in providerIds)
            RuleGroupScopesCompanion.insert(
              groupId: groupId,
              providerId: providerId,
            ),
        ]);
      });
      return const Ok(null);
    }),
  );

  /// Takes [providerId] out of the set the group applies to, or puts it in,
  /// against the set as stored, so two toggles made before the screen redrew
  /// both hold. A group that applies to every server has no set to change, and
  /// a provider that is gone refuses the write.
  Future<Result<void, RepositoryFailure>> toggleGroupServerGroup(
    int groupId,
    int providerId,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final fixed = await _userOwnedScope(groupId);
      if (fixed case Err()) return fixed;
      if (await _findProvider(providerId) == null) {
        return Err(ProviderMissing(providerId));
      }

      final group = (await _findGroup(groupId))!;
      if (!group.scopedToServerGroups) return const Ok(null);

      final scope = _db.ruleGroupScopes;
      final held =
          await (_db.select(scope)..where(
            (s) => s.groupId.equals(groupId) & s.providerId.equals(providerId),
          )).get();
      if (held.isEmpty) {
        await _db
            .into(scope)
            .insert(
              RuleGroupScopesCompanion.insert(
                groupId: groupId,
                providerId: providerId,
              ),
            );
      } else {
        await (_db.delete(scope)..where(
          (s) => s.groupId.equals(groupId) & s.providerId.equals(providerId),
        )).go();
      }
      return const Ok(null);
    }),
  );

  /// A group whose scope the user may choose: their own, not a provider's.
  Future<Result<void, RepositoryFailure>> _userOwnedScope(int groupId) async {
    final group = await _findGroup(groupId);
    if (group == null) return Err(RuleGroupMissing(groupId));
    if (group.providerId != null) return const Err(RuleGroupScopeFixed());
    return const Ok(null);
  }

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

  /// In Advanced a server typed into the default group is the choice Standard
  /// shows too, and is stored as that with it.
  Future<Result<void, RepositoryFailure>> setGroupDnsServers(
    int groupId,
    String? json,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final written = await _writeGroupDns(
        groupId,
        RuleGroupsCompanion(dnsServers: Value(json)),
      );
      if (written is Err) return written;

      if ((await _findGroup(groupId))!.isDefault) {
        await (_db.update(_db.appSettings)
          ..where((s) => s.desktopAdvanced.equals(true))).write(
          AppSettingsCompanion(
            standardDns: Value(standardDnsOf(dnsResolvers(json))),
          ),
        );
      }
      return const Ok(null);
    }),
  );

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

  /// Records are the user's own and never come with a provider's profile, so a
  /// provider's group holds none.
  Future<Result<void, RepositoryFailure>> setGroupDnsHosts(
    int groupId,
    String? json,
  ) => guardedWrite(() async {
    final group = await _findGroup(groupId);
    if (group == null) return Err(RuleGroupMissing(groupId));
    if (group.providerId != null) {
      return const Err(RecordsNotInProviderGroup());
    }

    await (_db.update(_db.ruleGroups)..where(
      (g) => g.id.equals(groupId),
    )).write(RuleGroupsCompanion(dnsHosts: Value(json)));
    return const Ok(null);
  });

  Future<Result<void, RepositoryFailure>> _writeGroupDns(
    int groupId,
    RuleGroupsCompanion values,
  ) => guardedWrite(() async {
    final group = await _findGroup(groupId);
    if (group == null) return Err(RuleGroupMissing(groupId));
    await (_db.update(_db.ruleGroups)
      ..where((g) => g.id.equals(groupId))).write(
      group.providerId == null
          ? values
          : values.copyWith(providerContentEdited: const Value(true)),
    );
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
      // Every group: one that names no address reads the default group's.
      await recordGeoTagChecks(_db);
      return const Ok(null);
    });
  });

  /// Replaces the rules a group's text view shows with [rules], in the order
  /// written — the write the text view commits. A rule that routes to a target
  /// has no line of text, so it is never read here and keeps its place.
  ///
  /// A line that matches a rule already there, in the same relative order,
  /// leaves that rule where it stands; a line with no match is a new rule set
  /// before the next rule that stays, and a rule with no line goes. So an edit
  /// moves only what changed. Each line is re-validated the way [addRule]
  /// validates one, so a malformed matcher or an `app`->`reject` takes the whole
  /// batch down rather than landing a broken set.
  Future<Result<void, RepositoryFailure>> replaceGroupRules(
    int groupId,
    List<RuleSpec> rules,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      if (await _findGroup(groupId) == null) {
        return Err(RuleGroupMissing(groupId));
      }

      for (final rule in rules) {
        final applicable = _applicable(
          rule.kind,
          rule.value,
          rule.outcome,
          null,
        );
        if (applicable case Err()) return applicable;
      }

      final stored =
          await (_db.select(_db.rules)
                ..where((r) => r.groupId.equals(groupId))
                ..orderBy([
                  (r) => OrderingTerm.asc(r.sortIndex),
                  (r) => OrderingTerm.asc(r.id),
                ]))
              .get();
      final lined = [
        for (final rule in stored)
          if (rule.outcome != RuleOutcome.route) rule,
      ];
      final kept = _longestCommonRun(
        [for (final rule in lined) (rule.outcome, rule.kind, rule.value)],
        [
          for (final rule in rules)
            (rule.outcome, rule.kind, rule.value.trim()),
        ],
      );
      final keptByStored = {
        for (final (storedAt, lineAt) in kept) lined[storedAt].id: lineAt,
      };

      final deletedIds = [
        for (final rule in lined)
          if (!keptByStored.containsKey(rule.id)) rule.id,
      ];
      for (final chunk in chunksOf(deletedIds)) {
        await (_db.delete(_db.rules)..where((r) => r.id.isIn(chunk))).go();
      }

      // The rules in their new order: a stored id, or a line still to insert.
      final order = <Object>[];
      var nextLine = 0;
      for (final rule in stored) {
        if (rule.outcome == RuleOutcome.route) {
          order.add(rule.id);
          continue;
        }
        final lineAt = keptByStored[rule.id];
        if (lineAt == null) continue;
        while (nextLine < lineAt) {
          order.add(rules[nextLine++]);
        }
        order.add(rule.id);
        nextLine = lineAt + 1;
      }
      while (nextLine < rules.length) {
        order.add(rules[nextLine++]);
      }

      final storedSortIndex = {
        for (final rule in stored) rule.id: rule.sortIndex,
      };
      final updates = <(int, int)>[];
      final inserts = <RulesCompanion>[];
      for (final (index, entry) in order.indexed) {
        if (entry is int) {
          if (storedSortIndex[entry] != index) {
            updates.add((entry, index));
          }
        } else if (entry is RuleSpec) {
          inserts.add(
            RulesCompanion.insert(
              groupId: groupId,
              kind: entry.kind,
              value: entry.value.trim(),
              outcome: entry.outcome,
              sortIndex: Value(index),
            ),
          );
        }
      }
      if (updates.isNotEmpty || inserts.isNotEmpty) {
        await _db.batch((batch) {
          for (final (id, sortIndex) in updates) {
            batch.update(
              _db.rules,
              RulesCompanion(sortIndex: Value(sortIndex)),
              where: (r) => r.id.equals(id),
            );
          }
          if (inserts.isNotEmpty) {
            batch.insertAll(_db.rules, inserts);
          }
        });
      }
      if (deletedIds.isNotEmpty || updates.isNotEmpty || inserts.isNotEmpty) {
        await _markEdited(groupId);
      }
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

  /// Adds a rule group of the user's own named [name], holding a copy of the
  /// rules of [sourceGroupId] as they are now, route targets included. The
  /// rules are the user's from then on: the copy takes none of the source's
  /// geo addresses, resolvers or strategy, applies to every server, and does
  /// not follow the source's later updates. An `app:` rule is a rule like any
  /// other here, so a provider's app list comes with it, as ordinary rules.
  Future<Result<int, RepositoryFailure>> createGroupCopyingRules({
    required int sourceGroupId,
    required String name,
    required String defaultGroupTitle,
  }) => guardedWrite(
    () => _db.transaction<Result<int, RepositoryFailure>>(() async {
      if (await _findGroup(sourceGroupId) == null) {
        return Err(RuleGroupMissing(sourceGroupId));
      }
      final created = await createEmptyGroup(
        name,
        defaultGroupTitle: defaultGroupTitle,
      );
      final int groupId;
      switch (created) {
        case Err(:final failure):
          return Err(failure);
        case Ok(:final value):
          groupId = value;
      }

      final source =
          await (_db.select(_db.rules)
                ..where((r) => r.groupId.equals(sourceGroupId))
                ..orderBy([
                  (r) => OrderingTerm.asc(r.sortIndex),
                  (r) => OrderingTerm.asc(r.id),
                ]))
              .get();
      for (final (index, rule) in source.indexed) {
        final copy = await _db
            .into(_db.rules)
            .insertReturning(
              RulesCompanion.insert(
                groupId: groupId,
                kind: rule.kind,
                value: rule.value,
                outcome: rule.outcome,
                sortIndex: Value(index),
              ),
            );
        await _writeTarget(copy.id, rule.outcome, await _storedTarget(rule.id));
      }
      await recordGeoTagChecks(_db, groupId: groupId);
      return Ok(groupId);
    }),
  );

  /// A session asks a provider's resolver without its `#…`, which would hold in
  /// the group of the user's own that the file makes.
  String? _exportedResolvers(String? stored, {required bool isProviders}) {
    final resolvers = [
      for (final resolver in dnsResolvers(stored))
        if (isProviders) resolver.split('#').first.trim() else resolver,
    ];
    return resolvers.isEmpty ? null : jsonEncode(resolvers);
  }

  /// The group as the routing profile document `routing.md` defines, the one a
  /// provider serves, with its switch and where it applies, so it comes back in
  /// by a file. The rules to a server stay out and are counted: another device's
  /// server of the same name may be somebody else's.
  Future<Result<ExportedGroup, RepositoryFailure>> exportGroup(
    int groupId,
  ) => guardedRead<Result<ExportedGroup, RepositoryFailure>>(() async {
    final entry =
        (await loadGroups())
            .where((entry) => entry.group.id == groupId)
            .firstOrNull;
    if (entry == null) return Err(RuleGroupMissing(groupId));
    final group = entry.group;
    final isProviders = group.providerId != null;
    // An app goes by its first rule, whose place among the outcomes the
    // document does not keep.
    final apps = <String>{};
    final content = RuleGroupContent(
      name: group.isDefault ? null : entry.label,
      geoipUrl: group.geoipUrl,
      geositeUrl: group.geositeUrl,
      domainStrategy: group.domainStrategy,
      dnsServers: _exportedResolvers(
        group.dnsServers,
        isProviders: isProviders,
      ),
      dnsDirectServers: _exportedResolvers(
        group.dnsDirectServers,
        isProviders: isProviders,
      ),
      rules: [
        for (final rule in entry.rules)
          if (rule.outcome != RuleOutcome.route &&
              (rule.kind != RuleKind.app || apps.add(rule.value.trim())))
            RuleSpec(kind: rule.kind, value: rule.value, outcome: rule.outcome),
      ],
    );
    final records = isProviders ? null : group.dnsHosts;
    final holdsNothing =
        content.isEmpty &&
        (records == null || records == '{}') &&
        group.geoipUrl == null &&
        group.geositeUrl == null;
    return Ok((
      document:
          holdsNothing
              ? null
              : encodeRoutingProfile(
                content,
                dnsHosts: records,
                enabled: group.enabled,
                appliesTo:
                    isProviders
                        ? [entry.providerName ?? '']
                        : await _providerNames(entry.serverGroupIds),
              ),
      rulesToServers:
          entry.rules.where((rule) => rule.outcome == RuleOutcome.route).length,
    ));
  });

  Future<List<String>?> _providerNames(Set<int>? ids) async {
    if (ids == null) return null;
    final named =
        await (_db.select(_db.providers)
          ..where((provider) => provider.id.isIn(ids))).get();
    return [for (final provider in named) provider.name];
  }

  /// Adds a rule group of the user's own holding what a routing link's profile
  /// or a file carries, named [name]. It attaches to no subscription and writes
  /// nothing else: its resolvers, records and domain strategy ride on the new
  /// group, which goes last. [serverGroupIds] are the providers whose servers it
  /// applies to, null for every server.
  ///
  /// The import is judged again here, whatever produced it, since it waits in a
  /// drawer: a rule the core refuses, a geo address, a resolver or a DNS record
  /// that its source may not name ([importedGeoAddressAllowed],
  /// [importedResolvers]), and a domain strategy the engine does not list each
  /// refuse it whole. A name another group answers to, or an empty one, refuses
  /// it too; the default group answers to [defaultGroupTitle], the words it is
  /// drawn under, since it holds no name of its own.
  Future<Result<int, RepositoryFailure>> createGroupFromRoutingLink(
    RoutingLinkImport link,
    String name, {
    required String defaultGroupTitle,
    Set<int>? serverGroupIds,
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
              enabled: Value(link.enabled),
              scopedToServerGroups: Value(serverGroupIds != null),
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
              dnsHosts: Value(
                link.dnsRecords.isEmpty ? null : jsonEncode(link.dnsRecords),
              ),
            ),
          );
      await _db.batch((batch) {
        batch.insertAll(_db.ruleGroupScopes, [
          for (final providerId in serverGroupIds ?? const <int>{})
            RuleGroupScopesCompanion.insert(
              groupId: group.id,
              providerId: providerId,
            ),
        ]);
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
      if (url != null &&
          !importedGeoAddressAllowed(url, fromFile: link.fromFile)) {
        return GeoAddressRefused(kind);
      }
    }
    for (final (role, resolvers) in [
      (ResolverRole.servers, link.dnsServers),
      (ResolverRole.directServers, link.dnsDirectServers),
    ]) {
      if (!_resolversKeptAsWritten(resolvers, fromFile: link.fromFile)) {
        return ResolverListRefused(role);
      }
    }
    for (final MapEntry(key: name, value: addresses)
        in link.dnsRecords.entries) {
      if (!link.fromFile || !fileRecordAllowed(name, addresses)) {
        return RuleEntryInvalid(name);
      }
    }
    final strategy = link.domainStrategy;
    if (strategy != null && !linkDomainStrategyAllowed(strategy)) {
      return const DomainStrategyRefused();
    }
    return null;
  }

  /// A list holds only what [importedResolvers] keeps as written: no repeat, and
  /// from a link nothing local and no fragment. An empty list is nothing set,
  /// which is allowed.
  bool _resolversKeptAsWritten(
    List<String> resolvers, {
    required bool fromFile,
  }) {
    final (:kept, :refused, :altered) = importedResolvers(
      resolvers,
      fromFile: fromFile,
    );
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
    for (final row in await _groupHeaderQuery().get()) {
      final group = row.readTable(_db.ruleGroups);
      if (group.id == exceptGroupId) continue;
      final label =
          group.isDefault
              ? defaultGroupTitle
              : group.name ?? row.readTableOrNull(_db.providers)?.name;
      if (label?.trim().toLowerCase() == wanted) {
        return const Err(RuleGroupNameTaken());
      }
    }
    return Ok(clamped);
  }

  /// The rules and the metadata around them are replaced together, and the
  /// enabled switch is left alone because it is the user's rather than the
  /// provider's: a group switched off takes the new profile and stays off.
  Future<Result<void, RepositoryFailure>> replaceProviderGroup(
    int providerId,
    RuleGroupContent content,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      if (await _findProvider(providerId) == null) {
        return Err(ProviderMissing(providerId));
      }
      final existing = await _findProviderGroup(providerId);
      if (_refusedContent(providerId, content) case final failure?) {
        return Err(failure);
      }

      await _writeContent(providerId, existing, content);
      return const Ok(null);
    }),
  );

  /// The caller has already left out what the app will not apply, so a rule
  /// that is refused here is a caller's mistake and refuses the write whole,
  /// named by its entry; a geo address that fails is reported without the
  /// URL, which is key material and never rides on a failure.
  RepositoryFailure? _refusedContent(int providerId, RuleGroupContent content) {
    for (final rule in content.rules) {
      final target = _deliveredTarget(providerId, rule);
      if (_applicable(rule.kind, rule.value, rule.outcome, target) case Err()) {
        return RuleEntryInvalid(rule.value);
      }
    }
    for (final url in [content.geoipUrl, content.geositeUrl]) {
      if (!_isFetchableOrAbsent(url)) return const UrlSchemeUnsupported();
    }
    return null;
  }

  /// What a delivered rule routes to, always among the servers of the provider
  /// that sent it; null when it names nothing.
  RouteTarget? _deliveredTarget(int providerId, RuleSpec rule) => switch (rule
      .routeNames) {
    [] => null,
    [final name] => RouteTarget.providerName(
      providerId: providerId,
      name: name,
    ),
    final names => RouteTarget.namedChain(providerId: providerId, names: names),
  };

  /// Writes [content] into the provider's group, made at the end of the order
  /// when there is none, and leaves the user's own columns — the switch, where
  /// the group applies — as they are. The rules an app list made stay.
  Future<void> _writeContent(
    int providerId,
    RuleGroup? existing,
    RuleGroupContent content,
  ) async {
    final values = RuleGroupsCompanion(
      providerId: Value(providerId),
      deliveredByCurrentAddress: const Value(true),
      providerContentEdited: const Value(false),
      name: Value(_clampedName(content.name)),
      geoipUrl: Value(content.geoipUrl),
      geositeUrl: Value(content.geositeUrl),
      domainStrategy: Value(content.domainStrategy),
      dnsServers: Value(content.dnsServers),
      dnsDirectServers: Value(content.dnsDirectServers),
      droppedEntryCount: Value(content.droppedEntryCount),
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
    await _writeDeliveredTargets(providerId, groupId, content.rules);
    await recordGeoTagChecks(_db, groupId: groupId);
  }

  /// Writes what the `route` rules among [delivered] name. The rows were
  /// inserted in one batch, which returns no ids, so each is found by its place.
  Future<void> _writeDeliveredTargets(
    int providerId,
    int groupId,
    List<RuleSpec> delivered,
  ) async {
    if (delivered.every((rule) => rule.outcome != RuleOutcome.route)) return;
    final rows =
        await (_db.select(_db.rules)..where(
          (r) =>
              r.groupId.equals(groupId) &
              r.fromAppList.equals(false) &
              r.outcome.equalsValue(RuleOutcome.route),
        )).get();
    await _db.batch((batch) {
      for (final row in rows) {
        final target = _deliveredTarget(providerId, delivered[row.sortIndex]);
        if (target != null) _insertTarget(batch, row.id, target);
      }
    });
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
      for (final file in builtInGeoFiles) file.url,
      for (final group in groups)
        for (final url in [group.geoipUrl, group.geositeUrl])
          if (url?.trim() case final named? when named.isNotEmpty) named,
    };
  });

  /// Replaces only the rules an earlier list made; the profile's stay. An empty
  /// list removes them. A group the user switched off takes the list and stays
  /// off, and a provider with no group gets one, enabled, when there is
  /// something to put in it.
  Future<Result<void, RepositoryFailure>> replaceProviderAppList(
    int providerId,
    List<String> packages, {
    required RuleOutcome outcome,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      if (await _findProvider(providerId) == null) {
        return Err(ProviderMissing(providerId));
      }
      var group = await _findProviderGroup(providerId);
      if (group != null) {
        await (_db.delete(_db.rules)..where(
          (r) => r.groupId.equals(group!.id) & r.fromAppList.equals(true),
        )).go();
      }
      if (packages.isEmpty) return const Ok(null);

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
      return const Ok(null);
    }),
  );

  /// Takes back everything a provider delivered — its rules and the geo, DNS and
  /// strategy that rode with them — and keeps the row.
  ///
  /// The row is what holds [RuleGroups.enabled], and that switch is the user's:
  /// deleting the row would drop their refusal, and the next delivery would
  /// insert a group enabled by default and quietly reinstate rules they had
  /// turned off.
  ///
  /// [withdrawn] says that the subscription's address took the profile back,
  /// which counts as its delivery. [keepsAppList] leaves the rules an app list
  /// made.
  Future<Result<void, RepositoryFailure>> clearProviderGroup(
    int providerId, {
    bool withdrawn = false,
    bool keepsAppList = false,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final group = await _findProviderGroup(providerId);
      if (group == null) return const Ok(null);

      await (_db.delete(_db.rules)..where(
        (r) =>
            r.groupId.equals(group.id) &
            (keepsAppList ? r.fromAppList.equals(false) : const Constant(true)),
      )).go();
      await (_db.update(_db.ruleGroups)
        ..where((g) => g.id.equals(group.id))).write(
        RuleGroupsCompanion(
          name: const Value(null),
          geoipUrl: const Value(null),
          geositeUrl: const Value(null),
          domainStrategy: const Value(null),
          dnsServers: const Value(null),
          dnsDirectServers: const Value(null),
          dnsHosts: const Value(null),
          droppedEntryCount: const Value(0),
          deliveredByCurrentAddress: Value(withdrawn ? true : null),
          providerContentEdited: const Value(false),
        ),
      );
      return const Ok(null);
    }),
  );

  /// Records that [providerId]'s subscription has left the address that
  /// delivered its profile. The rules stay until the new address replaces them.
  Future<void> markProfileFromFormerAddress(int providerId) => (_db.update(
    _db.ruleGroups,
  )..where(
    (group) =>
        group.providerId.equals(providerId) &
        group.deliveredByCurrentAddress.isNotNull(),
  )).write(const RuleGroupsCompanion(deliveredByCurrentAddress: Value(false)));

  void _startWatchingGroups() {
    _groupUpdates = _db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _db.ruleGroups,
            _db.providers,
            _db.subscriptions,
            _db.ruleGroupScopes,
            _db.rules,
            _db.ruleTargets,
            _db.ruleTargetHops,
          ]),
        )
        .listen(
          (_) {
            _latestGroups = null;
            _refreshWatchedGroups();
          },
          onError: (Object error, StackTrace stackTrace) {
            final failure = reportReadFailure(error, stackTrace);
            for (final watcher in [..._groupWatchers]) {
              if (!watcher.isPaused) {
                watcher.addError(failure, stackTrace);
              }
            }
          },
        );
    unawaited(_refreshWatchedGroups());
  }

  void _stopWatchingGroups() {
    final subscription = _groupUpdates;
    _groupUpdates = null;
    _latestGroups = null;
    _reloadGroupsPending = false;
    _missedWhilePaused.clear();
    if (subscription != null) unawaited(subscription.cancel());
  }

  Future<void> _refreshWatchedGroups() async {
    if (_loadingGroups) {
      _reloadGroupsPending = true;
      return;
    }
    _loadingGroups = true;
    try {
      do {
        _reloadGroupsPending = false;
        try {
          final groups = await _loadGroups();
          if (_groupWatchers.isEmpty) return;
          // A write has overtaken this read, and the next one holds it.
          if (_reloadGroupsPending) continue;
          _latestGroups = groups;
          for (final watcher in [..._groupWatchers]) {
            if (watcher.isPaused) {
              _missedWhilePaused.add(watcher);
            } else {
              _missedWhilePaused.remove(watcher);
              watcher.add(groups);
            }
          }
        } on Object catch (error, stackTrace) {
          if (_groupWatchers.isEmpty) return;
          final failure =
              error is StoreFailure
                  ? error
                  : reportReadFailure(error, stackTrace);
          for (final watcher in [..._groupWatchers]) {
            if (!watcher.isPaused) {
              watcher.addError(failure, stackTrace);
            }
          }
        }
      } while (_reloadGroupsPending && _groupWatchers.isNotEmpty);
    } finally {
      _loadingGroups = false;
    }
  }

  Future<List<RuleGroupWithRules>> _loadGroups() async {
    final groupRowsFuture = _groupHeaderQuery().get();
    final ruleRowsFuture =
        (_db.select(_db.rules)..orderBy([
          (r) => OrderingTerm.asc(r.sortIndex),
          (r) => OrderingTerm.asc(r.id),
        ])).get();
    final scopeRowsFuture = _db.select(_db.ruleGroupScopes).get();
    final targetRowsFuture = _targetWithHopsQuery().get();

    return _stitchGroups(
      await groupRowsFuture,
      await ruleRowsFuture,
      await scopeRowsFuture,
      await targetRowsFuture,
    );
  }

  /// The groups come in the user's order, one list for the user's own and the
  /// providers'.
  JoinedSelectStatement<HasResultSet, dynamic> _groupHeaderQuery() =>
      _db.select(_db.ruleGroups).join([
        leftOuterJoin(
          _db.providers,
          _db.providers.id.equalsExp(_db.ruleGroups.providerId),
        ),
        leftOuterJoin(
          _db.subscriptions,
          _db.subscriptions.providerId.equalsExp(_db.ruleGroups.providerId),
        ),
      ])..orderBy([
        OrderingTerm.asc(_db.ruleGroups.position),
        OrderingTerm.asc(_db.ruleGroups.id),
      ]);

  JoinedSelectStatement<HasResultSet, dynamic> _targetWithHopsQuery() =>
      _db.select(_db.ruleTargets).join([
        leftOuterJoin(
          _db.ruleTargetHops,
          _db.ruleTargetHops.ruleId.equalsExp(_db.ruleTargets.ruleId),
        ),
      ])..orderBy([
        OrderingTerm.asc(_db.ruleTargets.ruleId),
        OrderingTerm.asc(_db.ruleTargetHops.position),
      ]);

  List<RuleGroupWithRules> _stitchGroups(
    List<TypedResult> groupRows,
    List<RoutingRule> ruleRows,
    List<RuleGroupScope> scopeRows,
    List<TypedResult> targetRows,
  ) {
    final rulesByGroup = <int, List<RoutingRule>>{};
    for (final rule in ruleRows) {
      rulesByGroup.putIfAbsent(rule.groupId, () => []).add(rule);
    }

    final scopesByGroup = <int, Set<int>>{};
    for (final scope in scopeRows) {
      scopesByGroup.putIfAbsent(scope.groupId, () => {}).add(scope.providerId);
    }

    final targetsByRule = <int, RouteTarget>{};
    if (targetRows.isNotEmpty) {
      final rawTargets = <int, RuleTarget>{};
      final hopsByRule = <int, List<RuleTargetHop>>{};
      for (final row in targetRows) {
        final target = row.readTable(_db.ruleTargets);
        rawTargets.putIfAbsent(target.ruleId, () => target);
        if (row.readTableOrNull(_db.ruleTargetHops) case final hop?) {
          hopsByRule.putIfAbsent(target.ruleId, () => []).add(hop);
        }
      }
      for (final entry in rawTargets.entries) {
        targetsByRule[entry.key] = _targetOf(
          entry.value,
          hopsByRule[entry.key] ?? const [],
        );
      }
    }

    return [
      for (final row in groupRows)
        () {
          final group = row.readTable(_db.ruleGroups);
          final subscriptionUrl = row.readTableOrNull(_db.subscriptions)?.url;
          final groupRules = rulesByGroup[group.id] ?? const <RoutingRule>[];
          return RuleGroupWithRules(
            group: group,
            providerName: row.readTableOrNull(_db.providers)?.name,
            subscriptionOrigin:
                subscriptionUrl == null ? null : Uri.tryParse(subscriptionUrl),
            rules: groupRules,
            serverGroupIds:
                group.scopedToServerGroups
                    ? (scopesByGroup[group.id] ?? const <int>{})
                    : null,
            targets:
                targetsByRule.isEmpty
                    ? const {}
                    : {
                      for (final rule in groupRules)
                        if (targetsByRule[rule.id] case final target?)
                          rule.id: target,
                    },
          );
        }(),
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

    await _db.batch((batch) => _insertTarget(batch, ruleId, target));
  }

  void _insertTarget(Batch batch, int ruleId, RouteTarget target) {
    batch.insert(
      _db.ruleTargets,
      RuleTargetsCompanion.insert(
        ruleId: Value(ruleId),
        kind: target.kind,
        serverId: Value(target.serverId),
        providerId: Value(target.providerId),
        name: Value(target.name),
      ),
    );
    batch.insertAll(_db.ruleTargetHops, [
      for (final (position, hop) in target.hops.indexed)
        RuleTargetHopsCompanion.insert(
          ruleId: ruleId,
          position: position,
          serverId: Value(hop.serverId),
          label: Value(hop.label),
        ),
    ]);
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
    RuleTargetKind.chain when row.providerId != null => RouteTarget.namedChain(
      providerId: row.providerId,
      names: [for (final hop in hops) hop.label],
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
  ///
  /// A name that clamps to nothing is no name, so the group is labelled by its
  /// provider as it is when the profile carries none.
  String? _clampedName(String? name) {
    if (name == null) return null;
    final clamped = clampedForDisplay(name, maximum: Providers.nameLimit);
    return clamped.isEmpty ? null : clamped;
  }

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

/// The index pairs of the longest run of equal entries the two lists share in
/// the same order, found by dynamic programming (the lists are a group's rules,
/// never large).
List<(int, int)> _longestCommonRun<T>(List<T> stored, List<T> lines) {
  final lengths = List.generate(
    stored.length + 1,
    (_) => List.filled(lines.length + 1, 0),
  );
  for (var i = stored.length - 1; i >= 0; i--) {
    for (var j = lines.length - 1; j >= 0; j--) {
      lengths[i][j] =
          stored[i] == lines[j]
              ? lengths[i + 1][j + 1] + 1
              : lengths[i + 1][j] > lengths[i][j + 1]
              ? lengths[i + 1][j]
              : lengths[i][j + 1];
    }
  }
  final pairs = <(int, int)>[];
  var i = 0;
  var j = 0;
  while (i < stored.length && j < lines.length) {
    if (stored[i] == lines[j]) {
      pairs.add((i++, j++));
    } else if (lengths[i + 1][j] >= lengths[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return pairs;
}
