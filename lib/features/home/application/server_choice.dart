// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../../core/format/subscription_usage.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/sources/link_syntax.dart';

/// A server's name as it is drawn; a name that is nothing once clamped is
/// called by its address, as a link with no name is (`hostAndPort`).
String serverDisplayName(SavedServer server) {
  final name = displayedText(server.name);
  return name.isEmpty
      ? displayedText(hostAndPort(server.host, server.port))
      : name;
}

/// The provider's best ping, the one its row draws: the lowest of the servers
/// that were measured, or null when none was.
int? bestPingOf(List<SavedServer> servers) {
  final measured = [
    for (final server in servers)
      if (_measured(server.lastPingMs)) server.lastPingMs!,
  ];
  return measured.isEmpty ? null : measured.reduce((a, b) => a < b ? a : b);
}

/// K11 lists a provider's servers by ping, a server that was not measured
/// after every one that was; two with the same ping keep the store's order.
List<SavedServer> serversByPing(List<SavedServer> servers) {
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

/// Whether [server] answers a search typed into K10 or K11: each word of
/// [query] is part of its name (stored or drawn), protocol, transport or
/// country code.
bool serverMatchesQuery(SavedServer server, String query) {
  final words = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((word) => word.isEmpty);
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
