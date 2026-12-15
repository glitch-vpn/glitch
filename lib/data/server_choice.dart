// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';

import '../core/format/subscription_usage.dart';
import 'db/app_database.dart';
import 'server_display_name.dart';
import 'repositories/subscription_repository.dart';

/// Told on every sort and scan of a server list, so a test can see that a
/// result window adds to neither: the rows read their own run, and the list
/// does not rebuild. Production leaves both null.
@visibleForTesting
void Function()? onServerListSort;

@visibleForTesting
void Function()? onServerListScan;

/// The provider's best ping, the one its row draws: the lowest of the servers
/// that were measured, or null when none was.
int? bestPingOf(List<SavedServer> servers) {
  onServerListScan?.call();
  final measured = [
    for (final server in servers)
      if (_measured(server.lastPingMs)) server.lastPingMs!,
  ];
  return measured.isEmpty ? null : measured.reduce((a, b) => a < b ? a : b);
}

/// K11 lists a provider's servers by ping, a server that was not measured
/// after every one that was; two with the same ping keep the store's order.
List<SavedServer> serversByPing(List<SavedServer> servers) {
  onServerListSort?.call();
  final ranked =
      servers.indexed.toList()..sort((a, b) {
        final (indexA, serverA) = a;
        final (indexB, serverB) = b;
        final byPing = _pingRank(
          serverA.lastPingMs,
        ).compareTo(_pingRank(serverB.lastPingMs));
        return byPing != 0 ? byPing : indexA.compareTo(indexB);
      });
  return [for (final (_, server) in ranked) server];
}

final _queryWhitespace = RegExp(r'\s+');

/// The words of a server search, lower case. Split once for a keystroke: a
/// match against every server must not split the query again.
List<String> queryWords(String query) {
  if (query.trim().isEmpty) return const [];
  return [
    for (final word in query.toLowerCase().split(_queryWhitespace))
      if (word.isNotEmpty) word,
  ];
}

/// Whether [server] answers a search typed into K10 or K11: each of [words]
/// is part of its name (stored or drawn), protocol, transport or country
/// code. An empty [words] matches every server.
bool serverMatchesQuery(SavedServer server, List<String> words) {
  if (words.isEmpty) return true;

  final haystack =
      [
        server.name,
        serverDisplayName(server),
        server.protocol.label,
        server.protocol.name,
        server.transport,
        server.countryCode,
      ].nonNulls.join(' ').toLowerCase();
  return words.every(haystack.contains);
}

/// What a subscription has used against its cap. A subscription that hides its
/// traffic, or none at all, has no cap to measure against.
SubscriptionUsage usageOf(SubscriptionWithProvider? subscription) {
  if (subscription == null || subscription.hideTraffic) {
    return const SubscriptionUsage(used: 0);
  }
  return SubscriptionUsage(
    used: (subscription.trafficUp ?? 0) + (subscription.trafficDown ?? 0),
    total: subscription.trafficTotal,
  );
}

bool _measured(int? milliseconds) => milliseconds != null && milliseconds >= 0;

int _pingRank(int? milliseconds) =>
    _measured(milliseconds) ? milliseconds! : 1 << 62;
