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
import '../../../data/updates/app_update.dart';
import '../../../data/updates/release_manifest.dart';

part 'notices.g.dart';

/// One item of the notification centre (K46): a provider's announcement, or a
/// notice the app wrote itself. [text] is the announcement's, markup and all
/// (`NoticeText` reads it), or a refusal's response; the other kinds' texts are made where they are drawn, from
/// [endsAt] and [version].
class NoticeEntry {
  const NoticeEntry({
    required this.noticeId,
    required this.kind,
    required this.arrivedAt,
    required this.unread,
    this.providerId,
    this.providerName = '',
    this.text,
    this.endsAt,
    this.endingDays = 1,
    this.version,
    this.releaseNotes,
    this.canUpdate = false,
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

  final String? text;
  final DateTime? endsAt;

  /// The days an ending notice counts, as the notice itself says.
  final int endingDays;
  final String? version;
  final String? releaseNotes;

  /// Whether a new-version card offers Update: only the newest known version
  /// when it is newer than the one running.
  final bool canUpdate;
  final bool security;
  final int? statusCode;

  /// Where Renew goes ([renewAddress]); null leaves the notice without it.
  final String? renewUrl;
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
  final runningVersion = ref.watch(appVersionProvider);
  final liveRelease = ref.watch(appUpdateProvider).release?.version;

  var newestKnown = liveRelease;
  for (final item in items) {
    final version = item.version;
    if (item.kind != NoticeKind.newVersion || version == null) continue;
    if (newestKnown == null || isNewerVersion(version, newestKnown)) {
      newestKnown = version;
    }
  }

  return [
    for (final item in items)
      NoticeEntry(
        noticeId: item.id,
        kind: item.kind,
        providerId: item.providerId,
        providerName: displayedText(item.providerName ?? ''),
        text: switch (item.text) {
          null => null,
          final text when item.kind == NoticeKind.announcement =>
            clampedForDisplay(text, maximum: maximumDocumentLine),
          final text => displayedText(text),
        },
        endsAt: item.endsAt,
        endingDays: item.endingDays,
        version: item.version,
        releaseNotes: item.releaseNotes,
        canUpdate:
            item.kind == NoticeKind.newVersion &&
            item.withdrawnAt == null &&
            item.version != null &&
            item.version == newestKnown &&
            isNewerVersion(item.version!, runningVersion),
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
