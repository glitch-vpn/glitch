// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

part of 'config_repository.dart';

const _configReadPage = 2000;
const _configWritePage = 256;

/// The rows of one insert, whose ids follow one another. They are found by those
/// ids alone: with the provider named too, SQLite would walk the provider's
/// index, every server of it for each portion of an add.
Future<List<SavedServer>> _readAppended(
  AppDatabase database,
  AppendedServers range,
) =>
    (database.select(database.servers)
          ..where(
            (row) =>
                row.id.isBiggerThanValue(range.after) &
                row.id.isSmallerOrEqualValue(range.through),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.sortIndex)]))
        .get();

/// A provider's servers by id. Its ids come first, off its index alone; each
/// page of rows is then found by id, since a page asked of the index would sort
/// the whole provider again. The zero added to the provider keeps SQLite off
/// that index.
Future<List<SavedServer>> _readProviderServers(
  AppDatabase database,
  int providerId,
) async {
  final id = database.servers.id;
  final ids =
      await (database.selectOnly(database.servers)
            ..addColumns([id])
            ..where(database.servers.providerId.equals(providerId))
            ..orderBy([OrderingTerm.asc(id)]))
          .map((row) => row.read(id)!)
          .get();
  final rows = <SavedServer>[];
  for (final page in ids.slices(_configReadPage)) {
    final query =
        database.select(database.servers)
          ..where(
            (row) =>
                row.id.isBetweenValues(page.first, page.last) &
                (row.providerId + const Constant(0)).equals(providerId),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.id)]);
    rows.addAll(await query.get());
    if (page.length == _configReadPage) await nextStoredConfigPortion();
  }
  return rows;
}

Future<List<SavedServer>> _readConfigServers(AppDatabase database) async {
  final rows = <SavedServer>[];
  int? after;
  while (true) {
    final query =
        database.select(database.servers)
          ..orderBy([(row) => OrderingTerm.asc(row.id)])
          ..limit(_configReadPage);
    if (after case final id?) {
      query.where((row) => row.id.isBiggerThanValue(id));
    }
    final page = await query.get();
    rows.addAll(page);
    if (page.length < _configReadPage) return rows;
    after = page.last.id;
    await nextStoredConfigPortion();
  }
}

int _serverOrder(SavedServer first, SavedServer second) {
  final sortIndex = first.sortIndex.compareTo(second.sortIndex);
  return sortIndex == 0 ? first.id.compareTo(second.id) : sortIndex;
}

int _providerOrder(ProviderWithServers first, ProviderWithServers second) {
  final left = first.provider;
  final right = second.provider;
  if (left.pinned != right.pinned) return left.pinned ? -1 : 1;
  final sortIndex = left.sortIndex.compareTo(right.sortIndex);
  return sortIndex == 0 ? left.id.compareTo(right.id) : sortIndex;
}

class _ConfigSnapshot {
  _ConfigSnapshot(this._db, this._committedPingWrite);

  final AppDatabase _db;
  final int Function() _committedPingWrite;
  final _publications = StreamController<List<ProviderWithServers>>.broadcast();
  final _pending = <TableUpdate>[];
  final _servers = <int, SavedServer>{};
  final _groups = <int, ProviderWithServers>{};
  List<ProviderWithServers>? _value;
  Future<List<ProviderWithServers>>? _reading;
  var _started = false;
  var _needsWholeRead = true;
  var _recovering = false;
  int? _seenDataVersion;
  var shownPingWrite = 0;

  bool get hasStarted => _started;

  Stream<List<ProviderWithServers>> watch() => Stream.multi((controller) {
    List<ProviderWithServers>? last;
    List<ProviderWithServers>? whilePaused;
    void deliver(List<ProviderWithServers> value) {
      if (controller.isPaused) {
        whilePaused = value;
      } else if (!identical(last, value)) {
        last = value;
        controller.add(value);
      }
    }

    final listener = _publications.stream.listen(
      deliver,
      onError: (Object error, StackTrace stackTrace) {
        // The read that recovers is shown even when it matches what was shown
        // before the failure, and a list held for a paused watch came before it.
        if (whilePaused case final earlier?) {
          whilePaused = null;
          controller.add(earlier);
        }
        last = null;
        controller.addError(error, stackTrace);
      },
      onDone: controller.close,
    );
    controller.onResume = () {
      if (whilePaused case final latest?) {
        whilePaused = null;
        deliver(latest);
      }
    };
    controller.onCancel = listener.cancel;
    read().then<void>(deliver, onError: (Object _, StackTrace _) {}).ignore();
  });

  Future<List<ProviderWithServers>> read() {
    if (!_started) {
      _started = true;
      _db.configRowUpdates.listen((updates) {
        _pending.addAll(updates);
        read().ignore();
      }, onDone: () => _publications.close().ignore());
    }
    return _reading ??= _drain();
  }

  Future<List<ProviderWithServers>> _drain() async {
    // The notification may arrive while Drift is dispatching the commit.
    await Future<void>.value();
    final previous = _value;
    var pingWrite = shownPingWrite;
    try {
      // Another connection's commit tells no one; SQLite counts it. The
      // question queues behind a write of this connection, so a load made while
      // a large write is open answers after it.
      final dataVersion = await _db.dataVersion();
      if (dataVersion != _seenDataVersion) {
        _seenDataVersion = dataVersion;
        _needsWholeRead = true;
      }
      while (_needsWholeRead || _pending.isNotEmpty) {
        final updates = List<TableUpdate>.of(_pending);
        _pending.clear();
        for (final hint in updates.whereType<ConfigRowsChanged>()) {
          final write = hint.pingWrite;
          if (write != null && write > pingWrite) pingWrite = write;
        }
        if (_needsWholeRead ||
            updates.any((update) => update is! ConfigRowsChanged)) {
          final committed = _committedPingWrite();
          if (committed > pingWrite) pingWrite = committed;
          await _readWhole();
          _needsWholeRead = false;
        } else {
          await _readChanges(updates.cast<ConfigRowsChanged>());
        }
      }
      if ((pingWrite != shownPingWrite || _recovering) &&
          identical(previous, _value)) {
        // Even a repeated ping within SQLite's timestamp resolution has landed,
        // and a listener that saw the failure waits for the read that mends it.
        _value = List.unmodifiable(_value!);
      }
      _recovering = false;
      shownPingWrite = pingWrite;
      final value = _value!;
      // Cleared in the turn that last looked for pending changes, so a change
      // announced after it starts the next read instead of joining this one.
      _reading = null;
      if (!identical(previous, value) && !_publications.isClosed) {
        _publications.add(value);
      }
      return value;
    } on Object catch (error, stackTrace) {
      _reading = null;
      _needsWholeRead = true;
      _recovering = true;
      if (!_publications.isClosed) _publications.addError(error, stackTrace);
      // A change told while the read was failing has no read of its own. What
      // it named is dropped, since the next read is of everything: kept, it
      // would start another read after each one that fails.
      if (_pending.isNotEmpty) {
        _pending.clear();
        read().ignore();
      }
      rethrow;
    }
  }

  Future<void> _readWhole() async {
    final (providers, servers) = await _db.transaction(() async {
      final providers =
          await (_db.select(_db.providers)..orderBy([
            (row) => OrderingTerm.desc(row.pinned),
            (row) => OrderingTerm.asc(row.sortIndex),
            (row) => OrderingTerm.asc(row.id),
          ])).get();
      return (providers, await _readConfigServers(_db));
    });
    final buckets = <int, List<SavedServer>>{};
    final byId = <int, SavedServer>{};
    for (final server in servers) {
      final previous = _servers[server.id];
      final kept = previous == server ? previous! : server;
      byId[server.id] = kept;
      buckets.putIfAbsent(server.providerId, () => []).add(kept);
    }
    final next = <int, ProviderWithServers>{
      for (final provider in providers)
        provider.id: _group(
          provider,
          buckets[provider.id]?..sort(_serverOrder),
        ),
    };
    _servers
      ..clear()
      ..addAll(byId);
    _groups
      ..clear()
      ..addAll(next);
    _save(next.values.toList());
  }

  Future<void> _readChanges(List<ConfigRowsChanged> changes) async {
    final providerIds = {for (final change in changes) ...change.providerIds};
    final serverIds = {for (final change in changes) ...change.serverIds};
    final providers = <int, ConfigProvider>{};
    final servers = <int, SavedServer>{};
    await _db.transaction(() async {
      for (final ids in chunksOf(providerIds.toList())) {
        final rows =
            await (_db.select(_db.providers)
              ..where((row) => row.id.isIn(ids))).get();
        providers.addEntries(rows.map((row) => MapEntry(row.id, row)));
      }
      for (final ids in chunksOf(serverIds.toList())) {
        final rows =
            await (_db.select(_db.servers)
              ..where((row) => row.id.isIn(ids))).get();
        servers.addEntries(rows.map((row) => MapEntry(row.id, row)));
        if (serverIds.length > _configReadPage) await nextStoredConfigPortion();
      }
      for (final change in changes) {
        for (final range in change.appended) {
          final rows = await _readAppended(_db, range);
          servers.addEntries(rows.map((row) => MapEntry(row.id, row)));
          if (changes.length > 1) await nextStoredConfigPortion();
        }
      }
    });

    var changed = false;
    for (final id in providerIds) {
      if (providers.containsKey(id)) continue;
      if (_groups.remove(id) case final removed?) {
        for (final row in removed.servers) {
          _servers.remove(row.id);
        }
        changed = true;
      }
    }

    final edits = <int, Map<int, SavedServer?>>{};
    for (final id in {...serverIds, ...servers.keys}) {
      final old = _servers[id];
      final row = servers[id];
      if (old == row) continue;
      if (old != null) {
        edits.putIfAbsent(old.providerId, () => {})[id] = null;
        _servers.remove(id);
      }
      if (row != null) {
        edits.putIfAbsent(row.providerId, () => {})[id] = row;
        _servers[id] = row;
      }
    }
    for (final id in {...providers.keys, ...edits.keys}) {
      final before = _groups[id];
      final provider = providers[id] ?? before?.provider;
      if (provider == null) continue;
      var rows = before?.servers ?? const <SavedServer>[];
      if (edits[id] case final replacements?) {
        final updated = <SavedServer>[];
        var reorder = false;
        for (final row in rows) {
          if (!replacements.containsKey(row.id)) {
            updated.add(row);
          } else if (replacements.remove(row.id) case final replacement?) {
            reorder |= row.sortIndex != replacement.sortIndex;
            updated.add(replacement);
          }
        }
        if (replacements.isNotEmpty || reorder) {
          updated
            ..addAll(replacements.values.nonNulls)
            ..sort(_serverOrder);
        }
        rows = List.unmodifiable(updated);
      }
      final current = _group(provider, rows, keepList: true);
      changed |= !identical(current, before);
      _groups[id] = current;
    }
    if (changed) _save(_groups.values.toList()..sort(_providerOrder));
  }

  ProviderWithServers _group(
    ConfigProvider provider,
    List<SavedServer>? rows, {
    bool keepList = false,
  }) {
    final previous = _groups[provider.id];
    final kept = previous?.provider == provider ? previous!.provider : provider;
    final servers = rows ?? const <SavedServer>[];
    final sameRows =
        previous != null &&
        (identical(previous.servers, servers) ||
            const ListEquality<SavedServer>().equals(
              previous.servers,
              servers,
            ));
    if (sameRows && identical(previous.provider, kept)) return previous;
    return ProviderWithServers(
      provider: kept,
      servers:
          sameRows
              ? previous.servers
              : keepList
              ? servers
              : List.unmodifiable(servers),
    );
  }

  void _save(List<ProviderWithServers> next) {
    if (!const ListEquality<ProviderWithServers>().equals(_value, next)) {
      _value = List.unmodifiable(next);
    }
  }
}
