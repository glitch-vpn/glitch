// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/connect_cause.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/vpn/vpn_service.dart';
import 'live_node.dart';

part 'connect_steps.g.dart';

({ConnectStep step, ({int serverId, int providerId})? subscription})
serverRecovery(List<ServerGroup> groups, {int? refreshedServerId}) {
  final servers = allServers(groups);
  if (servers.length > 1) {
    return (step: ConnectStep.changeServer, subscription: null);
  }
  if (servers.singleOrNull case final server?
      when server.id != refreshedServerId &&
          groupIn(
                groups,
                ProviderGroupKey(server.providerId),
              )?.kind.hasSubscription ==
              true) {
    return (
      step: ConnectStep.updateSubscription,
      subscription: (serverId: server.id, providerId: server.providerId),
    );
  }
  return (step: ConnectStep.addConfiguration, subscription: null);
}

/// The subscription update offered for the current failed connection.
@Riverpod(keepAlive: true)
class ServerRecoveryUpdate extends _$ServerRecoveryUpdate {
  Object? _attempt;

  @override
  ({int serverId, bool loading})? build() {
    ref.listen(standingConnectFailureProvider, (_, _) {
      _attempt = null;
      state = null;
    });
    return null;
  }

  /// [update] can end before the servers come: a download the kill switch held
  /// is let through by a later press, and `onUpdated` counts then too.
  Future<void> refresh(
    int serverId,
    Future<void> Function(VoidCallback onUpdated) update,
  ) async {
    if (state?.loading ?? false) return;
    final attempt = _attempt = Object();
    state = (serverId: serverId, loading: true);
    bool stands() => ref.mounted && identical(_attempt, attempt);
    try {
      await update(() {
        if (stands()) state = (serverId: serverId, loading: false);
      });
    } finally {
      if (stands() && (state?.loading ?? false)) state = null;
    }
  }
}

/// The steps from a failed connect that lead out of Home, where this device can
/// take them. Home never imports what they open: the app wires them
/// (`lib/app/connect_steps.dart`).
typedef ConnectSteps =
    Map<
      ConnectStep,
      void Function(BuildContext context, ConnectFailure failure)
    >;

@Riverpod(keepAlive: true)
ConnectSteps connectSteps(Ref ref) => const {};

/// Presses of the cause's button in the tray's menu, each a number of its own.
/// The shell takes the step, since most of them open something in the window.
@Riverpod(keepAlive: true)
class ConnectStepRequests extends _$ConnectStepRequests {
  @override
  int build() => 0;

  void ask() => state++;
}
