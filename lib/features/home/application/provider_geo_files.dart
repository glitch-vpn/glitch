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
import 'subscription_status.dart';

part 'provider_geo_files.g.dart';

/// The rules [providerId] delivered that wait for a geo file.
Set<int> _waitingRulesOf(GeoFileWaits waits, int providerId) => {
  for (final waiting in waits.rules)
    if (waiting.group.providerId == providerId) waiting.rule.id,
};

/// The addresses the rules of [providerId] wait for.
Set<String> geoAddressesAwaitedBy(GeoFileWaits? waits, int providerId) =>
    waits?.addressesOf(_waitingRulesOf(waits, providerId)) ?? const {};

/// The notes of K4 standing on a screen. Connect raises no toast of its own for
/// a provider's files while one of them says it.
@Riverpod(keepAlive: true)
Set<Object> standingGeoFilesNotes(Ref ref) => {};

/// What the rules of [providerId] wait for, null when their files are there or
/// a connect on the choice would not take them.
@riverpod
GeoFileWait? providerGeoFiles(Ref ref, int providerId) => ref.watch(
  geoFilesInUseProvider.select(
    (inUse) => inUse?.provider.id == providerId ? inUse?.wait : null,
  ),
);

/// The provider whose rules a connect on the choice would take and whose geo
/// files are not there. [pooled] says that the choice is a pool across
/// providers, so nothing that says it names the provider itself.
typedef GeoFilesInUse =
    ({ConfigProvider provider, bool pooled, GeoFileWait wait});

/// Whose geo files K4's note speaks of; null when the provider in use waits for
/// none, and under a pool of several providers, where no provider's rules apply.
@riverpod
GeoFilesInUse? geoFilesInUse(Ref ref) {
  final waiting = ref.watch(
    geoFileWaitsProvider.select(
      (state) =>
          state.value?.rules.any((wait) => wait.group.providerId != null) ??
          false,
    ),
  );
  final selection = ref.watch(
    homeControllerProvider.select((home) => home.selection),
  );
  if (!waiting || selection == null) return null;

  final pooled = selection.poolsAcrossProviders;
  final soleProviderId = pooled ? ref.watch(soleProviderOfPoolProvider) : null;
  final groups = ref.watch(serverGroupsProvider()).value ?? const [];
  final provider =
      pooled
          ? groups
              .map((group) => group.provider)
              .where((provider) => provider?.id == soleProviderId)
              .firstOrNull
          : selectionIn(groups, HomeState(selection: selection)).provider;
  if (provider == null) return null;
  // Home says that files come and not how much of them, so a download under way
  // reads the same from its first byte to its last.
  final wait = ref.watch(
    geoFileWaitsProvider.select((state) {
      final waits = state.value;
      final wait = waits?.ofRules(_waitingRulesOf(waits, provider.id));
      return wait is GeoFileComing ? const GeoFileComing(received: 0) : wait;
    }),
  );
  if (wait == null) return null;
  return (provider: provider, pooled: pooled, wait: wait);
}
