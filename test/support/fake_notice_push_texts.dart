// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn/data/notices/notice_push_texts.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';

/// Push texts that name a notice by its provider and say its stored text.
class FakeNoticePushTexts implements NoticePushTexts {
  @override
  NoticeChannelNames get channelNames => const NoticeChannelNames(
    announcements: 'Announcements',
    subscriptionEnding: 'Ending',
    appUpdates: 'Updates',
  );

  @override
  String get lockScreenTitle => 'Notice';

  @override
  String summary(int count) => '$count notices';

  @override
  ({String title, String body}) of(NoticeItem notice) => (
    title: notice.providerName ?? 'App',
    body: notice.text ?? '',
  );
}
