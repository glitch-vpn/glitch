// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/geo/geo_file_waits.dart';
import 'home_notifier.dart';
import 'live_node.dart';

part 'provider_geo_files.g.dart';

/// The rules [providerId] delivered that wait for a geo file.
Set<int> _waitingRulesOf(GeoFileWaits waits, int providerId) => {
  for (final waiting in waits.rules)
    if (waiting.group.providerId == providerId) waiting.rule.id,
};

/// The addresses the rules of [providerId] wait for.
Set<String> geoAddressesAwaitedBy(GeoFileWaits? waits, int providerId) =>
    waits?.addressesOf(_waitingRulesOf(waits, providerId)) ?? const {};

/// What the rules of [providerId] wait for, null when their files are there.
/// Home says that files come and not how much of them, so a download under way
/// reads the same from its first byte to its last.
@riverpod
GeoFileWait? providerGeoFiles(Ref ref, int providerId) => ref.watch(
  geoFileWaitsProvider.select((state) {
    final waits = state.value;
    final wait = waits?.ofRules(_waitingRulesOf(waits, providerId));
    return wait is GeoFileComing ? const GeoFileComing(received: 0) : wait;
  }),
);

/// The provider in use whose geo files are not there. [amongSeveral] says that
/// the choice takes servers of several providers, so the note names this one.
typedef GeoFilesInUse =
    ({ConfigProvider provider, bool amongSeveral, GeoFileWait wait});

/// Whose geo files K4's line speaks of; null when the providers in use wait for
/// none. Of several it is one whose files did not come, then one whose files are
/// coming.
@riverpod
GeoFilesInUse? geoFilesInUse(Ref ref) {
  final groups = ref.watch(serverGroupsProvider()).value ?? const [];
  final selection = ref.watch(
    homeControllerProvider.select((home) => home.selection),
  );
  final home = HomeState(selection: selection);
  final amongSeveral = selection?.poolsAcrossProviders ?? false;
  final chosen = selectionIn(groups, home).provider;
  final providers = {
    if (chosen != null) chosen.id: chosen,
    if (amongSeveral)
      for (final group in groups)
        if (selection!.choosesEveryProvider || home.choiceIsIn(group))
          for (final member in group.members) member.owner.id: member.owner,
  };

  GeoFilesInUse? coming;
  for (final provider in providers.values) {
    final wait = ref.watch(providerGeoFilesProvider(provider.id));
    if (wait == null) continue;
    final found = (provider: provider, amongSeveral: amongSeveral, wait: wait);
    if (wait is! GeoFileComing) return found;
    coming ??= found;
  }
  return coming;
}
