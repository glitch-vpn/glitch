// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/sources/link_parser.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/link_verdicts.dart';
import '../../../data/server_choice.dart';
import 'home_notifier.dart';

part 'auto_left_out.g.dart';

/// The servers a connect under [selection], Auto across all providers by
/// default, would leave out of [groups]: the links the engine that runs the pool
/// cannot carry. It is the connect's own decision ([narrowToEngine]) taken ahead
/// of it, so the picker and the table can name the servers before anyone
/// connects. [available] is empty while the build's engines are unknown, which
/// keeps every engine a candidate, as at connect.
List<SavedServer> serversLeftOutOfAuto(
  List<ProviderWithServers> groups, {
  required Set<VpnEngine> available,
  required EngineMode mode,
  required LinkVerdicts verdicts,
  String? globalFingerprint,
  ServerSelection selection = const SelectedAllProviders(),
}) => _rowsFor(
  groups,
  _leftOutIds(
    groups,
    available: available,
    mode: mode,
    verdicts: verdicts,
    globalFingerprint: globalFingerprint,
    selection: selection,
  ),
);

List<SavedServer> _rowsFor(List<ProviderWithServers> groups, Set<int> ids) =>
    ids.isEmpty
        ? const []
        : serversByPing([
          for (final group in groups)
            for (final server in group.servers)
              if (ids.contains(server.id)) server,
        ]);

Set<int> _leftOutIds(
  List<ProviderWithServers> groups, {
  required Set<VpnEngine> available,
  required EngineMode mode,
  required LinkVerdicts verdicts,
  required String? globalFingerprint,
  required ServerSelection selection,
  LinkParseResult Function(String) parse = parseLink,
}) {
  final pool = connectPoolFor(selection, groups, parse: parse);
  if (pool == null) return const {};
  final narrowed = narrowToEngine(
    pool,
    available: available,
    mode: mode,
    verdicts: verdicts,
    fingerprint: pool.fingerprint ?? globalFingerprint,
  );
  return {
    for (final pooled in narrowed?.leftOut ?? const <PooledServer>[])
      pooled.saved.id,
  };
}

/// What [autoLeftOut] hands the widgets. The provider's type is this class and
/// not a list of the store's rows, which the provider generator cannot spell
/// before the store's own code exists.
class LeftOutServers {
  const LeftOutServers(this.servers);

  final List<SavedServer> servers;

  @override
  bool operator ==(Object other) =>
      other is LeftOutServers &&
      const ListEquality<SavedServer>().equals(servers, other.servers);

  @override
  int get hashCode => servers.length;
}

@riverpod
LeftOutServers autoLeftOut(Ref ref) =>
    _leftOut(ref, const SelectedAllProviders());

/// What a group's Auto leaves out, once that Auto is the choice: the pool of a
/// group that spans providers is narrowed to one engine as Auto across all is,
/// and a provider's own is not, so it leaves nothing out.
@riverpod
LeftOutServers groupAutoLeftOut(Ref ref, GroupKey group) =>
    group.poolsAcrossProviders &&
            ref.watch(
                  homeControllerProvider.select(
                    (home) => home.selectedGroupAuto,
                  ),
                ) ==
                group
        ? _leftOut(ref, SelectedBalancer(group))
        : const LeftOutServers([]);

LeftOutServers _leftOut(Ref ref, ServerSelection selection) {
  final ids = ref.watch(leftOutServerIdsProvider(selection));
  if (ids.isEmpty) return const LeftOutServers([]);
  return ref.watch(
    configGroupsProvider.select(
      (groups) => LeftOutServers(_rowsFor(groups.value ?? const [], ids)),
    ),
  );
}

@riverpod
Set<int> leftOutServerIds(Ref ref, ServerSelection selection) {
  final groups =
      ref
          .watch(
            storedPoolSourcesProvider(
              favourites:
                  selection == const SelectedBalancer(GroupKey.favourites),
              // The engine leaves a link out by what it is, not by its ping.
              capped: false,
            ),
          )
          ?.groups;
  if (groups == null) return const {};
  final (mode, fingerprint) = ref.watch(
    preferencesProvider.select(
      (state) => (
        state.value?.engineMode ?? EngineMode.auto,
        state.value?.tlsFingerprint,
      ),
    ),
  );
  return _leftOutIds(
    groups,
    available: ref.watch(availableEnginesProvider).value ?? const {},
    mode: mode,
    verdicts: ref.watch(linkVerdictsProvider).value ?? LinkVerdicts.empty,
    globalFingerprint: fingerprint,
    selection: selection,
    parse: ref.watch(storedLinkCacheProvider).parse,
  );
}
