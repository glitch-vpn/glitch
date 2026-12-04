// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../features/notifications/presentation/tv_notification_centre.dart';
import '../features/settings/presentation/tv/tv_choice_levels.dart';
import '../features/settings/presentation/tv/tv_notice_settings.dart';
import 'app_update_window.dart';

TvNotificationCentre tvSettingsNotifications() => TvNotificationCentre(
  buildSettings: TvNoticeSettings.new,
  announcements: const TvAnnouncementsLevel(),
  onUpdate: (context, ref, entry) {
    if (entry.version case final version?) {
      unawaited(
        showAppUpdateWindowForNotice(
          context,
          ref,
          version: version,
          security: entry.security,
          storedNotes: entry.releaseNotes,
        ),
      );
    }
  },
);
