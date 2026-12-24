// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../db/app_database.dart' show SavedServer;
import '../repositories/active_connection.dart'
    show autoPoolSize, sessionPoolFor;
import '../repositories/config_repository.dart' show ProviderWithServers;
import '../repositories/server_selection.dart' show SelectedBalancer;
import '../server_choice.dart' show serversByPing;
import '../sources/link_parser.dart';
import 'engine_support.dart' show EngineMode;
import 'link_verdicts.dart' show LinkVerdicts;

/// The servers a diagnostics run checks. A provider of [autoPoolSize] servers
/// or fewer has all of them checked. A larger one has exactly [autoPoolSize]:
/// the server in use, when it is this provider's, then the servers Auto would
/// take, best ping first, then the provider's other servers in store order.
/// The other servers can still be useful in a report to the provider.
List<SavedServer> diagnosticsServersOf(
  ProviderWithServers provider, {
  required int? selectedServerId,
  required LinkParseResult Function(String rawLink) parse,
  Set<VpnEngine> available = const {},
  EngineMode mode = EngineMode.auto,
  LinkVerdicts verdicts = LinkVerdicts.empty,
  String? globalFingerprint,
}) {
  final servers = provider.servers;
  if (servers.length <= autoPoolSize) return servers;

  final pool = sessionPoolFor(
    SelectedBalancer.ofProvider(provider.provider.id),
    [provider],
    available: available,
    mode: mode,
    verdicts: verdicts,
    globalFingerprint: globalFingerprint,
    parse: parse,
  );

  final selected =
      servers.where((saved) => saved.id == selectedServerId).firstOrNull;
  final ranked = serversByPing([
    if (pool != null)
      for (final pooled in pool.servers)
        if (pooled.saved.id != selected?.id) pooled.saved,
  ]);
  final chosen = [
    if (selected != null) selected,
    ...ranked.take(autoPoolSize - (selected == null ? 0 : 1)),
  ];
  final chosenIds = {for (final saved in chosen) saved.id};
  final others = servers.where((saved) => !chosenIds.contains(saved.id));
  return [...chosen, ...others].take(autoPoolSize).toList();
}
