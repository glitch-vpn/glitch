// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/result.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/glitch_toggle.dart';
import '../../../../core/ui/tv_choice_level.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/repositories/repository_failure.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../data/updates/app_update_checker.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/announcement_switches.dart';
import '../notifications_section.dart';

class TvNoticeSettings extends ConsumerWidget {
  const TvNoticeSettings({
    required this.updates,
    required this.announcements,
    required this.scroll,
    required this.onAnnouncements,
    required this.onClear,
    super.key,
  });

  final FocusNode updates;
  final FocusNode announcements;
  final ScrollController scroll;
  final VoidCallback onAnnouncements;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final tokens = context.tokens;
    final icons = tokens.icons;
    final metrics = tokens.metrics;
    final clearBelow = TvLayout.lazyClearBelow * metrics.scale;
    final preferences = ref.watch(preferencesProvider).value;
    final appUpdates = preferences?.appUpdateChecks ?? true;
    final testVersions = offersTestVersions(
      chosen: preferences?.testVersions,
      running: ref.watch(appVersionProvider),
    );
    final summary = ref.watch(announcementsSummaryProvider);

    Future<void> write(
      Future<Result<void, RepositoryFailure>> Function(SettingsRepository)
      change,
    ) async {
      final report = repositoryFailureReporter(context);
      report(await change(ref.read(settingsRepositoryProvider)));
    }

    return TvSettingsLevel(
      above: t.notificationCentre.title,
      title: t.notificationCentre.settings,
      scroll: scroll,
      child: TvList(
        children: [
          TvSettingsRow(
            icon: icons.download,
            label: t.notification.channelUpdates,
            control: GlitchRowToggle(value: appUpdates),
            focusNode: updates,
            clearBelow: clearBelow,
            onSelect:
                () => write(
                  (repository) => repository.setAppUpdateChecks(!appUpdates),
                ),
          ),
          TvSettingsRow(
            icon: icons.download,
            label: t.settings.notifications.testVersions,
            control: GlitchRowToggle(value: testVersions),
            clearBelow: clearBelow,
            onSelect:
                () => write(
                  (repository) => repository.setTestVersions(!testVersions),
                ),
          ),
          if (summary.total > 0)
            TvSettingsRow(
              icon: icons.notifications,
              label: t.settings.announcementsSection,
              value: announcementsValue(t, summary),
              trail: GlitchRowTrail.link,
              focusNode: announcements,
              clearBelow: clearBelow,
              onSelect: onAnnouncements,
            ),
          SizedBox(height: metrics.spacingLg - 2 * metrics.spacing2xs),
          TvSettingsRow(
            icon: icons.clearAll,
            label: t.notificationCentre.clearAll,
            enabled: onClear != null,
            clearBelow: clearBelow,
            onSelect: onClear,
          ),
        ],
      ),
    );
  }
}
