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
import '../application/home_notifier.dart';
import 'connect_press.dart';
import 'server_selection_panel.dart';

/// Why there is no VPN, for whichever Home draws it (K9), or null. Where
/// [serversOnPage] the way to another server is the page itself.
CauseWords? watchHomeCause(
  BuildContext context,
  WidgetRef ref, {
  required bool serversOnPage,
}) {
  if (ref.watch(homeCollectingProvider)) return null;
  final cause = ref.watch(connectCauseProvider);
  if (cause == null) return null;
  final step = switch (cause) {
    NoNetwork() => null,
    FailedConnect(:final step) => step,
  };
  final press =
      step == null
          ? null
          : _pressFor(step, context, ref, serversOnPage: serversOnPage);
  return CauseWords(
    title: cause.localized(context.t),
    action:
        press == null
            ? null
            : CauseAction(label: step!.localized(context.t), onPressed: press),
  );
}

/// Null where the platform or the page cannot take the step.
VoidCallback? _pressFor(
  ConnectStep step,
  BuildContext context,
  WidgetRef ref, {
  required bool serversOnPage,
}) => switch (step) {
  ConnectStep.changeServer =>
    serversOnPage ? null : () => unawaited(showServerSelection(context)),
  // A television has no VPN settings page.
  ConnectStep.vpnSettings =>
    context.shellMode.isTelevision
        ? null
        : () => unawaited(ref.read(systemKillSwitchProvider).openSettings()),
  ConnectStep.vpnMode => () => unawaited(_connectAsVpn(context, ref)),
  ConnectStep.openInstalledCopy ||
  ConnectStep.changePort ||
  ConnectStep.openRule ||
  ConnectStep.proxyMode => null,
};

Future<void> _connectAsVpn(BuildContext context, WidgetRef ref) async {
  final report = repositoryFailureReporter(context);
  final stored = await ref
      .read(settingsRepositoryProvider)
      .setConnectionMode(ConnectionMode.vpn);
  report(stored);
  if (stored is Err) return;
  // The press reads the mode from here.
  await ref.read(preferencesProvider.future);
  if (context.mounted) await connectSelection(context, ref);
}
