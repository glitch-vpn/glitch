import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../sources/link_parser.dart';
import '../sources/parse_failure.dart';
import 'active_connection.dart';
import 'repository_failure.dart';
import 'store_failure.dart';

class ProviderWithServers {
  const ProviderWithServers({required this.provider, required this.servers});

  final ConfigProvider provider;
  final List<SavedServer> servers;
}

class UnstoredServer {
  const UnstoredServer({required this.name, required this.failure});

  final String name;
  final StoreFailure failure;
}

class AddConfigsResult {
  const AddConfigsResult({
    required this.added,
    required this.duplicates,
    required this.rejected,
    this.unstored = const [],
  });

  final List<SavedServer> added;
  final int duplicates;
  final List<ParseFailure> rejected;
  final List<UnstoredServer> unstored;
}

class ServerPing {
  const ServerPing({required this.serverId, required this.alive, this.delayMs});

  final int serverId;
  final bool alive;
  final int? delayMs;
}

class ConfigRepository {
  ConfigRepository(this._db, this._active);

  final AppDatabase _db;
  final ActiveConnection _active;

  Stream<List<ProviderWithServers>> watchProviders() => _providersWithServers()
      .watch()
      .map(_group)
      .transform(
        StreamTransformer<
          List<ProviderWithServers>,
          List<ProviderWithServers>
        >.fromHandlers(
          handleError:
              (error, stackTrace, sink) => sink.addError(
                reportReadFailure(error, stackTrace),
                stackTrace,
              ),
        ),
      );

  /// The stream form of this query reports a failure by erroring, and this is
  /// the same query, so it raises the typed failure rather than returning it.
  Future<List<ProviderWithServers>> loadProviders() =>
      _read(() async => _group(await _providersWithServers().get()));

  Future<int> manualProviderId() => _read(_manualProviderId);

  JoinedSelectStatement<HasResultSet, dynamic> _providersWithServers() =>
      _db.select(_db.providers).join([
        leftOuterJoin(
          _db.servers,
          _db.servers.providerId.equalsExp(_db.providers.id),
        ),
      ])..orderBy([
        OrderingTerm.desc(_db.providers.pinned),
        OrderingTerm.asc(_db.providers.sortIndex),
        OrderingTerm.asc(_db.providers.id),
        OrderingTerm.asc(_db.servers.sortIndex),
        OrderingTerm.asc(_db.servers.id),
      ]);

  List<ProviderWithServers> _group(List<TypedResult> rows) {
    final grouped = <int, List<SavedServer>>{};
    final order = <int, ConfigProvider>{};

    for (final row in rows) {
      final provider = row.readTable(_db.providers);
      order.putIfAbsent(provider.id, () => provider);
      final server = row.readTableOrNull(_db.servers);
      final bucket = grouped.putIfAbsent(provider.id, () => []);
      if (server != null) bucket.add(server);
    }

    return [
      for (final entry in order.entries)
        ProviderWithServers(
          provider: entry.value,
          servers: grouped[entry.key] ?? const [],
        ),
    ];
  }

  Future<int> _manualProviderId() async {
    final query =
        _db.select(_db.providers)
          ..where((p) => p.kind.equalsValue(ProviderKind.manual))
          ..orderBy([(p) => OrderingTerm.asc(p.id)])
          ..limit(1);
    return (await query.getSingle()).id;
  }

  /// A refused insert takes the whole transaction with it, so a store failure
  /// reports every parsed entry as unstored rather than singling one out.
  Future<AddConfigsResult> addConfigs(String blob, {int? providerId}) async {
    final parsed = parseConfigBlob(blob);

    if (parsed.servers.isEmpty) {
      return AddConfigsResult(
        added: const [],
        duplicates: 0,
        rejected: parsed.failures,
      );
    }

    try {
      final target = providerId ?? await _manualProviderId();
      return await _db.transaction(() async {
        final existing =
            await (_db.select(_db.servers)
              ..where((s) => s.providerId.equals(target))).get();
        final knownLinks = existing.map((s) => s.rawLink).toSet();
        var nextIndex = existing.fold<int>(
          -1,
          (max, s) => s.sortIndex > max ? s.sortIndex : max,
        );

        final added = <SavedServer>[];
        var duplicates = 0;
        final addedAt = DateTime.now();

        for (final server in parsed.servers) {
          if (!knownLinks.add(server.rawLink)) {
            duplicates++;
            continue;
          }
          nextIndex++;
          added.add(
            await _db
                .into(_db.servers)
                .insertReturning(
                  ServersCompanion.insert(
                    providerId: target,
                    rawLink: server.rawLink,
                    protocol: server.protocol,
                    transport: Value(server.transport),
                    name: server.name,
                    host: server.host,
                    port: server.port,
                    countryCode: Value(server.countryCode),
                    sortIndex: Value(nextIndex),
                    addedAt: addedAt,
                  ),
                ),
          );
        }

        return AddConfigsResult(
          added: added,
          duplicates: duplicates,
          rejected: parsed.failures,
        );
      });
    } on Object catch (error, stackTrace) {
      final failure = reportWriteFailure(error, stackTrace);
      return AddConfigsResult(
        added: const [],
        duplicates: 0,
        rejected: parsed.failures,
        unstored: [
          for (final server in parsed.servers)
            UnstoredServer(name: server.name, failure: failure),
        ],
      );
    }
  }

  /// Hands the row back so an undo can re-insert it unchanged.
  Future<Result<SavedServer, RepositoryFailure>> deleteServer(int serverId) =>
      _write(() async {
        final server = await _findServer(serverId);
        if (server == null) return Err(ServerMissing(serverId));
        if (_active.carries(server)) return Err(ServerIsConnected(server.name));

        await (_db.delete(_db.servers)
          ..where((s) => s.id.equals(serverId))).go();
        return Ok(server);
      });

  /// The row goes back under its own id and sort index, so it lands where it
  /// was rather than at the end of the group.
  ///
  /// The checks and the insert share a transaction: a group dropped or the same
  /// link re-added between them would reach the caller as a constraint error
  /// rather than as one of these failures.
  Future<Result<void, RepositoryFailure>> restoreServer(SavedServer server) =>
      _write(
        () => _db.transaction<Result<void, RepositoryFailure>>(() async {
          final provider = await _findProvider(server.providerId);
          if (provider == null) return Err(ServerGroupMissing(server.name));
          if (await _holdsLink(server.providerId, server.rawLink)) {
            return Err(ServerAlreadyInGroup(server.name));
          }

          await _db.into(_db.servers).insert(server.toCompanion(false));
          return const Ok(null);
        }),
      );

  Future<Result<void, RepositoryFailure>> deleteProvider(int providerId) =>
      _write(() async {
        final provider = await _findProvider(providerId);
        if (provider == null) return Err(ProviderMissing(providerId));
        if (!provider.deletable) return Err(ProviderIsPermanent(provider.name));
        if (await _carriesConnection(providerId)) {
          return Err(ProviderIsConnected(provider.name));
        }

        await (_db.delete(_db.providers)
          ..where((p) => p.id.equals(providerId))).go();
        return const Ok(null);
      });

  Future<Result<void, RepositoryFailure>> renameProvider(
    int providerId,
    String name,
  ) => _write(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const Err(ProviderNameEmpty());

    final provider = await _findProvider(providerId);
    if (provider == null) return Err(ProviderMissing(providerId));

    await (_db.update(_db.providers)..where(
      (p) => p.id.equals(providerId),
    )).write(ProvidersCompanion(name: Value(trimmed)));
    return const Ok(null);
  });

  Future<Result<void, RepositoryFailure>> renameServer(
    int serverId,
    String name,
  ) => _write(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const Err(ServerNameEmpty());

    final server = await _findServer(serverId);
    if (server == null) return Err(ServerMissing(serverId));

    final provider = await _findProvider(server.providerId);
    if (provider == null) return Err(ProviderMissing(server.providerId));
    if (provider.kind != ProviderKind.manual) {
      return Err(ServerIsManaged(provider.name));
    }

    await (_db.update(_db.servers)..where(
      (s) => s.id.equals(serverId),
    )).write(ServersCompanion(name: Value(trimmed)));
    return const Ok(null);
  });

  Future<Result<void, RepositoryFailure>> setBalancerStrategy(
    int providerId,
    String? strategy,
  ) => _write(() async {
    final provider = await _findProvider(providerId);
    if (provider == null) return Err(ProviderMissing(providerId));

    await (_db.update(_db.providers)..where(
      (p) => p.id.equals(providerId),
    )).write(ProvidersCompanion(balancerStrategy: Value(strategy)));
    return const Ok(null);
  });

  Future<Result<void, RepositoryFailure>> savePings(
    Iterable<ServerPing> pings,
  ) => _write(() async {
    final measuredAt = DateTime.now();
    await _db.batch((batch) {
      for (final ping in pings) {
        batch.update(
          _db.servers,
          ServersCompanion(
            alive: Value(ping.alive),
            lastPingMs: Value(ping.alive ? ping.delayMs : null),
            lastPingAt: Value(measuredAt),
          ),
          where: (s) => s.id.equals(ping.serverId),
        );
      }
    });
    return const Ok(null);
  });

  Future<T> _read<T>(Future<T> Function() query) async {
    try {
      return await query();
    } on Object catch (error, stackTrace) {
      throw reportReadFailure(error, stackTrace);
    }
  }

  Future<Result<T, RepositoryFailure>> _write<T>(
    Future<Result<T, RepositoryFailure>> Function() change,
  ) async {
    try {
      return await change();
    } on Object catch (error, stackTrace) {
      return Err(StoreUnavailable(reportWriteFailure(error, stackTrace)));
    }
  }

  Future<ConfigProvider?> _findProvider(int id) =>
      (_db.select(_db.providers)
        ..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<SavedServer?> _findServer(int id) =>
      (_db.select(_db.servers)
        ..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<bool> _holdsLink(int providerId, String rawLink) async =>
      await (_db.select(_db.servers)
            ..where((s) => s.providerId.equals(providerId))
            ..where((s) => s.rawLink.equals(rawLink))
            ..limit(1))
          .getSingleOrNull() !=
      null;

  Future<bool> _carriesConnection(int providerId) async {
    final servers =
        await (_db.select(_db.servers)
          ..where((s) => s.providerId.equals(providerId))).get();
    return servers.any(_active.carries);
  }
}
