// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:isolate';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../server_choice.dart' show pingFailed;
import '../sources/link_parser.dart';
import 'config_repository.dart';

typedef StoredLinkGroup =
    ({int providerId, String? fingerprint, List<String> links});

final class StoredLinks {
  StoredLinks(List<ProviderWithServers> sources)
    : groups = List.unmodifiable([
        for (final source in sources)
          (
            providerId: source.provider.id,
            fingerprint: source.provider.fingerprint,
            links:
                _linksOf[source.servers] ??= List.unmodifiable(
                  source.servers.map((server) => server.rawLink),
                ),
          ),
      ]);

  final List<StoredLinkGroup> groups;
  static final _linksOf = Expando<List<String>>();

  @override
  bool operator ==(Object other) {
    if (other is! StoredLinks || groups.length != other.groups.length) {
      return false;
    }
    for (var index = 0; index < groups.length; index++) {
      final group = groups[index];
      final next = other.groups[index];
      if (group.providerId != next.providerId ||
          group.fingerprint != next.fingerprint ||
          !const ListEquality<String>().equals(group.links, next.links)) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => groups.length;
}

final class StoredLinkCache {
  var _links = <String, LinkParseResult?>{};
  var _ready = Future<void>.value();
  StoredLinks? _stored;

  /// Links a worker is parsing now; a later store holding them waits for that
  /// answer rather than asking again.
  final _parsing = <String>{};

  void retain(StoredLinks? stored) {
    if (identical(_stored, stored)) return;
    _stored = stored;
    final next = {
      for (final group in stored?.groups ?? const <StoredLinkGroup>[])
        for (final link in group.links) link: _links[link],
    };
    _links = next;
    final missing = [
      for (final entry in next.entries)
        if (entry.value == null && !_parsing.contains(entry.key)) entry.key,
    ];
    if (missing.length > storedConfigPortion) {
      onParses?.call(missing.length);
      _ready = Future.wait([_ready, _fillOnWorker(missing)]);
    }
  }

  Future<void> get ready => _ready;

  @visibleForTesting
  void Function(int linkCount)? onParses;

  /// What it parses lands in whatever store is held when it arrives, so a store
  /// that changed meanwhile keeps the links it still has.
  Future<void> _fillOnWorker(List<String> missing) async {
    _parsing.addAll(missing);
    try {
      final parsed = await _parseStoredLinks(missing);
      for (final portion in parsed.entries.slices(storedConfigPortion)) {
        _fill(portion);
        await nextStoredConfigPortion();
      }
    } on Object {
      for (final portion in missing.slices(storedConfigPortion)) {
        _fill([for (final link in portion) MapEntry(link, parseLink(link))]);
        await nextStoredConfigPortion();
      }
    } finally {
      _parsing.removeAll(missing);
    }
  }

  void _fill(Iterable<MapEntry<String, LinkParseResult>> parsed) {
    for (final entry in parsed) {
      if (_links.containsKey(entry.key)) _links[entry.key] ??= entry.value;
    }
  }

  LinkParseResult _parse(String rawLink) {
    onParses?.call(1);
    return parseLink(rawLink);
  }

  LinkParseResult parse(String rawLink) =>
      _links.containsKey(rawLink)
          ? _links[rawLink] ??= _parse(rawLink)
          : _parse(rawLink);
}

const storedConfigPortion = 512;

Future<void> nextStoredConfigPortion() => Future<void>.delayed(Duration.zero);

Future<Map<String, LinkParseResult>> _parseStoredLinks(List<String> links) =>
    Isolate.run(() => {for (final link in links) link: parseLink(link)});

/// The rows a pool or route calculation needs, compared by the fields it reads.
///
/// A pool larger than [poolCap] also compares last ping, because the cap ranks
/// by it. A smaller one compares only whether that ping failed, which is all
/// the engine of an Auto reads, so other ping saves leave a screen that watches
/// this value as it is.
final class StoredPoolSources {
  const StoredPoolSources(
    this.groups, {
    required this.favourites,
    required this.routeNames,
    required this.poolCap,
  });

  final List<ProviderWithServers> groups;
  final bool favourites;
  final bool routeNames;

  /// How many servers a balancing pool keeps. Last ping is compared only when
  /// the servers this value pools exceed it.
  final int poolCap;

  /// Whether the cap drops servers, so the ranking's ping is part of the value.
  /// A favourites pool ranks only its starred servers.
  bool get _capRanksByPing {
    var pooled = 0;
    for (final group in groups) {
      if (!favourites) {
        pooled += group.servers.length;
        if (pooled > poolCap) return true;
        continue;
      }
      for (final server in group.servers) {
        if (server.favourite && ++pooled > poolCap) return true;
      }
    }
    return false;
  }

  @override
  bool operator ==(Object other) {
    if (other is! StoredPoolSources ||
        favourites != other.favourites ||
        routeNames != other.routeNames ||
        poolCap != other.poolCap ||
        groups.length != other.groups.length) {
      return false;
    }
    final ranksByPing = _capRanksByPing;
    for (var index = 0; index < groups.length; index++) {
      final group = groups[index];
      final next = other.groups[index];
      if (group.provider.id != next.provider.id ||
          group.provider.fingerprint != next.provider.fingerprint ||
          group.servers.length != next.servers.length) {
        return false;
      }
      if (identical(group.servers, next.servers)) continue;
      for (var row = 0; row < group.servers.length; row++) {
        final server = group.servers[row];
        final nextServer = next.servers[row];
        if (server.id != nextServer.id ||
            server.rawLink != nextServer.rawLink ||
            (favourites && server.favourite != nextServer.favourite) ||
            (routeNames &&
                (server.name != nextServer.name ||
                    server.pendingRemoval != nextServer.pendingRemoval)) ||
            ((!favourites || server.favourite) &&
                (pingFailed(server) != pingFailed(nextServer) ||
                    (ranksByPing &&
                        server.lastPingMs != nextServer.lastPingMs)))) {
          return false;
        }
      }
    }
    return true;
  }

  @override
  int get hashCode {
    // A pool the cap leaves whole ignores ping, so two readings of it share a
    // hash however the pings moved.
    if (!_capRanksByPing) {
      return Object.hash(groups.length, favourites, routeNames, poolCap);
    }
    var hash = Object.hash(groups.length, favourites, routeNames, poolCap);
    for (final group in groups) {
      for (final server in group.servers) {
        if (favourites && !server.favourite) continue;
        hash = Object.hash(hash, server.id, server.lastPingMs);
      }
    }
    return hash;
  }
}
