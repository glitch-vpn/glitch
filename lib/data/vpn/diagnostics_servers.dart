// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/app_database.dart' show SavedServer;
import '../repositories/active_connection.dart'
    show ConnectPool, PooledServer, asPoolLink, autoPoolOf, autoPoolSize;
import '../repositories/config_repository.dart' show ProviderWithServers;
import '../server_choice.dart' show serversByPing;
import '../sources/link_parser.dart';

/// The servers a diagnostics run checks. A provider of [autoPoolSize] servers
/// or fewer has all of them checked. A larger one has exactly [autoPoolSize]:
/// the server in use, when it is this provider's, then the servers Auto would
/// take, best ping first, then, where fewer can be ranked because
/// their links do not parse, the provider's others in their order. No server is
/// there twice. [parse] reads a link, so one parsed before is not parsed again.
List<SavedServer> diagnosticsServersOf(
  ProviderWithServers provider, {
  required int? selectedServerId,
  required LinkParseResult Function(String rawLink) parse,
}) {
  final servers = provider.servers;
  if (servers.length <= autoPoolSize) return servers;

  final pool = autoPoolOf(
    ConnectPool(
      providers: [provider.provider],
      servers: [
        for (final saved in servers)
          if (parse(saved.rawLink) case LinkParsed(:final server))
            PooledServer(saved: saved, parsed: asPoolLink(server)),
      ],
      xrayBalancerStrategy: null,
      mihomoBalancerStrategy: null,
      fingerprint: null,
    ),
  );

  final selected =
      servers.where((saved) => saved.id == selectedServerId).firstOrNull;
  final ranked = serversByPing([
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
