// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/untrusted_input.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';

part 'announcements.g.dart';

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
    required this.providerId,
    required this.providerName,
    required this.runs,
    required this.receivedAt,
    required this.unread,
  });

  final int providerId;
  final String providerName;
  final List<AnnouncementRun> runs;
  final DateTime? receivedAt;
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

/// What the centre lists: the announcements of the providers the user has not
/// switched off and whose card they have not removed, newest first.
@riverpod
List<Announcement> announcements(Ref ref) {
  final subscriptions = ref.watch(subscriptionsProvider).value ?? const {};

  final shown = [
    for (final subscription in subscriptions.values)
      if (subscription.announcementShown) subscription,
  ]..sort((a, b) {
    final byTime = _newestFirst(a.announceReceivedAt, b.announceReceivedAt);
    return byTime != 0 ? byTime : a.providerId.compareTo(b.providerId);
  });

  return [
    for (final subscription in shown)
      Announcement(
        providerId: subscription.providerId,
        providerName: displayedText(subscription.providerName),
        runs: announcementRuns(
          subscription.announce!,
          opens: subscription.announceLinkOpens,
        ),
        receivedAt: subscription.announceReceivedAt,
        unread: subscription.announceReading == AnnouncementReading.unread,
      ),
  ];
}

int _newestFirst(DateTime? a, DateTime? b) => switch ((a, b)) {
  (null, null) => 0,
  (null, _) => 1,
  (_, null) => -1,
  (final a?, final b?) => b.compareTo(a),
};

/// Whether the header's bell carries its dot: a listed announcement not read.
@riverpod
bool hasUnreadAnnouncement(Ref ref) =>
    ref.watch(announcementsProvider).any((announcement) => announcement.unread);

/// The moment the cards' times are counted from. The widgets read no clock, and
/// a test overrides this one.
@riverpod
DateTime announcementMoment(Ref ref) => DateTime.now();
