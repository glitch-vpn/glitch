// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_qr_code.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/utils/secret_clipboard.dart';
import '../../../i18n/translations.g.dart';
import '../application/hotspot_screen_state.dart';
import '../application/wifi_join_payload.dart';

/// HS7: «Share Wi-Fi», a drawer over the hotspot's screen with no footer. The
/// network's name and password stay on screen and are copied by the buttons.
Future<void> showHotspotShare(BuildContext context) => showGlitchPanel<void>(
  context,
  mode: context.shellMode,
  builder:
      (panel) => GlitchPanelContent(
        title: panel.t.hotspot.share,
        icon: panel.tokens.icons.shareNetwork,
        focusesField: false,
        body: const HotspotShareBody(),
      ),
);

/// The code that joins the network, centred, and under it one F19 block:
/// Network name and Password whole, each with copy.
class HotspotShareBody extends ConsumerWidget {
  const HotspotShareBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(hotspotScreenStateProvider);
    if (state == null) return const SizedBox.shrink();
    final tokens = context.tokens;
    final labels = context.t.hotspot;

    Widget copy(VoidCallback onPressed) => GlitchButton.icon(
      icon: tokens.icons.copy,
      semanticLabel: context.t.accessibility.copy,
      confirmsCopy: true,
      onPressed: onPressed,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        Center(
          child: GlitchQrCode(
            data: wifiJoinPayload(
              name: state.name,
              passphrase: state.passphrase,
            ),
          ),
        ),
        GlitchSettingsGroup(
          children: [
            GlitchSettingsValueRow(
              label: labels.name,
              actions: [
                copy(() => Clipboard.setData(ClipboardData(text: state.name))),
              ],
              child: Text(
                state.name,
                style: tokens.typography.body.copyWith(color: tokens.colors.fg),
              ),
            ),
            GlitchSettingsValueRow(
              label: labels.password,
              actions: [copy(() => copySecret(state.passphrase))],
              child: Text(
                state.passphrase,
                style: tokens.typography.code.copyWith(color: tokens.colors.fg),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
