// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show ConnectionMode;
import '../../../data/live_session.dart';
import '../../../data/vpn/vpn_service.dart' show ConnectFailure;
import '../application/home_notifier.dart';
import '../application/live_node.dart';
import 'permission_flow.dart';
import 'server_selection_panel.dart';

/// What a press on Connect does: disconnects a live tunnel or ends a connect
/// in progress, connects the selection (after the VPN disclosure while the
/// system's consent has never been granted), asks to choose a server where there is
/// none, and offers the add flow where there is nothing to choose from.
Future<void> pressConnect(
  BuildContext context,
  WidgetRef ref, {
  required VoidCallback onAddConfig,

  /// Where a press with nothing selected leads; the picker where there is one.
  /// The television chooses on the page itself, so its Home passes its own.
  VoidCallback? onChooseServer,
}) async {
  if (await endLiveSession(ref) || !context.mounted) return;

  final home = ref.read(homeControllerProvider);
  final hasServers = anyServers(
    ref.read(serverGroupsProvider()).value ?? const [],
  );

  final restoring =
      ref.read(homeControllerProvider.notifier).restoringSelection;
  if (home.selection == null && !(hasServers && restoring)) {
    if (hasServers) {
      if (onChooseServer != null) {
        onChooseServer();
      } else {
        await showServerSelection(context);
      }
    } else {
      onAddConfig();
    }
    return;
  }
  await connectSelection(context, ref);
}

/// Connects the selection as Home's Connect does, through the VPN disclosure
/// where the system's consent is not granted, and reports a failure.
Future<void> connectSelection(
  BuildContext context,
  WidgetRef ref, {
  bool replace = false,
}) async {
  final report = connectFailureReporter(context);
  final result = await connectThroughDisclosure(context, ref, replace: replace);
  if (result != null) report(result);
}

/// The Connect a tile or shortcut press hands to the app when Android has to
/// ask for the consent: the selection connects, and nothing else, so a tunnel
/// that came up meanwhile is left alone. A cold start answers while the stored
/// selection is still being read, so the press waits for it.
Future<void> connectAsAskedByQuickAction(
  BuildContext context,
  WidgetRef ref,
) async {
  await ref.read(homeControllerProvider.notifier).selectionRestored;
  if (!context.mounted || ref.read(homeControllerProvider).selection == null) {
    return;
  }
  if (_sessionLive(ref)) {
    // A proxy left running after a refused change to the VPN still needs the
    // disclosure. A session already in the chosen mode is left alone.
    final running = ref.read(runningSessionModeProvider);
    final chosen = ref.read(preferencesProvider).value?.connectionMode;
    final proxyToVpn =
        running != null &&
        running != ConnectionMode.vpn &&
        chosen == ConnectionMode.vpn;
    if (!proxyToVpn) return;
    await connectSelection(context, ref, replace: true);
    return;
  }
  await connectSelection(context, ref);
}

/// A pick or a reconnect that can take the place of a running proxy. The
/// disclosure is [allowVpnStart]. Declining it leaves that proxy up.
Future<void> replaceThroughDisclosure(
  BuildContext context,
  WidgetRef ref,
  Future<Result<void, ConnectFailure>> Function() replace,
) async {
  final allowed = await allowVpnStart(
    context,
    ref,
    startsSession: _sessionLive(ref),
  );
  if (!context.mounted || allowed == null) return;
  final report = connectFailureReporter(context);
  if (allowed is Err) {
    report(allowed);
    return;
  }
  report(await replace());
}

bool _sessionLive(WidgetRef ref) {
  final phase = ref.read(connectionPhaseProvider);
  return phase == ConnectionPhase.connected ||
      phase == ConnectionPhase.connecting;
}

/// Ends a connected tunnel or a connect in progress; false where there is
/// neither and a press has something else to do.
Future<bool> endLiveSession(WidgetRef ref) async {
  if (!_sessionLive(ref)) return false;
  await ref.read(homeControllerProvider.notifier).disconnect();
  return true;
}
