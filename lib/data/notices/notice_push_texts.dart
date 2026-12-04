// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../repositories/notice_repository.dart';

/// The names the shade shows for the app's own notification channels. The VPN
/// status channel is the plugin's and is named by it.
class NoticeChannelNames {
  const NoticeChannelNames({
    required this.announcements,
    required this.subscriptionEnding,
    required this.appUpdates,
  });

  final String announcements;
  final String subscriptionEnding;
  final String appUpdates;
}

/// What a post says, in the language the user stored. Supplied where the
/// translations are read, so the data layer holds no copy of its own.
abstract interface class NoticePushTexts {
  NoticeChannelNames get channelNames;

  /// What the lock screen shows in place of a notice.
  String get lockScreenTitle;

  /// The title of the group summary over [count] notices in the shade.
  String summary(int count);

  /// A notice's title and its body as plain text.
  ({String title, String body}) of(NoticeItem notice);
}
