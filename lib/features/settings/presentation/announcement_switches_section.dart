// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../application/announcement_switches.dart';
import 'desktop_setting_rows.dart';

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

/// K30's switches on the desktop: the Notifications section under General's
/// rows, one 40 row per provider with a subscription, the toggler at the right
/// edge of the control column. Without a subscription nothing is drawn.
class DesktopAnnouncementSwitches extends ConsumerWidget {
  const DesktopAnnouncementSwitches({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(announcementSwitchesProvider);
    if (providers.isEmpty) return const SizedBox.shrink();

    final metrics = context.tokens.metrics;

    return Padding(
      padding: EdgeInsets.only(top: metrics.spacingLg),
      child: GlitchSection(
        title: context.t.settings.notificationsSection,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final provider in providers)
                DesktopSettingRow(
                  key: ValueKey(provider.providerId),
                  label: provider.providerName,
                  controlAlignment: Alignment.centerRight,
                  control: GlitchRowToggle(value: provider.enabled),
                  onTap: () => _toggle(context, ref, provider),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// K30's switches on the phone: one F19 block of 48 rows, a tap anywhere on a
/// row toggles it.
class PhoneAnnouncementSwitches extends ConsumerWidget {
  const PhoneAnnouncementSwitches({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(announcementSwitchesProvider);
    if (providers.isEmpty) return const SizedBox.shrink();

    return GlitchSection(
      title: context.t.settings.notificationsSection,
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
