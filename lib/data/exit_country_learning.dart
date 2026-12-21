// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'data_providers.dart';
import 'live_session.dart';
import 'repositories/active_connection.dart';
import 'sources/link_label.dart';
import 'sources/link_parser.dart';
import 'vpn/vpn_service.dart';

part 'exit_country_learning.g.dart';

/// Stores the exit's country, as the core's echo names it, on the saved server
/// carrying the session whenever its own link names no country. Watched from the
/// composition root; nothing else reads it.
///
/// Only an echo answer triggers it: after a balancer re-pick the live node is
/// the new pick while the answer held is still the previous pick's, until the
/// core's echo for the new pick arrives. A later answer replaces an earlier
/// country, so one that moves is followed; an answer naming none keeps it.
/// The country belongs to the link the session runs, so the update matches that
/// link and lands on nothing once the row holds another.
@Riverpod(keepAlive: true)
void exitCountryLearning(Ref ref) {
  final configs = ref.watch(configRepositoryProvider);
  // The link each server held when this session began to carry it. The live
  // row's link moves when the user edits that server, and the tunnel keeps
  // running the earlier one until the next connect.
  final carriedLinks = <int, String>{};

  ref.listen(liveConnectionProvider, (_, live) {
    switch (live) {
      case null:
        carriedLinks.clear();
      case LiveSavedServer(:final server):
        carriedLinks.putIfAbsent(server.id, () => server.rawLink);
      case LiveUnsavedServer() ||
          LiveBalancedPool() ||
          LiveUnreported() ||
          LiveUnconfirmed():
        break;
    }
  });

  void learn(ExternalAddresses addresses) {
    final country = addresses.country;
    if (country == null) return;

    final server = switch (ref.read(liveConnectionProvider)) {
      LiveSavedServer(:final server) => server,
      LiveUnsavedServer() ||
      LiveBalancedPool() ||
      LiveUnreported() ||
      LiveUnconfirmed() ||
      null => null,
    };
    if (server == null || _linkNamesCountry(server.rawLink)) return;

    final confirmedLink = ref
        .read(activeConnectionProvider)
        .confirmedSwitchLink(server.id);
    if (confirmedLink != null) carriedLinks[server.id] = confirmedLink;
    final link = _carriedLink(carriedLinks, server.id, server.rawLink);
    if (_linkNamesCountry(link)) return;

    unawaited(configs.learnCountry(server.id, link, country));
  }

  ExternalAddresses? reportedDuringSwitch;
  ref.listen(externalAddressesControllerProvider, (_, addresses) {
    if (ref.read(connectionPhaseProvider) == ConnectionPhase.switching) {
      reportedDuringSwitch = addresses;
    } else {
      scheduleMicrotask(() {
        if (ref.mounted &&
            identical(
              ref.read(externalAddressesControllerProvider),
              addresses,
            ) &&
            ref.read(connectionPhaseProvider) == ConnectionPhase.connected) {
          learn(addresses);
        }
      });
    }
  });
  ref.listen(connectionPhaseProvider, (_, phase) {
    if (phase == ConnectionPhase.switching) return;
    final addresses = reportedDuringSwitch;
    reportedDuringSwitch = null;
    if (phase == ConnectionPhase.connected && addresses != null) {
      learn(addresses);
    }
  });
}

/// The link the session runs for [serverId]. A name-only change of a link that
/// names no country is still that server, the way a refresh pairs one, so the
/// carried link follows the row. Any other change keeps the link the session
/// began with, and the country update then matches no row.
String _carriedLink(
  Map<int, String> carriedLinks,
  int serverId,
  String rawLink,
) {
  final carried = carriedLinks.putIfAbsent(serverId, () => rawLink);
  if (linkWithoutName(carried) != linkWithoutName(rawLink) ||
      _linkNamesCountry(carried)) {
    return carried;
  }
  carriedLinks[serverId] = rawLink;
  return rawLink;
}

/// Whether the flag the link carries in its name gives the server a country,
/// the reading that sets it when the link is added or refreshed.
bool _linkNamesCountry(String rawLink) => switch (parseLink(rawLink)) {
  LinkParsed(:final server) => server.countryCode != null,
  LinkFailed() => false,
};
