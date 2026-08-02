import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../sources/link_parser.dart';
import '../sources/parse_failure.dart';
import 'repository_failure.dart';

class ProviderWithServers {
  const ProviderWithServers({required this.provider, required this.servers});

  final ConfigProvider provider;
  final List<SavedServer> servers;
}

class AddConfigsResult {
  const AddConfigsResult({
    required this.added,
    required this.duplicates,
    required this.rejected,
  });

  final List<SavedServer> added;
  final int duplicates;
  final List<ParseFailure> rejected;
}

class ServerPing {
  const ServerPing({required this.serverId, required this.alive, this.delayMs});

  final int serverId;
  final bool alive;
  final int? delayMs;
}

class ConfigRepository {
  ConfigRepository(this._db);

  final AppDatabase _db;

  Stream<List<ProviderWithServers>> watchProviders() {
    final query = _db.select(_db.providers).join([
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

    return query.watch().map((rows) {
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
    });
  }

  Future<int> manualProviderId() async {
    final query =
        _db.select(_db.providers)
          ..where((p) => p.kind.equalsValue(ProviderKind.manual))
          ..orderBy([(p) => OrderingTerm.asc(p.id)])
          ..limit(1);
    return (await query.getSingle()).id;
  }

  Future<AddConfigsResult> addConfigs(String blob, {int? providerId}) async {
    final target = providerId ?? await manualProviderId();
    final parsed = parseConfigBlob(blob);

    if (parsed.servers.isEmpty) {
      return AddConfigsResult(
        added: const [],
        duplicates: 0,
        rejected: parsed.failures,
      );
    }

    return _db.transaction(() async {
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
  }

  Future<void> deleteServer(int serverId) =>
      (_db.delete(_db.servers)..where((s) => s.id.equals(serverId))).go();

  Future<Result<void>> deleteProvider(int providerId) async {
    final provider = await _findProvider(providerId);
    if (provider == null) return Err(ProviderMissing(providerId));
    if (!provider.deletable) return Err(ProviderIsPermanent(provider.name));

    await (_db.delete(_db.providers)
      ..where((p) => p.id.equals(providerId))).go();
    return const Ok(null);
  }

  Future<Result<void>> renameProvider(int providerId, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const Err(ProviderNameEmpty());

    final provider = await _findProvider(providerId);
    if (provider == null) return Err(ProviderMissing(providerId));

    await (_db.update(_db.providers)..where(
      (p) => p.id.equals(providerId),
    )).write(ProvidersCompanion(name: Value(trimmed)));
    return const Ok(null);
  }

  Future<void> setFavorite(int serverId, {required bool favorite}) =>
      (_db.update(_db.servers)..where(
        (s) => s.id.equals(serverId),
      )).write(ServersCompanion(favorite: Value(favorite)));

  Future<void> savePings(Iterable<ServerPing> pings) async {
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
  }

  Future<ConfigProvider?> _findProvider(int id) =>
      (_db.select(_db.providers)
        ..where((p) => p.id.equals(id))).getSingleOrNull();
}
