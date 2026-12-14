// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../data/vpn/windows_service_presence.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import 'kill_switch_on_dialog.dart';

/// The Windows kill switch in Settings › Connection (K15). The toggle is what
/// event 601 says, applied at once in both directions. Where the service is
/// installed but not running, the toggle is locked off and the reason is the
/// row's second line. A portable copy has no row.
class WindowsKillSwitchRow extends ConsumerWidget {
  const WindowsKillSwitchRow({required this.simple, super.key});

  /// Simple keeps the one line under the label. Advanced leaves it to the
  /// term, except the reason while the service is not running.
  final bool simple;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final killSwitch = ref.watch(windowsKillSwitchProvider);
    if (!killSwitch.shown) return const SizedBox.shrink();

    final labels = context.t.settings.killSwitch;
    final unavailable = killSwitch.service == WindowsServicePresence.stopped;
    final description =
        unavailable
            ? labels.unavailable
            : simple
            ? labels.windowsDescription
            : null;

    return GlitchSettingsRow(
      icon: context.tokens.icons.blocked,
      label: labels.title,
      description: description,
      control:
          unavailable
              ? const GlitchToggle(value: false, enabled: false)
              : GlitchRowToggle(value: killSwitch.on),
      onTap:
          unavailable
              ? null
              : () async {
                if (killSwitch.on) {
                  final answer =
                      await ref
                          .read(windowsKillSwitchProvider.notifier)
                          .turnOff();
                  if (!context.mounted) return;
                  reportTrafficBlockAnswer(context, answer);
                  return;
                }
                await showKillSwitchOnDialog(context);
              },
    );
  }
}
