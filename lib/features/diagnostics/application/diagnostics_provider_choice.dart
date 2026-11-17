// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';

part 'diagnostics_provider_choice.g.dart';

/// The provider the user picked in the diagnostics wizard's first step, by id;
/// null until they pick.
@riverpod
class DiagnosticsProviderChoice extends _$DiagnosticsProviderChoice {
  @override
  int? build() => null;

  void choose(int providerId) => state = providerId;
}

/// The provider the step has picked: the user's pick, else the provider of the
/// stored selection, else the first with servers. Null when none has servers.
@riverpod
int? pickedDiagnosticsProvider(Ref ref) {
  final providers =
      ref.watch(providersWithServersProvider) ?? const <ProviderWithServers>[];
  bool listed(int id) => providers.any((group) => group.provider.id == id);

  final picked = ref.watch(diagnosticsProviderChoiceProvider);
  if (picked != null && listed(picked)) return picked;

  final inUse = switch (ref.watch(preferencesProvider).value?.selection) {
    SelectedServer(:final serverId) =>
      providers
          .where(
            (group) => group.servers.any((server) => server.id == serverId),
          )
          .firstOrNull
          ?.provider
          .id,
    SelectedBalancer(group: ProviderGroupKey(:final providerId)) => providerId,
    SelectedBalancer(group: FavouritesGroupKey()) ||
    SelectedAllProviders() ||
    null => null,
  };
  if (inUse != null && listed(inUse)) return inUse;
  return providers.firstOrNull?.provider.id;
}
