// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';

import '../core/format/subscription_usage.dart';
import '../core/utils/untrusted_input.dart';
import 'db/app_database.dart';
import 'server_display_name.dart';
import 'repositories/subscription_repository.dart';

/// Told on every sort and scan of a server list, so a test can see that a
/// result window adds to neither: the rows read their own run, and the list
/// does not rebuild. Production leaves them null.
@visibleForTesting
void Function()? onServerListSort;

@visibleForTesting
void Function()? onServerListScan;

/// Told when the text a server is searched by is built.
@visibleForTesting
void Function()? onServerSearchText;

/// The provider's best ping, the one its row draws: the lowest of the servers
/// that were measured, or null when none was.
int? bestPingOf(Iterable<SavedServer> servers) {
  onServerListScan?.call();
  final measured = [
    for (final server in servers)
      if (_measured(server.lastPingMs)) server.lastPingMs!,
  ];
  return measured.isEmpty ? null : measured.reduce((a, b) => a < b ? a : b);
}

/// K11 lists a provider's servers by ping: every one that answered, then those
/// not measured, then those whose ping failed; two of a kind keep the store's
/// order.
List<SavedServer> serversByPing(List<SavedServer> servers) {
  onServerListSort?.call();
  final ranked =
      servers.indexed.toList()..sort((a, b) {
        final (indexA, serverA) = a;
        final (indexB, serverB) = b;
        final byPing = _pingRank(serverA).compareTo(_pingRank(serverB));
        return byPing != 0 ? byPing : indexA.compareTo(indexB);
      });
  return [for (final (_, server) in ranked) server];
}

const autoPingAge = Duration(hours: 6);

/// Keeps the caller's order. Without a clock the pool and its previews
/// count from the newest answer in the list.
List<SavedServer> recentlyAnswered(
  Iterable<SavedServer> servers, {
  DateTime? now,
  Duration age = autoPingAge,
}) {
  final answers = [
    for (final server in servers)
      if (server.alive == true && server.lastPingAt != null) server,
  ];
  if (answers.isEmpty) return answers;
  final latest =
      now ??
      answers
          .map((server) => server.lastPingAt!)
          .reduce((a, b) => a.isAfter(b) ? a : b);
  final since = latest.subtract(age);
  return answers..removeWhere((server) => server.lastPingAt!.isBefore(since));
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
  return words.every((_searchTextOf[server] ??= _searchText(server)).contains);
}

/// Whether a search finds any of [servers].
bool anyServerMatches(List<SavedServer> servers, List<String> words) {
  onServerListScan?.call();
  return servers.any((server) => serverMatchesQuery(server, words));
}

/// Each server's [_searchText], kept on the row: a list of thousands is matched
/// on every letter. A rename or a refresh arrives as a new row, and nothing in
/// the text depends on the language.
final _searchTextOf = Expando<String>();

String _searchText(SavedServer server) {
  onServerSearchText?.call();
  final name = server.name;
  // A word can be in the drawn name and not in the stored one only where a
  // character was dropped from it, where it was cut and ends in `…`, or where
  // nothing was left and the address is drawn. Cleaning every one of thousands
  // of names costs more than the rest.
  final drawnNameDiffers =
      name.trim().isEmpty ||
      name.length > maximumDisplayedText ||
      holdsUnsafeCharacter(name);
  return [
    name,
    if (drawnNameDiffers) serverDisplayName(server),
    server.protocol.label,
    server.protocol.name,
    server.transport,
    server.countryCode,
  ].nonNulls.join(' ').toLowerCase();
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

/// Whether the last ping of [server] is known to have failed. One that was
/// never measured has not.
bool pingFailed(SavedServer server) =>
    server.alive == false || (server.lastPingMs ?? 0) < 0;

bool _measured(int? milliseconds) => milliseconds != null && milliseconds >= 0;

int _pingRank(SavedServer server) =>
    pingFailed(server) ? 1 << 62 : server.lastPingMs ?? 1 << 61;
