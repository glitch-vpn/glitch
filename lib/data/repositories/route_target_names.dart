// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:collection/collection.dart';

import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../sources/link_parser.dart';
import 'route_target.dart';

/// The servers among [servers], one provider's, that the [written] name of a
/// routing profile stands for. A flag in the name is compared with the one in
/// the server's link, never with a country learned later. A name longer than a
/// server's is drawn matches nothing, and neither does a row waiting for its
/// removal: the provider took that server back.
List<SavedServer> serversNamed(
  String written,
  List<SavedServer> servers, {
  LinkParseResult Function(String) parse = parseLink,
}) {
  final names = _nameLookups[servers] ??= _NameLookup(servers);
  return names.answers[written] ??= names.find(written, parse);
}

/// Kept on the list, since every rule of a profile looks its names up in the
/// same one. A change to the servers arrives as a new list.
final _nameLookups = Expando<_NameLookup>();

class _NameLookup {
  _NameLookup(List<SavedServer> servers)
    : _byName = servers
          .whereNot((server) => server.pendingRemoval)
          .groupListsBy((server) => cleanedForDisplay(server.name));

  final Map<String, List<SavedServer>> _byName;

  /// What each written name was found to stand for.
  final answers = <String, List<SavedServer>>{};

  List<SavedServer> find(
    String written,
    LinkParseResult Function(String) parse,
  ) {
    final (:name, :countryCode) = splitCountryFlag(written);
    final sought = cleanedForDisplay(name);
    if (sought.isEmpty || sought.length > maximumDisplayedText) return const [];
    return [
      for (final server in _byName[sought] ?? const <SavedServer>[])
        if (countryCode == null ||
            _flagInLink(server.rawLink, parse) == countryCode)
          server,
    ];
  }
}

String? _flagInLink(String rawLink, LinkParseResult Function(String) parse) =>
    switch (parse(rawLink)) {
      LinkParsed(:final server) => server.countryCode,
      LinkFailed() => null,
    };

/// [target] with the servers its names stand for among [servers], its
/// provider's. A name one server has becomes that server, and each name of a
/// chain the first server that has it. A name several servers share stays a
/// name, and one no server has stays without a server.
RouteTarget withNamedServers(
  RouteTarget target,
  List<SavedServer> servers, {
  LinkParseResult Function(String) parse = parseLink,
}) {
  if (target.isNamedChain) {
    return RouteTarget.chain([
      for (final hop in target.hops)
        RouteHop(
          serverId:
              serversNamed(hop.label, servers, parse: parse).firstOrNull?.id,
          label: hop.label,
        ),
    ]);
  }
  if (target.kind != RuleTargetKind.providerName) return target;
  return switch (serversNamed(target.name, servers, parse: parse)) {
    [final only] => RouteTarget.server(serverId: only.id, name: only.name),
    _ => target,
  };
}
