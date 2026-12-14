// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:collection/collection.dart';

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
            links: List<String>.unmodifiable(
              source.servers.map((server) => server.rawLink),
            ),
          ),
      ]);

  final List<StoredLinkGroup> groups;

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

  void retain(StoredLinks? stored) {
    _links = {
      for (final group in stored?.groups ?? const <StoredLinkGroup>[])
        for (final link in group.links) link: _links[link],
    };
  }

  LinkParseResult parse(String rawLink) =>
      _links.containsKey(rawLink)
          ? _links[rawLink] ??= parseLink(rawLink)
          : parseLink(rawLink);
}

/// The rows a pool or route calculation needs, compared by the fields it reads.
final class StoredPoolSources {
  const StoredPoolSources(
    this.groups, {
    required this.favourites,
    required this.routeNames,
  });

  final List<ProviderWithServers> groups;
  final bool favourites;
  final bool routeNames;

  @override
  bool operator ==(Object other) {
    if (other is! StoredPoolSources ||
        favourites != other.favourites ||
        routeNames != other.routeNames ||
        groups.length != other.groups.length) {
      return false;
    }
    for (var index = 0; index < groups.length; index++) {
      final group = groups[index];
      final next = other.groups[index];
      if (group.provider.id != next.provider.id ||
          group.provider.fingerprint != next.provider.fingerprint ||
          group.servers.length != next.servers.length) {
        return false;
      }
      for (var row = 0; row < group.servers.length; row++) {
        final server = group.servers[row];
        final nextServer = next.servers[row];
        if (server.id != nextServer.id ||
            server.rawLink != nextServer.rawLink ||
            (favourites && server.favourite != nextServer.favourite) ||
            (routeNames && server.name != nextServer.name)) {
          return false;
        }
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(groups.length, favourites, routeNames);
}
