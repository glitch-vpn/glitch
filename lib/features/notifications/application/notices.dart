// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/time/clock.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/notice_repository.dart';
import '../../../data/repositories/subscription_repository.dart';

part 'notices.g.dart';

/// A run of an announcement's text: [link] is set for an address the provider
/// is allowed to send the user to.
class AnnouncementRun {
  const AnnouncementRun(this.text, {this.link});

  final String text;
  final String? link;
}

/// One item of the notification centre (K46): a provider's announcement, or a
/// notice the app wrote itself. [text] is the announcement's, or a refusal's
/// response; the other kinds' texts are made where they are drawn, from
/// [endsAt] and [version].
class NoticeEntry {
  const NoticeEntry({
    required this.noticeId,
    required this.kind,
    required this.arrivedAt,
    required this.unread,
    this.providerId,
    this.providerName = '',
    this.runs = const [],
    this.text,
    this.endsAt,
    this.endingDays = 1,
    this.version,
    this.security = false,
    this.statusCode,
    this.renewUrl,
  });

  final int noticeId;
  final NoticeKind kind;
  final DateTime arrivedAt;
  final bool unread;
  final int? providerId;

  /// Empty on a notice about the app.
  final String providerName;

  /// An announcement's text split at the addresses its subscription lets open.
  final List<AnnouncementRun> runs;
  final String? text;
  final DateTime? endsAt;

  /// The days an ending notice counts, as the notice itself says.
  final int endingDays;
  final String? version;
  final bool security;
  final int? statusCode;

  /// Where Renew goes ([renewAddress]); null leaves the notice without it.
  final String? renewUrl;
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

/// Where Renew goes: the provider's page when it is an http(s) address, else its
/// support address when that is one, else nowhere and the card has no action.
String? renewAddress(SubscriptionWithProvider? subscription) {
  for (final address in [subscription?.webPageUrl, subscription?.supportUrl]) {
    final uri = address == null ? null : Uri.tryParse(address.trim());
    if (uri != null &&
        uri.host.isNotEmpty &&
        (uri.isScheme('http') || uri.isScheme('https'))) {
      return address;
    }
  }
  return null;
}

/// What the centre lists before the filter: every notice not dismissed, newest
/// first.
@riverpod
List<NoticeEntry> notices(Ref ref) {
  final items = ref.watch(noticeItemsProvider).value ?? const [];
  final subscriptions = ref.watch(subscriptionsProvider).value ?? const {};

  return [
    for (final item in items)
      NoticeEntry(
        noticeId: item.id,
        kind: item.kind,
        providerId: item.providerId,
        providerName: displayedText(item.providerName ?? ''),
        runs:
            item.kind == NoticeKind.announcement && item.text != null
                ? announcementRuns(
                  item.text!,
                  opens:
                      (link) =>
                          subscriptions[item.providerId]?.announceLinkOpens(
                            link,
                          ) ??
                          false,
                )
                : const [],
        text: item.text == null ? null : displayedText(item.text!),
        endsAt: item.endsAt,
        endingDays: item.endingDays,
        version: item.version,
        security: item.security,
        statusCode: item.statusCode,
        arrivedAt: item.arrivedAt,
        unread: item.unread,
        renewUrl: renewAddress(subscriptions[item.providerId]),
      ),
  ];
}

/// Whether the header's bell carries its dot: a listed notice not read.
@riverpod
bool hasUnreadNotice(Ref ref) =>
    ref.watch(noticesProvider).any((notice) => notice.unread);

/// The moment the centre's dates and ages are counted from. The centre holds it
/// while it is open and drops it on closing, so each opening reads the clock
/// afresh.
@riverpod
DateTime noticeMoment(Ref ref) => ref.watch(clockProvider)();
