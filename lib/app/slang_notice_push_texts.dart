// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../core/format/day_and_month_name.dart';
import '../data/db/tables.dart';
import '../data/notices/notice_push_texts.dart';
import '../data/repositories/notice_repository.dart';
import '../i18n/translations.g.dart';

/// The words of a push in the language slang holds now, which the background
/// run sets from the stored locale before it posts.
class SlangNoticePushTexts implements NoticePushTexts {
  const SlangNoticePushTexts();

  @override
  NoticeChannelNames get channelNames => NoticeChannelNames(
    announcements: t.notification.channelAnnouncements,
    subscriptionEnding: t.notification.channelEnding,
    appUpdates: t.notification.channelUpdates,
  );

  @override
  String get lockScreenTitle => t.notificationCentre.private;

  @override
  String summary(int count) => t.notificationCentre.several(n: count);

  @override
  ({String title, String body}) of(NoticeItem notice) {
    final provider = notice.providerName ?? '';
    switch (notice.kind) {
      case NoticeKind.announcement:
        return (title: provider, body: notice.text ?? '');
      case NoticeKind.subscriptionEnding:
        final end = notice.endsAt;
        return (
          title: provider,
          body: t.notificationCentre.kind.ending.text(
            n: notice.endingDays,
            date: end == null ? '' : formatDayAndMonthName(end.toLocal(), t),
          ),
        );
      case NoticeKind.subscriptionEnded:
        return (title: provider, body: t.subscription.ended);
      case NoticeKind.updateRefused:
        return (title: provider, body: t.notificationCentre.kind.refused.text);
      case NoticeKind.newVersion:
        final version = notice.version ?? '';
        return notice.security
            ? (
              title: t.notificationCentre.kind.security.title,
              body: t.notificationCentre.kind.security.text(version: version),
            )
            : (
              title: t.notificationCentre.kind.version.title,
              body: t.notificationCentre.kind.version.text(version: version),
            );
    }
  }
}
