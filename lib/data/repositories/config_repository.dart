// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:isolate';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/sql_chunks.dart';
import '../db/tables.dart';
import '../sources/config_blob.dart';
import '../sources/link_parser.dart';
import '../sources/parse_failure.dart';
import '../sources/parsed_server.dart';
import '../sources/payload_limit.dart';
import '../sources/refresh_identity.dart';
import 'carried_servers.dart';
import 'repository_failure.dart';
import 'route_target_names.dart';
import 'rule_repository.dart';
import 'server_group.dart' show FavouritesGroupKey, ProviderGroupKey;
import 'server_selection.dart';
import 'store_failure.dart';
import 'stored_configs.dart' show nextStoredConfigPortion;
import 'subscription_repository.dart';
import 'update_route_resetter.dart';

part 'config_snapshot.dart';
part 'subscription_join.dart';

/// The most servers of an answer paired between two frames.
const _pairedInPlace = 500;

/// Apart from the repository, whose database the closure would carry along.
Future<Map<String, String>> _pairOnWorker(
  List<String> saved,
  List<ParsedServer> answer,
) => Isolate.run(() => pairRefreshedServers(saved, answer));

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

/// What replacing one server's config came to. The row is written only for
/// [ServerConfigReplaced]. A missing server, a subscription's server and a
/// store that refused the write are a [RepositoryFailure], not a case here.
sealed class ReplaceServerConfigResult {
  const ReplaceServerConfigResult();
}

final class ServerConfigReplaced extends ReplaceServerConfigResult {
  const ServerConfigReplaced(this.server);

  final SavedServer server;
}

final class ServerConfigUnreadable extends ReplaceServerConfigResult {
  const ServerConfigUnreadable(this.failures);

  final List<ParseFailure> failures;
}

/// The text held more than one server. [count] is how many parsed.
final class ServerConfigSeveral extends ReplaceServerConfigResult {
  const ServerConfigSeveral(this.count);

  final int count;
}

/// Another server of the same group already holds this config's link.
final class ServerConfigDuplicate extends ReplaceServerConfigResult {
  const ServerConfigDuplicate();
}

class ServerPing {
  const ServerPing({required this.serverId, required this.alive, this.delayMs});

  final int serverId;
  final bool alive;
  final int? delayMs;
}

/// What one write has to announce once it commits. It travels with the write
/// through the zone its transaction runs in, so a write that overlaps another
/// can neither take nor clear the other's announcement.
class _Announcement {
  var selectionMoved = false;
  UpdateRouteReset? updateRouteReset;
}

final _announcementKey = Object();

_Announcement? get _announcement =>
    Zone.current[_announcementKey] as _Announcement?;

void _announceSelectionMoved() => _announcement?.selectionMoved = true;

/// Whether a list that may be cut names [link], whole or as the last one cut
/// short.
bool listsServer(List<ParsedServer> servers, String link) =>
    servers.any((server) => server.rawLink == link) ||
    _isCutShort(link, servers);

bool _isCutShort(String link, List<ParsedServer> servers) =>
    servers.isNotEmpty &&
    link != servers.last.rawLink &&
    link.startsWith(servers.last.rawLink);

class ConfigRepository {
  ConfigRepository(
    this._db,
    this._active, {
    DateTime Function() clock = DateTime.now,
  }) : _clock = clock;

  final DateTime Function() _clock;

  final AppDatabase _db;
  final CarriedServers _active;
  late final _snapshot = _ConfigSnapshot(_db, () => _committedPingWrite);

  final _joins = StreamController<JoinedSubscription>.broadcast(sync: true);
  Stream<JoinedSubscription> get subscriptionJoins => _joins.stream;

  final _selectionInputChanges = StreamController<void>.broadcast();

  /// Fires after a write the screen has to follow: a server added, a selection
  /// the store moved on its own, subscriptions joined or the chosen server's
  /// config replaced.
  Stream<void> get selectionInputChanges => _selectionInputChanges.stream;

  final _updateRouteResets = StreamController<UpdateRouteReset>.broadcast();

  /// Fires after a write that took away the server «Through a server» went
  /// through and moved that choice on, in the same transaction.
  Stream<UpdateRouteReset> get updateRouteResets => _updateRouteResets.stream;

  /// Ping writes numbered in transaction order. A result held in memory is
  /// dropped once [shownPingWrite] reaches the write that stored it.
  int _pingWrites = 0;

  /// The newest ping write whose transaction has committed.
  int _committedPingWrite = 0;

  int get pingWrites => _pingWrites;

  int get shownPingWrite => _snapshot.shownPingWrite;

  Stream<List<ProviderWithServers>> watchProviders() =>
      _snapshot.watch().reportingReadFailures();

  Future<List<ProviderWithServers>> loadProviders() =>
      guardedRead(_snapshot.read);

  Future<ProviderWithServers?> loadProvider(int providerId) =>
      _snapshot.hasStarted
          ? loadProviders().then(
            (groups) => groups.firstWhereOrNull(
              (group) => group.provider.id == providerId,
            ),
          )
          : guardedRead(
            () => _db.transaction(() async {
              final provider = await _findProvider(providerId);
              if (provider == null) return null;
              final servers = await _readProviderServers(_db, providerId);
              return ProviderWithServers(
                provider: provider,
                servers: List.unmodifiable(servers..sort(_serverOrder)),
              );
            }),
          );

  Future<int> manualProviderId() => guardedRead(_manualProviderId);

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
  Future<AddConfigsResult> addConfigs(
    String blob, {
    int? providerId,
    String? wireguardConfigName,
  }) async {
    final parsed = await readConfigBlob(
      blob,
      wireguardConfigName: wireguardConfigName,
    );
    if (parsed == null) {
      return const AddConfigsResult(
        added: [],
        duplicates: 0,
        rejected: [MalformedLink('<unreadable input>', 'not read')],
      );
    }

    if (parsed.servers.isEmpty) {
      return AddConfigsResult(
        added: const [],
        duplicates: 0,
        rejected: parsed.failures,
      );
    }

    final stored = await announcingMoves(() async {
      final target = providerId ?? await _manualProviderId();
      final result = await _db.transaction(() async {
        final existing = await _readProviderServers(_db, target);
        final knownLinks = existing.map((s) => s.rawLink).toSet();
        var nextIndex = existing.fold<int>(
          -1,
          (max, s) => s.sortIndex > max ? s.sortIndex : max,
        );

        final inserts = <ServersCompanion>[];
        var duplicates = 0;
        final addedAt = DateTime.now();

        for (final server in parsed.servers) {
          if (!knownLinks.add(server.rawLink)) {
            duplicates++;
            continue;
          }
          inserts.add(_newServer(target, server, ++nextIndex, addedAt));
        }

        final List<SavedServer> added;
        if (inserts.isEmpty) {
          added = const [];
        } else {
          final rows = <SavedServer>[];
          await _insertServers(target, inserts, added: rows);
          added = rows;
        }
        return AddConfigsResult(
          added: added,
          duplicates: duplicates,
          rejected: parsed.failures,
        );
      });
      if (result.added.isNotEmpty) _announceSelectionMoved();
      return Ok(result);
    });
    return switch (stored) {
      Ok(:final value) => value,
      Err(:final failure) => AddConfigsResult(
        added: const [],
        duplicates: 0,
        rejected: parsed.failures,
        unstored: [
          for (final server in parsed.servers)
            UnstoredServer(
              name: server.name,
              failure: switch (failure) {
                StoreUnavailable(:final failure) => failure,
                _ => const StoreUnwritable(),
              },
            ),
        ],
      ),
    };
  }

  /// Replaces the config of a server the user added. The row keeps its id, the
  /// name the user gave it, its place, its Favourites mark and when it was
  /// added; writing the parsed server whole would clear them.
  /// [wireguardConfigName] is read the way adding a file reads it, and does
  /// not become the row's name. The last ping is cleared only when the host
  /// or the port changed. A flag in the new config sets the country; without
  /// one the row keeps its country when the host is the same, and a changed
  /// host clears it, because that country is the exit learned for the host.
  ///
  /// A server that is the selection announces the move, so a connected tunnel
  /// can say the change applies on the next connection.
  Future<Result<ReplaceServerConfigResult, RepositoryFailure>>
  replaceServerConfig(
    int serverId,
    String text, {
    String? wireguardConfigName,
  }) => announcingMoves(() async {
    final server = await _findServer(serverId);
    if (server == null) return Err(ServerMissing(serverId));

    final provider = await _findProvider(server.providerId);
    if (provider == null) return Err(ProviderMissing(server.providerId));
    if (provider.kind != ProviderKind.manual) {
      return Err(ServerIsManaged(provider.name));
    }

    final parsed = await readConfigBlob(
      text,
      wireguardConfigName: wireguardConfigName,
    );
    if (parsed == null ||
        parsed.servers.length != 1 ||
        parsed.failures.isNotEmpty) {
      return Ok(_configThatCannotReplace(parsed));
    }

    final parsedServer = parsed.servers.single;
    var selected = false;
    final outcome = await _db.transaction<
      Result<ReplaceServerConfigResult, RepositoryFailure>
    >(() async {
      final current = await _findServer(serverId);
      if (current == null) return Err(ServerMissing(serverId));

      final rowWithLink =
          await (_db.select(_db.servers)
                ..where((row) => row.providerId.equals(current.providerId))
                ..where((row) => row.rawLink.equals(parsedServer.rawLink))
                ..limit(1))
              .getSingleOrNull();
      if (rowWithLink != null && rowWithLink.id != serverId) {
        return const Ok(ServerConfigDuplicate());
      }

      selected = await _serverIsSelected(serverId);

      final Value<String?> countryCode = switch (parsedServer.countryCode) {
        final String country => Value(country),
        null when current.host == parsedServer.host => const Value.absent(),
        null => const Value(null),
      };
      await _writeServer(
        serverId,
        _configOf(current, parsedServer).copyWith(countryCode: countryCode),
      );

      final updated = await _findServer(serverId);
      if (updated == null) return Err(ServerMissing(serverId));
      return Ok(ServerConfigReplaced(updated));
    });
    if (selected) _announceSelectionMoved();
    return outcome;
  });

  /// A list is not one config: more than one server is reported on its own,
  /// ahead of any line that failed. One server beside a failed line is
  /// unreadable, since storing the one would drop the rest. A blob the worker
  /// would not read is the same unread marker an add reports.
  ReplaceServerConfigResult _configThatCannotReplace(BlobParseResult? parsed) {
    if (parsed != null && parsed.servers.length > 1) {
      return ServerConfigSeveral(parsed.servers.length);
    }
    return ServerConfigUnreadable(
      parsed?.failures ??
          const [MalformedLink('<unreadable input>', 'not read')],
    );
  }

  Future<bool> _serverIsSelected(int serverId) async {
    final settings =
        await (_db.select(_db.appSettings)
          ..where((row) => row.id.equals(settingsRowId))).getSingleOrNull();
    return settings?.selectedServerId == serverId;
  }

  /// A subscription refresh diffs its response against the group by `rawLink`,
  /// then by [pairRefreshedServers]: a link in both keeps its row — id, ping history and sort index survive; a
  /// new link is appended after the current maximum; a link the response dropped
  /// is deleted, unless the tunnel is carrying it, when the row is marked
  /// [Servers.pendingRemoval] and kept. A dropped link that returns clears the
  /// mark. The predicate is passed rather than read off a field so the diff is
  /// testable without a live connection.
  ///
  /// A list that [mayBeCut] adds and changes servers and removes none, but for a
  /// link an earlier cut shortened. It adds while the subscription holds fewer
  /// than [maximumServers]. With [askedBefore], what the page listed a moment
  /// earlier, a server missing from both goes.
  Future<Result<void, RepositoryFailure>> refreshServers(
    int providerId,
    List<ParsedServer> servers, {
    required bool Function(SavedServer) isConnected,
    bool mayBeCut = false,
    List<ParsedServer>? askedBefore,
    int maximumServers = maximumAnsweredServers,
  }) => announcingMoves(
    () => _db.transaction<Result<void, RepositoryFailure>>(
      () => _replaceServers(
        providerId,
        servers,
        isConnected,
        mayBeCut: mayBeCut,
        askedBefore: askedBefore,
        maximumServers: maximumServers,
      ),
    ),
  );

  /// The subscription answered with no servers. Everything but a link the tunnel
  /// is carrying is removed, on the carve-out [refreshServers] applies.
  Future<Result<void, RepositoryFailure>> clearServers(
    int providerId, {
    required bool Function(SavedServer) isConnected,
  }) => refreshServers(providerId, const [], isConnected: isConnected);

  /// Each pair commits separately. A refresh or another engine may change
  /// either address between finding a pair and acquiring its write lock.
  Future<Result<void, RepositoryFailure>> joinSameAddress({
    String? at,
  }) => guardedWrite(() async {
    await _active.restored;
    if (_active.isLive) return const Ok(null);
    final target =
        at == null ? null : SubscriptionRepository.fetchedAddress(at);
    final oldest = <Uri, int>{};
    final rows = _db.select(_db.subscriptions)
      ..orderBy([(row) => OrderingTerm.asc(row.providerId)]);
    for (final row in await rows.get()) {
      final address = SubscriptionRepository.fetchedAddress(row.url);
      if (address == null || target != null && address != target) continue;
      final keep = oldest.putIfAbsent(address, () => row.providerId);
      if (keep == row.providerId) continue;
      final result = await announcingMoves<void>(() async {
        final change = JoinedSubscription._(row.providerId, keep);
        try {
          final committed = await _db.transaction(() async {
            // A headless refresh reads the stored session again under the lock.
            await _active.restored;
            if (_active.isLive) return false;
            final joined = await _SubscriptionJoin(
              _db,
              change,
            ).join(keep, row.providerId, address);
            if (_active.isLive) throw const _JoinDeferred();
            return joined;
          });
          if (committed) {
            _joins.add(change);
            _announceSelectionMoved();
          }
        } on _JoinDeferred {
          // A session or a route still needs both sets of ids.
        }
        return const Ok(null);
      });
      if (result is Err || _active.isLive) return result;
    }
    return const Ok(null);
  });

  /// Sweeps the rows a refresh could not delete because the tunnel was on them.
  /// Called once a session ends, so the carve-out does not outlive its reason.
  /// With [sessionEnded] false another session may be up, and what that one
  /// carries stays.
  Future<Result<void, RepositoryFailure>> dropPendingRemovals({
    bool sessionEnded = true,
  }) => announcingMoves(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final marked =
          await (_db.select(_db.servers)
            ..where((s) => s.pendingRemoval.equals(true))).get();
      final pending = [
        for (final row in marked)
          if (sessionEnded || !_active.carries(row)) row,
      ];
      for (final row in pending) {
        await _selectProviderAutoIfSelected(row);
      }
      await _deleteServers(pending.map((row) => row.id));
      await _moveUpdateRoute();
      await _settleFavouritesChoice(sessionEnded: sessionEnded);
      return const Ok(null);
    }),
  );

  /// Does what a session's end would have done when nothing here saw it: Android
  /// or a force stop ended the app with the VPN on, or the tile ended the session
  /// with no interface up. Called at a launch and before a start with no
  /// interface connects; what a session still up carries stays.
  Future<Result<void, RepositoryFailure>> settleUnseenSessionEnd() async {
    // A pending row can still have a listed twin with the same address.
    await joinSameAddress();
    return dropPendingRemovals(sessionEnded: false);
  }

  /// A server picked from Favourites that lost its star stays chosen and is
  /// read as picked from its own provider's group at once: it is the same
  /// server, so the running session is untouched. Favourites' Auto with nothing
  /// starred becomes Auto across all servers only once no session is live
  /// ([sessionEnded] says it just ended): a live one keeps the pool the engine
  /// was given. Runs in the transaction of the write that took the star or the
  /// server away, after the session's record is read back.
  Future<void> _settleFavouritesChoice({bool sessionEnded = false}) async {
    final settings =
        await (_db.select(_db.appSettings)
          ..where((s) => s.id.equals(settingsRowId))).getSingleOrNull();
    if (settings == null) return;
    if (!settings.selectedFavourites &&
        !settings.selectedServerFromFavourites) {
      return;
    }

    final favourite =
        _db.selectOnly(_db.servers)
          ..addColumns([_db.servers.id])
          ..where(_db.servers.favourite.equals(true))
          ..limit(1);
    if (settings.selectedFavourites) {
      if (!sessionEnded && _active.isLive) return;
      if (await favourite.getSingleOrNull() != null) return;
      await (_db.update(_db.appSettings)
        ..where((s) => s.id.equals(settingsRowId))).write(
        const AppSettingsCompanion(
          selectedFavourites: Value(false),
          selectedAllProviders: Value(true),
        ),
      );
      _announceSelectionMoved();
    } else if (settings.selectedServerFromFavourites) {
      final id = settings.selectedServerId;
      if (id != null) {
        favourite.where(_db.servers.id.equals(id));
        if (await favourite.getSingleOrNull() != null) return;
      }
      await (_db.update(_db.appSettings)
        ..where((s) => s.id.equals(settingsRowId))).write(
        const AppSettingsCompanion(selectedServerFromFavourites: Value(false)),
      );
      _announceSelectionMoved();
    }
  }

  Future<Result<void, RepositoryFailure>> _replaceServers(
    int providerId,
    List<ParsedServer> servers,
    bool Function(SavedServer) isConnected, {
    bool mayBeCut = false,
    List<ParsedServer>? askedBefore,
    required int maximumServers,
  }) async {
    final provider = await _findProvider(providerId);
    if (provider == null) return Err(ProviderMissing(providerId));
    final namedByProvider = provider.kind != ProviderKind.manual;
    if (namedByProvider) {
      final subscriptions = _db.subscriptions;
      await (_db.update(subscriptions)
        ..where((row) => row.providerId.equals(providerId))).write(
        SubscriptionsCompanion.custom(
          revision: subscriptions.revision + const Constant(1),
        ),
      );
    }

    final existing = await _readProviderServers(_db, providerId);
    // The cut may fall inside the last link and leave one that still reads.
    final cutShort = [
      if (mayBeCut)
        for (final row in existing)
          if (_isCutShort(row.rawLink, servers)) row.rawLink,
    ];
    if (cutShort.isNotEmpty) servers = servers.sublist(0, servers.length - 1);
    final incoming = {for (final server in servers) server.rawLink: server};
    final saved = [for (final row in existing) row.rawLink];
    final reworded =
        !namedByProvider
            ? const <String, String>{}
            : incoming.length <= _pairedInPlace
            ? pairRefreshedServers(saved, incoming.values)
            : await _pairOnWorker(saved, [...incoming.values]);
    var nextIndex = existing.fold<int>(
      -1,
      (max, s) => s.sortIndex > max ? s.sortIndex : max,
    );

    final updates = <int, ServersCompanion>{};
    final deletions = <int, SavedServer>{};
    for (final row in existing) {
      final fresh = incoming[row.rawLink] ?? incoming[reworded[row.rawLink]];
      if (fresh != null) {
        final name = namedByProvider ? fresh.name : row.name;
        final country =
            namedByProvider
                ? fresh.countryCode ??
                    (row.host == fresh.host ? row.countryCode : null)
                : row.countryCode;
        if (row.rawLink != fresh.rawLink ||
            row.protocol != fresh.protocol ||
            row.transport != fresh.transport ||
            row.host != fresh.host ||
            row.port != fresh.port ||
            row.name != name ||
            row.countryCode != country ||
            row.pendingRemoval) {
          updates[row.id] = _configOf(row, fresh).copyWith(
            name: Value(name),
            countryCode: Value(country),
            pendingRemoval: const Value(false),
          );
        }
      } else if (mayBeCut &&
          (askedBefore == null ||
              cutShort.contains(row.rawLink) ||
              listsServer(askedBefore, row.rawLink)) &&
          !incoming.keys.any((link) => link.startsWith(row.rawLink))) {
        continue;
      } else if (isConnected(row)) {
        if (!row.pendingRemoval) {
          updates[row.id] = const ServersCompanion(pendingRemoval: Value(true));
        }
      } else {
        deletions[row.id] = row;
      }
    }

    if (deletions.isNotEmpty) {
      final settings =
          await (_db.select(_db.appSettings)
            ..where((row) => row.id.equals(settingsRowId))).getSingleOrNull();
      if (deletions[settings?.selectedServerId] case final selected?) {
        await _selectProviderAutoIfSelected(selected);
      }
    }

    final known = {...existing.map((s) => s.rawLink), ...reworded.values};
    final addedAt = DateTime.now();
    final inserts = [
      for (final server in servers)
        if (known.add(server.rawLink))
          _newServer(providerId, server, ++nextIndex, addedAt),
    ];
    if (mayBeCut) {
      final room = maximumServers - (existing.length - deletions.length);
      inserts.length = room.clamp(0, inserts.length);
    }
    if (updates.isNotEmpty || deletions.isNotEmpty || inserts.isNotEmpty) {
      for (final portion in updates.entries.slices(_configWritePage)) {
        await _db.writeConfigRows(
          ConfigRowsChanged(
            serverIds: [for (final entry in portion) entry.key],
          ),
          () => _db.batch((batch) {
            for (final MapEntry(key: id, value: values) in portion) {
              batch.update(
                _db.servers,
                values,
                where: (row) => row.id.equals(id),
              );
            }
          }),
        );
        if (updates.length > _configWritePage) await nextStoredConfigPortion();
      }
      await _deleteServers(deletions.keys);
      await _insertServers(providerId, inserts);
      if (inserts.isNotEmpty) _announceSelectionMoved();
    }

    await _moveUpdateRoute();
    await _settleFavouritesChoice();
    return const Ok(null);
  }

  Future<void> _insertServers(
    int providerId,
    List<ServersCompanion> inserts, {
    List<SavedServer>? added,
  }) async {
    if (inserts.isEmpty) return;
    final maximumId = _db.servers.id.max();
    final latest = _db.selectOnly(_db.servers)..addColumns([maximumId]);
    var previous = (await latest.getSingle()).read(maximumId) ?? 0;
    for (final portion in inserts.slices(_configWritePage)) {
      final appended = <AppendedServers>[];
      await _db.writeConfigRows(
        ConfigRowsChanged(appended: appended),
        () async {
          await _db.batch((batch) => batch.insertAll(_db.servers, portion));
          final last =
              await _db
                  .customSelect('SELECT last_insert_rowid() AS id')
                  .getSingle();
          appended.add((after: previous, through: last.read<int>('id')));
        },
      );
      if (added != null) {
        added.addAll(await _readAppended(_db, appended.single));
      }
      previous = appended.single.through;
      if (inserts.length > _configWritePage) await nextStoredConfigPortion();
    }
  }

  Future<void> _deleteServers(Iterable<int> ids) async {
    for (final portion in ids.slices(_configWritePage)) {
      await _db.writeConfigRows(
        ConfigRowsChanged(serverIds: portion),
        () =>
            (_db.delete(_db.servers)
              ..where((row) => row.id.isIn(portion))).go(),
      );
      if (portion.length == _configWritePage) await nextStoredConfigPortion();
    }
  }

  /// What [row] takes from the config [server] was read from. A measurement of
  /// the previous endpoint says nothing about another.
  ServersCompanion _configOf(SavedServer row, ParsedServer server) {
    final measurement =
        row.host == server.host && row.port == server.port
            ? const Value<Never>.absent()
            : const Value(null);
    return ServersCompanion(
      rawLink: Value(server.rawLink),
      protocol: Value(server.protocol),
      transport: Value(server.transport),
      host: Value(server.host),
      port: Value(server.port),
      lastPingMs: measurement,
      lastPingAt: measurement,
      alive: measurement,
    );
  }

  ServersCompanion _newServer(
    int providerId,
    ParsedServer server,
    int sortIndex,
    DateTime addedAt,
  ) => ServersCompanion.insert(
    providerId: providerId,
    rawLink: server.rawLink,
    protocol: server.protocol,
    transport: Value(server.transport),
    name: server.name,
    host: server.host,
    port: server.port,
    countryCode: Value(server.countryCode),
    sortIndex: Value(sortIndex),
    addedAt: addedAt,
  );

  /// A server diff can be one part of a larger transaction.
  Future<Result<T, RepositoryFailure>> announcingMoves<T>(
    Future<Result<T, RepositoryFailure>> Function() write,
  ) async {
    if (_announcement != null) return write();
    final announcement = _Announcement();
    final result = await runZoned(
      () => guardedWrite(() async {
        await _restoredWhenFavouritesChosen();
        return write();
      }),
      zoneValues: {_announcementKey: announcement},
    );
    if (result is Ok) {
      if (announcement.selectionMoved) _selectionInputChanges.add(null);
      final reset = announcement.updateRouteReset;
      if (reset != null) _updateRouteResets.add(reset);
    }
    return result;
  }

  /// A choice resting on Favourites moves with a live session, so what the write
  /// asks of the session is asked of the real one: the record an earlier process
  /// left is read back first. Waited for before the write's transaction opens,
  /// since the read-back needs the store the transaction would hold.
  Future<void> _restoredWhenFavouritesChosen() async {
    final settings =
        await (_db.select(_db.appSettings)
          ..where((s) => s.id.equals(settingsRowId))).getSingleOrNull();
    if (settings == null) return;
    if (settings.selectedFavourites || settings.selectedServerFromFavourites) {
      await _active.restored;
    }
  }

  /// Called in the transaction that removed a server or a provider, once the
  /// rows are gone.
  Future<void> _moveUpdateRoute() async {
    final reset = await moveAbandonedUpdateRoute(_db);
    final announcement = _announcement;
    if (announcement != null) {
      announcement.updateRouteReset = reset ?? announcement.updateRouteReset;
    }
  }

  /// The server the user picked going away from its group leaves the pick on
  /// that group's Auto, rather than on nothing.
  Future<void> _selectProviderAutoIfSelected(SavedServer row) async {
    final moved = await (_db.update(_db.appSettings)..where(
      (s) => s.id.equals(settingsRowId) & s.selectedServerId.equals(row.id),
    )).write(
      AppSettingsCompanion(
        selectedServerId: const Value(null),
        selectedServerFromFavourites: const Value(false),
        selectedBalancerProviderId: Value(row.providerId),
      ),
    );
    if (moved > 0) _announceSelectionMoved();
  }

  /// Stores [countryCode], the country of a session's exit, on the server [id]
  /// while its link is still [rawLink]: a refresh that changed the link in the
  /// meantime, say by bringing a flag, is not overwritten.
  Future<Result<void, RepositoryFailure>> learnCountry(
    int id,
    String rawLink,
    String countryCode,
  ) => guardedWrite(() async {
    await _db.writeConfigRows(
      ConfigRowsChanged(serverIds: [id]),
      () => (_db.update(_db.servers)..where(
        (s) => s.id.equals(id) & s.rawLink.equals(rawLink),
      )).write(ServersCompanion(countryCode: Value(countryCode))),
    );
    return const Ok(null);
  });

  Future<void> _writeServer(int id, ServersCompanion values) =>
      _db.writeConfigRows(
        ConfigRowsChanged(serverIds: [id]),
        () =>
            (_db.update(_db.servers)
              ..where((s) => s.id.equals(id))).write(values),
      );

  Future<void> _writeProvider(int id, ProvidersCompanion values) =>
      _db.writeConfigRows(
        ConfigRowsChanged(providerIds: [id]),
        () =>
            (_db.update(_db.providers)
              ..where((row) => row.id.equals(id))).write(values),
      );

  /// A selection whose group has gone writes nothing and reports nothing: the
  /// pick it was stamped for has already been refused.
  Future<Result<void, RepositoryFailure>> markSelectionUsed(
    ServerSelection selection,
  ) => guardedWrite(() async {
    final providerId = switch (selection) {
      SelectedBalancer(group: ProviderGroupKey(:final providerId)) =>
        providerId,
      SelectedBalancer(group: FavouritesGroupKey()) => null,
      SelectedServer(:final serverId) =>
        (await _findServer(serverId))?.providerId,
      SelectedAllProviders() => null,
    };
    if (providerId == null) return const Ok(null);

    await _writeProvider(
      providerId,
      ProvidersCompanion(lastUsedAt: Value(DateTime.now())),
    );
    return const Ok(null);
  });

  /// Hands the row back so an undo can re-insert it unchanged.
  Future<Result<SavedServer, RepositoryFailure>> deleteServer(int serverId) =>
      announcingMoves(() async {
        final server = await _findServer(serverId);
        if (server == null) return Err(ServerMissing(serverId));
        await _active.restored;
        if (_active.carries(server)) return Err(ServerIsConnected(server.name));

        return _db.transaction<Result<SavedServer, RepositoryFailure>>(
          () async {
            await _deleteServers([serverId]);
            await _moveUpdateRoute();
            await _settleFavouritesChoice();
            return Ok(server);
          },
        );
      });

  /// The row goes back under its own id and sort index, so it lands where it
  /// was rather than at the end of the group.
  ///
  /// The checks and the insert share a transaction: a group dropped or the same
  /// link re-added between them would reach the caller as a constraint error
  /// rather than as one of these failures.
  Future<Result<void, RepositoryFailure>> restoreServer(SavedServer server) =>
      announcingMoves(
        () => _db.transaction<Result<void, RepositoryFailure>>(() async {
          final provider = await _findProvider(server.providerId);
          if (provider == null) return Err(ServerGroupMissing(server.name));
          if (await _holdsLink(server.providerId, server.rawLink)) {
            return Err(ServerAlreadyInGroup(server.name));
          }

          await _db.writeConfigRows(
            ConfigRowsChanged(serverIds: [server.id]),
            () => _db.into(_db.servers).insert(server.toCompanion(false)),
          );
          _announceSelectionMoved();
          return const Ok(null);
        }),
      );

  Future<Result<void, RepositoryFailure>> deleteProvider(
    int providerId, {
    bool onlyIfEmpty = false,
  }) => announcingMoves(() async {
    final provider = await _findProvider(providerId);
    if (provider == null) return Err(ProviderMissing(providerId));
    if (!provider.deletable) return Err(ProviderIsPermanent(provider.name));
    if (await _carriesConnection(providerId)) {
      return Err(ProviderIsConnected(provider.name));
    }

    return _db.transaction<Result<void, RepositoryFailure>>(() async {
      if (onlyIfEmpty && await subscriptionHasServers(_db, providerId)) {
        return const Ok(null);
      }
      final change = ConfigRowsChanged(providerIds: [providerId]);
      final children =
          _db.selectOnly(_db.servers)
            ..addColumns([_db.servers.id])
            ..where(_db.servers.providerId.equals(providerId))
            ..limit(_configWritePage);
      int removed;
      do {
        removed = await _db.writeConfigRows(
          change,
          () =>
              (_db.delete(_db.servers)
                ..where((row) => row.id.isInQuery(children))).go(),
        );
        if (removed == _configWritePage) await nextStoredConfigPortion();
      } while (removed == _configWritePage);
      await _db.writeConfigRows(
        change,
        () =>
            (_db.delete(_db.providers)
              ..where((row) => row.id.equals(providerId))).go(),
      );
      await _moveUpdateRoute();
      await _settleFavouritesChoice();
      return const Ok(null);
    });
  });

  Future<Result<void, RepositoryFailure>> renameProvider(
    int providerId,
    String name,
  ) => guardedWrite(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const Err(ProviderNameEmpty());

    final provider = await _findProvider(providerId);
    if (provider == null) return Err(ProviderMissing(providerId));
    if (provider.kind != ProviderKind.manual) {
      return Err(ProviderIsManaged(provider.name));
    }

    await _writeProvider(providerId, ProvidersCompanion(name: Value(trimmed)));
    return const Ok(null);
  });

  Future<Result<void, RepositoryFailure>> renameServer(
    int serverId,
    String name,
  ) => guardedWrite(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const Err(ServerNameEmpty());

    final server = await _findServer(serverId);
    if (server == null) return Err(ServerMissing(serverId));

    final provider = await _findProvider(server.providerId);
    if (provider == null) return Err(ProviderMissing(server.providerId));
    if (provider.kind != ProviderKind.manual) {
      return Err(ServerIsManaged(provider.name));
    }

    await _writeServer(serverId, ServersCompanion(name: Value(trimmed)));
    return const Ok(null);
  });

  /// Flips the server's mark in the store and returns the mark it now has, so
  /// quick taps made before the screen redrew all hold: each one reads the
  /// stored value, not the one the screen last drew.
  ///
  /// A server picked from Favourites that lost its star is picked from its own
  /// group at once; Favourites' Auto follows when no session is live, and at
  /// the session's end otherwise ([dropPendingRemovals]).
  Future<Result<bool, RepositoryFailure>> toggleServerFavourite(int serverId) =>
      announcingMoves(
        () => _db.transaction<Result<bool, RepositoryFailure>>(() async {
          final touched = await _db.writeConfigRows(
            ConfigRowsChanged(serverIds: [serverId]),
            () => _db.customUpdate(
              'UPDATE servers SET favourite = NOT favourite WHERE id = ?',
              variables: [Variable.withInt(serverId)],
              updates: {_db.servers},
              updateKind: UpdateKind.update,
            ),
          );
          if (touched == 0) return Err(ServerMissing(serverId));
          await _settleFavouritesChoice();
          return Ok((await _findServer(serverId))!.favourite);
        }),
      );

  /// Folds or unfolds a group in the advanced servers table.
  Future<Result<void, RepositoryFailure>> setProviderFolded(
    int providerId,
    bool folded,
  ) => guardedWrite(() async {
    final provider = await _findProvider(providerId);
    if (provider == null) return Err(ProviderMissing(providerId));

    await _writeProvider(providerId, ProvidersCompanion(folded: Value(folded)));
    return const Ok(null);
  });

  /// Stores [fingerprint] as given, with no check of the name: which engine
  /// carries the group is not known until the connect, which checks it against
  /// that engine's list.
  Future<Result<void, RepositoryFailure>> setFingerprint(
    int providerId,
    String? fingerprint,
  ) => guardedWrite(() async {
    final provider = await _findProvider(providerId);
    if (provider == null) return Err(ProviderMissing(providerId));

    await _writeProvider(
      providerId,
      ProvidersCompanion(fingerprint: Value(fingerprint)),
    );
    return const Ok(null);
  });

  /// Stores a run's results in one write, stamped with the time of the write.
  Future<Result<void, RepositoryFailure>> savePings(
    Iterable<ServerPing> pings,
  ) => guardedWrite(() async {
    final write = await _db.transaction(() async {
      final measuredAt = _clock();
      final write = ++_pingWrites;
      for (final portion in pings.slices(_configWritePage)) {
        await _db.writeConfigRows(
          ConfigRowsChanged(
            serverIds: [for (final ping in portion) ping.serverId],
            pingWrite: write,
          ),
          () => _db.batch((batch) {
            for (final ping in portion) {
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
          }),
        );
        if (portion.length == _configWritePage) await nextStoredConfigPortion();
      }
      return write;
    });
    if (write > _committedPingWrite) _committedPingWrite = write;
    return const Ok(null);
  });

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
    await _active.restored;
    final servers = await _readProviderServers(_db, providerId);
    return servers.any(_active.carries);
  }
}
