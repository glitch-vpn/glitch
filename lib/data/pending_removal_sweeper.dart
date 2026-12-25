// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'data_providers.dart';
import 'geo/geo_defaults.dart';

part 'pending_removal_sweeper.g.dart';

/// Runs `ConfigRepository.dropPendingRemovals` when a session ends, and when one
/// has taken another's place, which the status shows as connected, connecting
/// and connected again. At launch it settles a session whose end nothing saw.
/// Watched from the composition root; nothing else reads it.
@Riverpod(keepAlive: true)
void pendingRemovalSweeper(Ref ref) {
  final service = ref.watch(vpnServiceProvider);
  final configs = ref.watch(configRepositoryProvider);

  var last = service.status.status;
  var live = _sessionLive(last);
  var replaced = false;
  unawaited(configs.settleUnseenSessionEnd());
  final subscription = service.onStatusChanged.listen((update) {
    final nowLive = _sessionLive(update.status);
    // A store that will not answer is not surfaced out of a status listener;
    // the next session end sweeps again.
    if (live && !nowLive) {
      unawaited(configs.dropPendingRemovals());
    } else if (replaced && update.status == VpnStatus.connected) {
      unawaited(configs.dropPendingRemovals(sessionEnded: false));
    }
    replaced =
        update.status == VpnStatus.connecting &&
        (replaced || last == VpnStatus.connected);
    live = nowLive;
    last = update.status;
  });
  ref.onDispose(subscription.cancel);
}

bool _sessionLive(VpnStatus status) => switch (status) {
  VpnStatus.connecting ||
  VpnStatus.connected ||
  VpnStatus.disconnecting => true,
  VpnStatus.disconnected || VpnStatus.error => false,
};

/// Geo downloads outlive the rules that named them: a provider taking its
/// profile back, or a user editing a URL, leaves tens of megabytes on disk that
/// nothing points at. Swept once on the way up, so a withdrawal that landed in
/// the background does not keep its file until the next connect. The rules on the
/// files the app carries are judged again on the way.
@Riverpod(keepAlive: true)
void geoSourceSweeper(Ref ref) {
  final pipeline = ref.watch(geoPipelineProvider);
  final geo = ref.watch(geoRepositoryProvider);

  unawaited(
    Future(() async {
      // An update of the app brings its own files in another release.
      for (final file in builtInGeoFiles) {
        await geo.recheckRules(file.url);
      }
      await pipeline.pruneUnreferencedSources();
    }),
  );
}
