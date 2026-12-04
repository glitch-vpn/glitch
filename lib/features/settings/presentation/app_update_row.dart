// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/updates/app_update.dart';
import '../../../i18n/translations.g.dart';

/// What the update row says, and what its control does (K47).
enum AppUpdateRowPhase {
  upToDate,
  checking,
  available,
  security,
  failed,
  automaticOff,
}

/// The phase About's row is in. A waiting version outranks the others; a
/// failure and a check in flight come before the quiet states, and the switch
/// being off shows only while no check was asked for since the app started.
AppUpdateRowPhase appUpdateRowPhase({
  required AppUpdateState state,
  required WaitingVersion? waiting,
  required bool automaticChecks,
}) {
  if (state.checking) return AppUpdateRowPhase.checking;
  if (waiting != null) {
    return waiting.security
        ? AppUpdateRowPhase.security
        : AppUpdateRowPhase.available;
  }
  if (state.failed) return AppUpdateRowPhase.failed;
  if (!automaticChecks && !state.manualCheckMade) {
    return AppUpdateRowPhase.automaticOff;
  }
  return AppUpdateRowPhase.upToDate;
}

/// K47's row, About's first block: «App updates», the state as its second line
/// and, at the end, «Check now», or «What's new» once a newer version waits.
class AppUpdateGroup extends ConsumerWidget {
  const AppUpdateGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.t.settings.about.update;
    final colors = context.tokens.colors;
    final view = ref.watch(appUpdateViewProvider);
    final waiting = view.waiting;
    final phase = appUpdateRowPhase(
      state: view.state,
      waiting: waiting,
      automaticChecks: view.automaticChecks,
    );
    final notifier = ref.read(appUpdateProvider.notifier);

    final (line, color) = switch (phase) {
      AppUpdateRowPhase.upToDate => (words.upToDate, null),
      AppUpdateRowPhase.checking => (words.checking, null),
      AppUpdateRowPhase.available => (
        words.available(version: waiting!.version),
        colors.fg,
      ),
      AppUpdateRowPhase.security => (
        words.securityFix(version: waiting!.version),
        colors.warningFg,
      ),
      AppUpdateRowPhase.failed => (words.failed, colors.dangerFg),
      AppUpdateRowPhase.automaticOff => (words.off, null),
    };
    final opensWindow =
        phase == AppUpdateRowPhase.available ||
        phase == AppUpdateRowPhase.security;

    return GlitchSettingsGroup(
      children: [
        GlitchSettingsRow(
          icon: context.tokens.icons.download,
          label: context.t.notification.channelUpdates,
          description: line,
          descriptionColor: color,
          control: GlitchButton.secondary(
            label: opensWindow ? words.whatsNew : words.checkNow,
            size:
                context.shellMode.isDesktopScope
                    ? GlitchButtonSize.regular
                    : GlitchButtonSize.compact,
            onPressed:
                phase == AppUpdateRowPhase.checking
                    ? null
                    : opensWindow
                    ? notifier.showWindow
                    : notifier.checkNow,
          ),
        ),
      ],
    );
  }
}
