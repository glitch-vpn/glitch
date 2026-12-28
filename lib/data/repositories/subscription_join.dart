// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

part of 'config_repository.dart';

class JoinedSubscription {
  JoinedSubscription._(this.removed, this.kept);

  final int removed;
  final int kept;
  final _twins = <int, int>{};

  ServerSelection? follow(ServerSelection? choice) => switch (choice) {
    SelectedBalancer(group: ProviderGroupKey(:final providerId))
        when providerId == removed =>
      SelectedBalancer.ofProvider(kept),
    SelectedServer(:final serverId, :final pickedFrom)
        when _twins.containsKey(serverId) =>
      SelectedServer(_twins[serverId]!, pickedFrom: pickedFrom),
    _ => choice,
  };
}

class _JoinDeferred implements Exception {
  const _JoinDeferred();
}

class _SubscriptionJoin {
  _SubscriptionJoin(this.db, this.joined);

  final JoinedSubscription joined;

  final AppDatabase db;

  Future<bool> join(int keep, int remove, Uri address) async {
    final rows =
        await (db.select(db.subscriptions)
              ..where((row) => row.providerId.isIn([keep, remove]))
              ..orderBy([(row) => OrderingTerm.asc(row.providerId)]))
            .get();
    if (rows.length != 2 ||
        rows.any(
          (row) => SubscriptionRepository.fetchedAddress(row.url) != address,
        )) {
      return false;
    }
    final older = rows.first;
    final younger = rows.last;
    final latest =
        _later(younger.lastSuccessAt, older.lastSuccessAt) ? younger : older;
    final groups =
        await (db.select(db.ruleGroups)
          ..where((row) => row.providerId.isIn([keep, remove]))).get();
    // Once edited, a profile no longer shows which of its rules are the user's,
    // and those of a former address may not reach the other list's servers.
    if (groups.any(
      (group) =>
          group.providerContentEdited &&
          group.deliveredByCurrentAddress == false,
    )) {
      throw const _JoinDeferred();
    }
    groups.sortBy<num>(
      (group) => group.providerId == latest.providerId ? 0 : 1,
    );
    final chosen =
        groups.firstWhereOrNull(
          (group) => group.deliveredByCurrentAddress == true,
        ) ??
        groups.firstWhereOrNull((group) => group.providerContentEdited) ??
        groups.firstOrNull;
    final other = groups.firstWhereOrNull((group) => group != chosen);

    await _servers(keep, remove);
    await _providerReferences(keep, remove);
    if (other != null) {
      if (other.providerContentEdited && !await _routesAlike(other, chosen!)) {
        throw const _JoinDeferred();
      }
      await db.delete(db.ruleGroups).delete(other);
    }
    if (chosen != null) {
      final original = groups.firstWhereOrNull(
        (group) => group.providerId == keep,
      );
      await (db.update(db.ruleGroups)
        ..where((row) => row.id.equals(chosen.id))).write(
        RuleGroupsCompanion(
          providerId: Value(keep),
          position: Value(original?.position ?? chosen.position),
          providerContentEdited: Value(
            groups.any((group) => group.providerContentEdited),
          ),
          enabled: Value(groups.every((group) => group.enabled)),
        ),
      );
      if (chosen.deliveredByCurrentAddress == false) {
        final cleared = await RuleRepository(
          db,
        ).clearProviderGroup(keep, keepsAppList: true);
        if (cleared case Err(:final failure)) throw failure;
      }
    }
    await _notices(
      keep,
      remove,
      older.lastSuccessAt == younger.lastSuccessAt ? null : latest.providerId,
    );
    await db
        .update(db.subscriptions)
        .replace(
          latest.copyWith(
            providerId: keep,
            revision: older.revision + 1,
            refreshIntervalHours: Value(
              older.refreshIntervalHours ?? younger.refreshIntervalHours,
            ),
            announceEnabled: older.announceEnabled && younger.announceEnabled,
            etag: const Value(null),
            lastModified: const Value(null),
            lastFetchAt: const Value(null),
            state:
                latest.state == SubscriptionState.ended
                    ? SubscriptionState.transient
                    : latest.state,
          ),
        );
    final providers =
        await (db.select(db.providers)
              ..where((row) => row.id.isIn([keep, remove]))
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();
    final first = providers.first;
    final second = providers.last;
    await (db.update(db.providers)..where((row) => row.id.equals(keep))).write(
      ProvidersCompanion(
        name: Value(latest == older ? first.name : second.name),
        pinned: Value(first.pinned || second.pinned),
        fingerprint: Value(first.fingerprint ?? second.fingerprint),
        lastUsedAt: Value(
          _later(second.lastUsedAt, first.lastUsedAt)
              ? second.lastUsedAt
              : first.lastUsedAt,
        ),
      ),
    );
    await db.delete(db.providers).delete(second);
    return true;
  }

  bool _later(DateTime? candidate, DateTime? current) =>
      candidate != null && (current == null || candidate.isAfter(current));

  Future<bool> _routesAlike(RuleGroup other, RuleGroup chosen) async {
    if (other.dnsServers != chosen.dnsServers ||
        other.dnsDirectServers != chosen.dnsDirectServers ||
        other.dnsHosts != chosen.dnsHosts ||
        other.domainStrategy != chosen.domainStrategy ||
        other.geoipUrl != chosen.geoipUrl ||
        other.geositeUrl != chosen.geositeUrl) {
      return false;
    }
    final groups = await RuleRepository(db).loadGroups();
    final source = groups.singleWhere((entry) => entry.group.id == other.id);
    final target = groups.singleWhere((entry) => entry.group.id == chosen.id);
    if (source.rules.length != target.rules.length) return false;
    for (final (index, rule) in source.rules.indexed) {
      final twin = target.rules[index];
      final normalized = rule.copyWith(
        id: twin.id,
        groupId: twin.groupId,
        sortIndex: twin.sortIndex,
      );
      if (normalized != twin ||
          source.targets[rule.id] != target.targets[twin.id]) {
        return false;
      }
    }
    return true;
  }

  Future<void> _servers(int keep, int remove) async {
    final kept = await _readProviderServers(db, keep)
      ..sort(_serverOrder);
    final moving = await _readProviderServers(db, remove)
      ..sort(_serverOrder);
    final byLink = {for (final server in kept) server.rawLink: server};
    final links = [for (final server in moving) server.rawLink];
    final answer = [
      for (final server in kept)
        ParsedServer(
          rawLink: server.rawLink,
          protocol: server.protocol,
          name: server.name,
          host: server.host,
          port: server.port,
        ),
    ];
    final renamed =
        links.length > _pairedInPlace || answer.length > _pairedInPlace
            ? await _pairOnWorker(links, answer)
            : pairRefreshedServers(links, answer);
    if (renamed.isNotEmpty) {
      final names =
          await db
              .customSelect(
                'SELECT name FROM rule_targets WHERE provider_id = ? AND kind = ? '
                'UNION SELECT label FROM rule_target_hops JOIN rule_targets USING (rule_id) '
                'WHERE rule_targets.provider_id = ?',
                variables: [
                  Variable.withInt(remove),
                  Variable.withString(RuleTargetKind.providerName.name),
                  Variable.withInt(remove),
                ],
              )
              .get();
      for (final row in names) {
        // Each name a rule uses needs its own row until the next full list.
        for (final server in serversNamed(row.read<String>('name'), moving)) {
          renamed.remove(server.rawLink);
        }
      }
    }
    var place = kept.lastOrNull?.sortIndex ?? -1;
    for (final portion in moving.slices(_configWritePage)) {
      final twins = <int, int>{};
      await db.batch((batch) {
        for (final row in portion) {
          final twin = byLink[row.rawLink] ?? byLink[renamed[row.rawLink]];
          if (twin == null) {
            batch.update(
              db.servers,
              ServersCompanion(
                providerId: Value(keep),
                sortIndex: Value(++place),
              ),
              where: (server) => server.id.equals(row.id),
            );
          } else {
            twins[row.id] = twin.id;
            batch.update(
              db.servers,
              ServersCompanion(
                favourite: Value(twin.favourite || row.favourite),
                pendingRemoval: Value(
                  twin.pendingRemoval && row.pendingRemoval,
                ),
                countryCode: Value(twin.countryCode ?? row.countryCode),
              ),
              where: (server) => server.id.equals(twin.id),
            );
          }
        }
      });
      if (twins.isNotEmpty) {
        joined._twins.addAll(twins);
        await _serverReferences(twins);
        await (db.delete(db.servers)
          ..where((row) => row.id.isIn(twins.keys))).go();
      }
      if (portion.length == _configWritePage) await nextStoredConfigPortion();
    }
  }

  Future<void> _serverReferences(Map<int, int> twins) async {
    // A chain requires distinct hops, even when both ids have a valid twin.
    final hops =
        await (db.select(db.ruleTargetHops)..where(
          (row) => row.serverId.isIn([...twins.keys, ...twins.values]),
        )).get();
    final seen = <(int, int)>{};
    for (final hop in hops) {
      final id = hop.serverId!;
      if (!seen.add((hop.ruleId, twins[id] ?? id))) throw const _JoinDeferred();
    }
    final pairs = List.filled(twins.length, '(?, ?)').join(',');
    final variables = [
      for (final entry in twins.entries) ...[
        Variable.withInt(entry.key),
        Variable.withInt(entry.value),
      ],
    ];
    for (final (table, column) in <(TableInfo, GeneratedColumn<int>)>[
      (db.appSettings, db.appSettings.selectedServerId),
      (db.appSettings, db.appSettings.updateServerId),
      (db.ruleTargets, db.ruleTargets.serverId),
      (db.ruleTargetHops, db.ruleTargetHops.serverId),
    ]) {
      final name = column.name;
      await db.customUpdate(
        'WITH twins(source, target) AS (VALUES $pairs) '
        'UPDATE ${table.actualTableName} SET $name = '
        '(SELECT target FROM twins WHERE source = $name) '
        'WHERE $name IN (SELECT source FROM twins)',
        variables: variables,
        updates: {table},
      );
    }
  }

  Future<void> _providerReferences(int keep, int remove) async {
    for (final (table, column) in <(TableInfo, GeneratedColumn<int>)>[
      (db.appSettings, db.appSettings.selectedBalancerProviderId),
      (db.appSettings, db.appSettings.updateBalancerProviderId),
      (db.appSettings, db.appSettings.updateServerProviderId),
      (db.ruleTargets, db.ruleTargets.providerId),
    ]) {
      await db.customUpdate(
        'UPDATE ${table.actualTableName} SET ${column.name} = ? WHERE ${column.name} = ?',
        variables: [Variable.withInt(keep), Variable.withInt(remove)],
        updates: {table},
      );
    }
    await db.customUpdate(
      'UPDATE OR IGNORE rule_group_scopes SET provider_id = ? WHERE provider_id = ?',
      variables: [Variable.withInt(keep), Variable.withInt(remove)],
      updates: {db.ruleGroupScopes},
    );
  }

  Future<void> _notices(int keep, int remove, int? latest) async {
    final standing =
        await (db.select(db.notices)..where(
          (row) =>
              row.providerId.isIn([keep, remove]) & row.withdrawnAt.isNull(),
        )).get();
    for (final notice in standing.where((row) => row.providerId == remove)) {
      final existing = standing.firstWhereOrNull(
        (row) => row.providerId == keep && row.kind == notice.kind,
      );
      if (existing == null) continue;
      final newer =
          latest == null
              ? notice.arrivedAt.isAfter(existing.arrivedAt) ||
                  notice.arrivedAt == existing.arrivedAt &&
                      notice.id > existing.id
              : latest == remove;
      final withdrawn =
          notice.kind == NoticeKind.announcement && newer ? existing : notice;
      await (db.update(db.notices)..where(
        (row) => row.id.equals(withdrawn.id),
      )).write(NoticesCompanion(withdrawnAt: Value(DateTime.now())));
      // Withdrawn notices are still visible in history.
      if (existing.dedupeKey == notice.dedupeKey) {
        final dismissed = existing.dismissedAt ?? notice.dismissedAt;
        if (dismissed != null) {
          await (db.update(db.notices)..where(
            (row) =>
                row.id.isIn([existing.id, notice.id]) &
                row.dismissedAt.isNull(),
          )).write(NoticesCompanion(dismissedAt: Value(dismissed)));
        }
      }
    }
    await (db.update(db.notices)..where(
      (row) => row.providerId.equals(remove),
    )).write(NoticesCompanion(providerId: Value(keep)));
  }
}
