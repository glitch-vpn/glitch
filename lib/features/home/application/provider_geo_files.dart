// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/geo/geo_file_waits.dart';
import '../../../data/vpn/session_geo.dart';
import 'home_notifier.dart';

part 'provider_geo_files.g.dart';

/// What the line of [providerId] says of geo files: what a connect on the
/// choice would lack where all its servers are this provider's, null elsewhere.
@riverpod
GeoFileWait? providerGeoFiles(Ref ref, int providerId) => ref.watch(
  geoFilesInUseProvider.select(
    (inUse) => inUse?.provider?.id == providerId ? inUse?.wait : null,
  ),
);

/// The geo files that a connect on the choice would lack. [provider] is the one
/// all its servers are of, null for a pool of several. [ofProvider] says that
/// some of the files are that provider's, [ofOwn] that some are for the user's
/// own rules. [pooled] says that the choice is a pool across providers, so
/// nothing that says it names the provider itself.
typedef GeoFilesInUse =
    ({
      ConfigProvider? provider,
      bool pooled,
      bool ofProvider,
      bool ofOwn,
      GeoFileWait wait,
    });

/// What K4's note speaks of; null when no rule that a connect on the choice
/// would take waits for a file.
@riverpod
GeoFilesInUse? geoFilesInUse(Ref ref) {
  final waiting = ref.watch(
    geoFileWaitsProvider.select(
      (state) => state.value?.rules.isNotEmpty ?? false,
    ),
  );
  if (!waiting) return null;
  final scope = ref.watch(
    choiceScopeProvider(
      ref.watch(homeControllerProvider.select((home) => home.selection)),
    ),
  );
  if (scope == null) return null;

  final inUse = ref.watch(
    geoFileWaitsProvider.select((state) {
      final waits = state.value;
      if (waits == null) return null;
      final rules = waits.inForce(scope);
      final wait = waits.ofRules({
        for (final waiting in rules) waiting.rule.id,
      });
      if (wait == null) return null;
      return (
        ofProvider: rules.any((waiting) => waiting.group.providerId != null),
        ofOwn: rules.any((waiting) => waiting.group.providerId == null),
        // Home says that files come and not how much of them, so a download
        // under way reads the same from its first byte to its last.
        wait: wait is GeoFileComing ? const GeoFileComing(received: 0) : wait,
      );
    }),
  );
  if (inUse == null) return null;
  final groups = ref.watch(serverGroupsProvider()).value ?? const [];
  return (
    provider:
        groups
            .map((group) => group.provider)
            .where((provider) => provider?.id == scope.soleProviderId)
            .nonNulls
            .firstOrNull,
    pooled: ref.watch(
      homeControllerProvider.select(
        (home) => home.selection?.poolsAcrossProviders ?? false,
      ),
    ),
    ofProvider: inUse.ofProvider,
    ofOwn: inUse.ofOwn,
    wait: inUse.wait,
  );
}
