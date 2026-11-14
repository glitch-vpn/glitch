// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../application/announcement_switches.dart';

Future<void> _toggle(
  BuildContext context,
  WidgetRef ref,
  AnnouncementSwitch provider,
) async {
  final report = repositoryFailureReporter(context);
  report(
    await ref
        .read(subscriptionRepositoryProvider)
        .setAnnounceEnabled(provider.providerId, enabled: !provider.enabled),
  );
}

/// K30's switches: the Notifications section, one F19 block with a row per
/// provider with a subscription (48 on the phone, 40 on the desktop), a tap
/// anywhere on a row toggles it. Without a subscription nothing is drawn.
class AnnouncementSwitches extends ConsumerWidget {
  const AnnouncementSwitches({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(announcementSwitchesProvider);
    if (providers.isEmpty) return const SizedBox.shrink();

    return GlitchSection(
      title: context.t.settings.announcementsSection,
      children: [
        GlitchSettingsGroup(
          children: [
            for (final provider in providers)
              GlitchSettingsRow(
                key: ValueKey(provider.providerId),
                label: provider.providerName,
                control: GlitchRowToggle(value: provider.enabled),
                onTap: () => _toggle(context, ref, provider),
              ),
          ],
        ),
      ],
    );
  }
}
