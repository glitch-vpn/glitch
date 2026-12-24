// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/failure_reporter.dart';
import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../../../data/repositories/server_selection.dart';
import '../application/empty_subscription.dart';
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

/// Whether a session runs or is coming up, which Home can always end, with no
/// server left in the list too.
bool watchSessionLive(WidgetRef ref) =>
    ref.watch(connectionPhaseProvider.select(_isLive));

/// Whether a press on Connect does anything. Over a subscription with no servers
/// there is nothing to connect, and nothing to add either.
bool watchConnectPressable(WidgetRef ref) =>
    watchSessionLive(ref) ||
    ref.watch(
      serverGroupsProvider().select(
        (groups) => emptySubscriptionOfHome(groups.value ?? const []) == null,
      ),
    );

/// Connects the selection as Home's Connect does, through the VPN disclosure
/// where the system's consent is not granted, and reports a failure.
Future<void> connectSelection(BuildContext context, WidgetRef ref) async {
  final report = connectFailureReporter(context);
  final result = await connectThroughDisclosure(context, ref);
  if (result != null) report(result);
}

/// The Connect a tile or shortcut press, or a launch, hands to the app when
/// Android has to ask for the consent: the selection connects, and nothing
/// else, so a tunnel that came up meanwhile is left alone. A cold start answers
/// while the stored selection is still being read, so the press waits for it.
Future<void> connectAsAskedByQuickAction(
  BuildContext context,
  WidgetRef ref,
) async {
  await ref.read(homeControllerProvider.notifier).selectionRestored;
  if (!context.mounted ||
      _sessionLive(ref) ||
      ref.read(homeControllerProvider).selection == null) {
    return;
  }
  await connectSelection(context, ref);
}

/// A pick in a list of servers, reported from the shell, which outlives the
/// panel [onPicked] closes.
Future<void> pickThroughDisclosure(
  BuildContext context,
  WidgetRef ref,
  ServerSelection selection, {
  VoidCallback? onPicked,
}) async {
  final report = connectFailureReporter(context);
  final result = await selectThroughDisclosure(
    context,
    ref,
    selection,
    onPicked: onPicked,
  );
  if (result != null) report(result);
}

bool _sessionLive(WidgetRef ref) => _isLive(ref.read(connectionPhaseProvider));

bool _isLive(ConnectionPhase phase) =>
    phase == ConnectionPhase.connected ||
    phase == ConnectionPhase.connecting ||
    phase == ConnectionPhase.switching;

/// Ends a connected tunnel or a connect in progress; false where there is
/// neither and a press has something else to do.
Future<bool> endLiveSession(WidgetRef ref) async {
  if (!_sessionLive(ref)) return false;
  await ref.read(homeControllerProvider.notifier).disconnect();
  return true;
}
