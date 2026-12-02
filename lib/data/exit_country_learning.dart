// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'data_providers.dart';
import 'live_session.dart';
import 'repositories/active_connection.dart';
import 'sources/link_parser.dart';

part 'exit_country_learning.g.dart';

/// Stores the exit's country, as the core's echo names it, on the saved server
/// carrying the session whenever its own link names no country. Watched from the
/// composition root; nothing else reads it.
///
/// Only an echo answer triggers it: after a balancer re-pick the live node is
/// the new pick while the answer held is still the previous pick's, until the
/// core's echo for the new pick arrives. A later answer replaces an earlier
/// country, so one that moves is followed; an answer naming none keeps it.
@Riverpod(keepAlive: true)
void exitCountryLearning(Ref ref) {
  final configs = ref.watch(configRepositoryProvider);

  ref.listen(externalAddressesControllerProvider, (_, addresses) {
    final country = addresses.country;
    if (country == null) return;

    final server = switch (ref.read(liveConnectionProvider)) {
      LiveSavedServer(:final server) => server,
      LiveUnsavedServer() ||
      LiveBalancedPool() ||
      LiveUnreported() ||
      null => null,
    };
    if (server == null || _linkNamesCountry(server.rawLink)) return;

    unawaited(configs.learnCountry(server.id, server.rawLink, country));
  });
}

/// Whether the flag the link carries in its name gives the server a country,
/// the reading that sets it when the link is added or refreshed.
bool _linkNamesCountry(String rawLink) => switch (parseLink(rawLink)) {
  LinkParsed(:final server) => server.countryCode != null,
  LinkFailed() => false,
};
