// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/format/announcement_age.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_inbox_card.dart';
import '../../../core/utils/open_url.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../application/announcements.dart';

/// Opens K30's centre from the header's bell: the F12 drawer on the desktop,
/// the F6 sheet on the phone. What it showed is read once it closes, so the
/// dots stay on the cards for as long as the centre is open.
Future<void> showNotificationCentre(BuildContext context, WidgetRef ref) async {
  final report = repositoryFailureReporter(context);

  await showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder:
        (_) => GlitchPanelContent(
          title: context.t.notificationCentre.title,
          focusesField: false,
          body: const NotificationCentreBody(),
        ),
  );

  final shown = ref.read(announcementsProvider);
  report(
    await ref.read(subscriptionRepositoryProvider).markAnnouncementsRead([
      for (final announcement in shown) announcement.providerId,
    ]),
  );
}

/// The centre's body: the announcements newest first, 12 apart; with none, one
/// line in `body` `muted-fg`.
class NotificationCentreBody extends ConsumerWidget {
  const NotificationCentreBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final announcements = ref.watch(announcementsProvider);

    if (announcements.isEmpty) {
      return Text(
        context.t.notificationCentre.empty,
        style: tokens.typography.body.copyWith(color: tokens.colors.mutedFg),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        for (final announcement in announcements)
          AnnouncementCard(
            key: ValueKey(announcement.providerId),
            announcement: announcement,
          ),
      ],
    );
  }
}

/// One provider's announcement: the provider's name over its text and the time
/// that text arrived. It has no action, since an announcement carries none.
class AnnouncementCard extends ConsumerWidget {
  const AnnouncementCard({required this.announcement, super.key});

  final Announcement announcement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final received = announcement.receivedAt;

    return GlitchInboxCard(
      title: announcement.providerName,
      body: [
        for (final run in announcement.runs)
          InboxTextPart(
            run.text,
            onOpen: run.link == null ? null : () => openExternalUrl(run.link!),
          ),
      ],
      time:
          received == null
              ? ''
              : announcementAge(
                received.toLocal(),
                ref.watch(announcementMomentProvider).toLocal(),
                translations,
              ),
      unread: announcement.unread,
      dismissLabel: translations.accessibility.close,
      onDismiss: () async {
        final report = repositoryFailureReporter(context);
        report(
          await ref
              .read(subscriptionRepositoryProvider)
              .dismissAnnouncement(announcement.providerId),
        );
      },
    );
  }
}
