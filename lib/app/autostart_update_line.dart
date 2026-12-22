// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/layout/shell_mode.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/glitch_button.dart';
import '../data/data_providers.dart';
import '../data/live_session.dart';
import '../features/notifications/application/notice_centre.dart';
import '../features/settings/application/autostart_row_found.dart';
import '../features/settings/application/settings_section.dart';
import '../i18n/translations.g.dart';
import 'shell/shell_controller.dart';
import 'shell/shell_destination.dart';
import 'system_start_readiness.dart';

/// Opens Settings on Connection with Start automatically found (GM6).
void openAutostartSetting(WidgetRef ref) {
  ref
      .read(requestedSettingsSectionProvider.notifier)
      .request(SettingsSection.connection);
  ref.read(autostartRowFoundProvider.notifier).show();
  ref.read(shellControllerProvider.notifier).select(ShellDestination.settings);
}

/// The update window's link (GM5). Settings lands on Connection with the row
/// found, and the window is gone. When the window was opened from the
/// notification centre, that centre is the route under the window and goes
/// with it: the found row is not left running under the drawer.
void openAutostartSettingFromUpdate(BuildContext context, WidgetRef ref) {
  final centreCoversSettings = ref.read(noticeCentreOpenProvider);
  openAutostartSetting(ref);
  final navigator = Navigator.of(context);
  navigator.pop();
  if (centreCoversSettings && navigator.canPop()) navigator.pop();
}

/// The install step's line over the buttons (GM4–GM7, TV160, TV161).
///
/// Nothing when the tunnel is down and a system start would not connect. On
/// the desktop the window does not say what a system start will do. A VPN that
/// runs while a proxy is chosen does not come back by itself on any of them:
/// the next start is the proxy's.
Widget? autostartInstallStatus(
  BuildContext context,
  WidgetRef ref, {
  required bool vpnConnected,
  required SystemStartReadiness? readiness,
}) {
  final proxyRuns = ref.watch(runningProxyProvider) != null;
  // A VPN that is up keeps its warning, including when the chosen mode is a
  // proxy the running session did not become.
  final vpnRuns = vpnConnected && !proxyRuns;
  final proxyChosen =
      ref.watch(preferencesProvider).value?.sessionProxy != null;
  if (!vpnRuns && (proxyRuns || proxyChosen)) return null;
  final mode = context.shellMode;
  final words = context.t.appUpdate;
  final tokens = context.tokens;
  final muted = tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg);
  if (proxyChosen) return Text(words.stopsDuringInstall, style: muted);
  if (mode == ShellMode.desktopSimple || mode == ShellMode.desktopAdvanced) {
    return vpnConnected ? Text(words.disconnects, style: muted) : null;
  }

  final connects = readiness?.connectsOnSystemStart ?? false;
  if (!vpnConnected) {
    if (!connects) return null;
    return Text(words.connectsAfterInstall, style: muted);
  }
  if (connects) return Text(words.disconnects, style: muted);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: tokens.metrics.spacing2xs,
    children: [
      Text(words.stopsDuringInstall, style: muted),
      if (mode.isTelevision)
        Text(
          words.autostartPath,
          style: tokens.typography.codeS.copyWith(
            color: tokens.colors.strongMuted,
          ),
        )
      else
        GlitchButton.link(
          label: context.t.settings.autostart.title,
          onPressed: () => openAutostartSettingFromUpdate(context, ref),
        ),
    ],
  );
}
