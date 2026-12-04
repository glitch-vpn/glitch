// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/time/clock.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/notice_repository.dart';

part 'notices.g.dart';

/// A run of an announcement's text: [link] is set for an address the provider
/// is allowed to send the user to.
class AnnouncementRun {
  const AnnouncementRun(this.text, {this.link});

  final String text;
  final String? link;
}

/// One provider's announcement as the notification centre lists it (K30).
class Announcement {
  const Announcement({
    required this.noticeId,
    required this.providerName,
    required this.runs,
    required this.receivedAt,
    required this.unread,
  });

  final int noticeId;
  final String providerName;
  final List<AnnouncementRun> runs;
  final DateTime receivedAt;
  final bool unread;
}

final _webAddress = RegExp(r'https?://\S+');
const _trailingPunctuation = '.,;:!?)]}»"\'';

/// Splits [text] at its web addresses. An address is live only where [opens]
/// says so; any other stays in the surrounding plain text, so the centre never
/// draws a link the user could not tell from a safe one.
List<AnnouncementRun> announcementRuns(
  String text, {
  required bool Function(String link) opens,
}) {
  final runs = <AnnouncementRun>[];
  final plain = StringBuffer();

  void flush() {
    if (plain.isEmpty) return;
    runs.add(AnnouncementRun(plain.toString()));
    plain.clear();
  }

  var cursor = 0;
  for (final match in _webAddress.allMatches(text)) {
    var end = match.end;
    while (end > match.start + 1 &&
        _trailingPunctuation.contains(text[end - 1])) {
      end--;
    }
    final link = text.substring(match.start, end);

    plain.write(text.substring(cursor, match.start));
    if (opens(link)) {
      flush();
      runs.add(AnnouncementRun(link, link: link));
    } else {
      plain.write(link);
    }
    cursor = end;
  }
  plain.write(text.substring(cursor));
  flush();
  return runs;
}

/// The notices the repository lists: every one not dismissed, newest first.
@riverpod
Stream<List<NoticeItem>> noticeItems(Ref ref) =>
    ref.watch(noticeRepositoryProvider).watchVisible();

/// What the centre lists: the announcements among the notices, with the links
/// each provider's subscription lets open. The other kinds have no card yet.
@riverpod
List<Announcement> notices(Ref ref) {
  final items = ref.watch(noticeItemsProvider).value ?? const [];
  final subscriptions = ref.watch(subscriptionsProvider).value ?? const {};

  return [
    for (final item in items)
      if (item.kind == NoticeKind.announcement && item.text != null)
        Announcement(
          noticeId: item.id,
          providerName: displayedText(item.providerName ?? ''),
          runs: announcementRuns(
            item.text!,
            opens:
                (link) =>
                    subscriptions[item.providerId]?.announceLinkOpens(link) ??
                    false,
          ),
          receivedAt: item.arrivedAt,
          unread: item.unread,
        ),
  ];
}

/// Whether the header's bell carries its dot: a listed notice not read.
@riverpod
bool hasUnreadNotice(Ref ref) =>
    ref.watch(noticesProvider).any((notice) => notice.unread);

/// The moment the cards' times are counted from.
@riverpod
DateTime noticeMoment(Ref ref) => ref.watch(currentMomentProvider);
