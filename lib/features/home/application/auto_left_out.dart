// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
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
}) {
  final pool = connectPoolFor(selection, groups);
  if (pool == null) return const [];
  final narrowed = narrowToEngine(
    pool,
    available: available,
    mode: mode,
    verdicts: verdicts,
    fingerprint: pool.fingerprint ?? globalFingerprint,
  );
  if (narrowed == null) return const [];
  return serversByPing([for (final pooled in narrowed.leftOut) pooled.saved]);
}

/// What [autoLeftOut] hands the widgets. The provider's type is this class and
/// not a list of the store's rows, which the provider generator cannot spell
/// before the store's own code exists.
class LeftOutServers {
  const LeftOutServers(this.servers);

  final List<SavedServer> servers;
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
            ref.watch(homeControllerProvider).selectedGroupAuto == group
        ? _leftOut(ref, SelectedBalancer(group))
        : const LeftOutServers([]);

LeftOutServers _leftOut(Ref ref, ServerSelection selection) {
  final groups = ref.watch(configGroupsProvider).value;
  if (groups == null) return const LeftOutServers([]);
  final preferences = ref.watch(preferencesProvider).value;
  return LeftOutServers(
    serversLeftOutOfAuto(
      groups,
      available: ref.watch(availableEnginesProvider).value ?? const {},
      mode: preferences?.engineMode ?? EngineMode.auto,
      verdicts: ref.watch(linkVerdictsProvider).value ?? LinkVerdicts.empty,
      globalFingerprint: preferences?.tlsFingerprint,
      selection: selection,
    ),
  );
}
