// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/shell_controller.dart';
import '../../../app/shell/shell_destination.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_interaction.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/vpn/windows_service_presence.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../application/kill_switch_row_focus.dart';
import '../application/settings_section.dart';
import 'kill_switch_on_dialog.dart';

/// Opens Settings on Connection and moves the keyboard onto the kill switch's
/// row. The ring is the one the keyboard draws, and it stays while the focus
/// does.
void openKillSwitchSetting(ProviderContainer container) {
  container
      .read(requestedSettingsSectionProvider.notifier)
      .request(SettingsSection.connection);
  container
      .read(shellControllerProvider.notifier)
      .select(ShellDestination.settings);
  container.read(killSwitchRowFocusProvider.notifier).point();
}

/// The Windows kill switch in Settings › Connection (K15). The toggle is what
/// event 601 says, applied at once in both directions. Where the service is
/// installed but not running, the toggle is locked off and the reason is the
/// row's second line. A portable copy has no row.
class WindowsKillSwitchRow extends ConsumerStatefulWidget {
  const WindowsKillSwitchRow({required this.simple, super.key});

  /// Simple keeps the one line under the label. Advanced leaves it to the
  /// term, except the reason while the service is not running.
  final bool simple;

  @override
  ConsumerState<WindowsKillSwitchRow> createState() =>
      _WindowsKillSwitchRowState();
}

class _WindowsKillSwitchRowState extends ConsumerState<WindowsKillSwitchRow> {
  final _focus = FocusNode(debugLabel: 'kill switch');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _takePoint());
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// A point asked for before this row was built, and one asked while it is
  /// on screen, both land here. The request is taken once, whether or not the
  /// row can hold the focus.
  void _takePoint() {
    if (!mounted || ref.read(killSwitchRowFocusProvider) == 0) return;
    if (_focus.context != null) {
      GlitchFocusVisibility.instance.showAlways();
      _focus.requestFocus();
      Scrollable.ensureVisible(_focus.context!);
    }
    ref.read(killSwitchRowFocusProvider.notifier).taken();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(killSwitchRowFocusProvider, (previous, next) {
      if (next == 0) return;
      WidgetsBinding.instance.addPostFrameCallback((_) => _takePoint());
    });

    final killSwitch = ref.watch(windowsKillSwitchProvider);
    if (!killSwitch.shown) return const SizedBox.shrink();

    final labels = context.t.settings.killSwitch;
    final unavailable = killSwitch.service == WindowsServicePresence.stopped;
    final description =
        unavailable
            ? labels.unavailable
            : widget.simple
            ? labels.windowsDescription
            : null;

    return GlitchSettingsRow(
      icon: context.tokens.icons.blocked,
      label: labels.title,
      description: description,
      focusNode: unavailable ? null : _focus,
      control:
          unavailable
              ? const GlitchToggle(value: false, enabled: false)
              : _KillSwitchToggle(on: killSwitch.on),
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

/// The row draws the one focus ring. The toggle inside it keeps the row's
/// hover and press and stays unfocused, so it does not draw a second ring.
class _KillSwitchToggle extends StatelessWidget {
  const _KillSwitchToggle({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final interaction = GlitchInteraction.of(context);
    return GlitchInteractionScope(
      interaction: GlitchInteraction(
        hovered: interaction.hovered,
        pressed: interaction.pressed,
        focused: false,
      ),
      child: GlitchRowToggle(value: on),
    );
  }
}
