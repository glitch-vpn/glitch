// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/ui/cause_notice.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../data/connect_cause.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show ConnectionMode;
import '../../../i18n/translations.g.dart';
import '../application/connect_steps.dart';
import '../application/home_notifier.dart';
import 'connect_press.dart';
import 'server_selection_panel.dart';

/// Why there is no VPN, for whichever Home draws it (K9), or null. Where
/// [serversOnPage] the way to another server is the page itself. Where the page
/// already says that there is no internet, of a subscription it can update,
/// [offlineSaidOnPage] keeps the connection from saying it a second time.
CauseWords? watchHomeCause(
  BuildContext context,
  WidgetRef ref, {
  required bool serversOnPage,
  bool offlineSaidOnPage = false,
}) {
  if (ref.watch(homeCollectingProvider)) return null;
  final cause = ref.watch(connectCauseProvider);
  if (cause == null || cause is NoNetwork && offlineSaidOnPage) return null;
  final press = switch (cause) {
    FailedConnect() => connectStepPress(
      cause,
      context,
      ref,
      serversOnPage: serversOnPage,
    ),
    NoNetwork() => null,
  };
  return CauseWords(
    title: cause.localized(context.t),
    action: switch (cause) {
      FailedConnect(:final step?) when press != null => CauseAction(
        label: step.localized(context.t),
        onPressed: press,
      ),
      _ => null,
    },
  );
}

/// Takes the step of [cause]. Null where it has none, or where the platform or
/// the page cannot.
VoidCallback? connectStepPress(
  FailedConnect cause,
  BuildContext context,
  WidgetRef ref, {
  required bool serversOnPage,
}) {
  final step = cause.step;
  // A television has its servers on the page, no page of VPN settings and the
  // VPN alone.
  if (step == null || context.shellMode.isTelevision) return null;
  return switch (step) {
    ConnectStep.changeServer =>
      serversOnPage ? null : () => unawaited(showServerSelection(context)),
    ConnectStep.vpnSettings =>
      () => unawaited(ref.read(systemKillSwitchProvider).openSettings()),
    ConnectStep.vpnMode =>
      () => unawaited(_connectIn(ConnectionMode.vpn, context, ref)),
    ConnectStep.proxyMode =>
      () => unawaited(_connectIn(ConnectionMode.proxy, context, ref)),
    ConnectStep.changePort ||
    ConnectStep.openRule ||
    ConnectStep.openInstalledCopy => switch (ref.read(
      connectStepsProvider,
    )[step]) {
      final take? => () => take(context, cause.failure),
      null => null,
    },
  };
}

Future<void> _connectIn(
  ConnectionMode chosenMode,
  BuildContext context,
  WidgetRef ref,
) async {
  final report = repositoryFailureReporter(context);
  final stored = await ref
      .read(settingsRepositoryProvider)
      .setConnectionMode(chosenMode);
  report(stored);
  if (stored is Err) return;
  // The press reads the mode from the preferences, which hear of it later.
  final chosen = Completer<void>();
  final watch = ref.listenManual(
    preferencesProvider.select((stored) => stored.value?.connectionMode),
    (_, mode) {
      if (mode == chosenMode && !chosen.isCompleted) chosen.complete();
    },
    fireImmediately: true,
  );
  await chosen.future;
  watch.close();
  if (context.mounted) await connectSelection(context, ref);
}
