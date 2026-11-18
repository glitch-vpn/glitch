// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/hotspot_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';

/// K15's Wi-Fi hotspot switch, Windows only: the toggler alone, since the
/// network, the block and the devices are the hotspot's screen, which the rail
/// shows while the switch is on. Where Windows gives no hotspot the toggler is
/// locked off and the reason is the row's second line.
class HotspotSwitchRow extends ConsumerWidget {
  const HotspotSwitchRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.t.hotspot;
    final enabled = ref.watch(hotspotSettingsProvider).value?.enabled ?? false;
    final unavailable =
        ref.watch(reportedHotspotProvider).availability?.unavailableReason;

    return GlitchSettingsRow(
      icon: context.tokens.icons.hotspot,
      label: labels.title,
      description:
          unavailable == null
              ? null
              : context.t.hotspotUnavailable(unavailable),
      control:
          unavailable == null
              ? GlitchRowToggle(value: enabled)
              : const GlitchToggle(value: false, enabled: false),
      onTap:
          unavailable == null
              ? () async {
                final report = repositoryFailureReporter(context);
                report(
                  await ref.read(hotspotServiceProvider).setEnabled(!enabled),
                );
              }
              : null,
    );
  }
}
