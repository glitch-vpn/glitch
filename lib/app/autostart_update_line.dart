// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/layout/shell_mode.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/glitch_button.dart';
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

/// The install step's line over the buttons (GM4–GM7, TV160, TV161).
///
/// Nothing when the tunnel is down and a start would not connect. On the
/// desktop the window does not say what a system start will do.
Widget? autostartInstallStatus(
  BuildContext context,
  WidgetRef ref, {
  required bool vpnConnected,
  required SystemStartReadiness? readiness,
}) {
  final mode = context.shellMode;
  final words = context.t.appUpdate;
  final tokens = context.tokens;
  final muted = tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg);
  if (mode == ShellMode.desktopSimple || mode == ShellMode.desktopAdvanced) {
    return vpnConnected ? Text(words.disconnects, style: muted) : null;
  }

  final restores = readiness?.startRestoresTunnel ?? false;
  final everyStart = readiness?.everyStartConnects ?? false;
  if (!vpnConnected) {
    if (!everyStart) return null;
    return Text(words.connectsAfterInstall, style: muted);
  }
  if (restores) return Text(words.disconnects, style: muted);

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
          onPressed: () {
            openAutostartSetting(ref);
            Navigator.of(context).pop();
          },
        ),
    ],
  );
}
