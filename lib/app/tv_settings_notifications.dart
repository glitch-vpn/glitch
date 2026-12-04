// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../features/notifications/presentation/tv_notification_centre.dart';
import '../features/settings/presentation/tv/tv_choice_levels.dart';
import '../features/settings/presentation/tv/tv_notice_settings.dart';

TvNotificationCentre tvSettingsNotifications() => const TvNotificationCentre(
  buildSettings: TvNoticeSettings.new,
  announcements: TvAnnouncementsLevel(),
);
