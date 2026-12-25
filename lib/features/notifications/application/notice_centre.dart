// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/db/tables.dart';
import 'notices.dart';

part 'notice_centre.g.dart';

/// The date head an item stands under: today, the six days before it, then one
/// per calendar month.
enum NoticeDay { today, thisWeek, month }

class NoticeGroup {
  const NoticeGroup(this.day, this.month, this.entries);

  final NoticeDay day;

  /// The first of the month, for [NoticeDay.month].
  final DateTime? month;
  final List<NoticeEntry> entries;
}

/// Splits [entries], newest first, into their date groups in order. Both the
/// arrival times and [now] are local.
List<NoticeGroup> groupNotices(List<NoticeEntry> entries, DateTime now) {
  final today = DateTime.utc(now.year, now.month, now.day);
  final groups = <NoticeGroup>[];

  for (final entry in entries) {
    final arrived = entry.arrivedAt.toLocal();
    // Calendar days are counted between dates in UTC, which has no daylight
    // saving to make a day 23 or 25 hours long.
    final days =
        today
            .difference(DateTime.utc(arrived.year, arrived.month, arrived.day))
            .inDays;
    final (day, month) = switch (days) {
      <= 0 => (NoticeDay.today, null),
      < 7 => (NoticeDay.thisWeek, null),
      _ => (NoticeDay.month, DateTime(arrived.year, arrived.month)),
    };

    final last = groups.lastOrNull;
    if (last != null && last.day == day && last.month == month) {
      last.entries.add(entry);
    } else {
      groups.add(NoticeGroup(day, month, [entry]));
    }
  }
  return groups;
}

/// A provider with notices in the history, for the filter.
class NoticeProviderChoice {
  const NoticeProviderChoice(this.providerId, this.name);

  final int providerId;
  final String name;
}

/// The provider the centre is filtered to, null for All providers. Each opening
/// starts from All, so a forgotten filter does not hide what is new.
@riverpod
class NoticeFilter extends _$NoticeFilter {
  @override
  int? build() => null;

  void to(int? providerId) => state = providerId;
}

/// The providers with notices to filter by, by name.
@riverpod
List<NoticeProviderChoice> noticeProviderChoices(Ref ref) {
  final byId = <int, String>{};
  for (final entry in ref.watch(noticesProvider)) {
    final id = entry.providerId;
    if (id != null) byId[id] = entry.providerName;
  }
  return [for (final e in byId.entries) NoticeProviderChoice(e.key, e.value)]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}

/// The provider the list is filtered to: the chosen one while it still has
/// notices, else All providers, so clearing a provider's last notice never
/// leaves an empty list under a filter that names nobody.
@riverpod
int? activeNoticeFilter(Ref ref) {
  final chosen = ref.watch(noticeFilterProvider);
  final choices = ref.watch(noticeProviderChoicesProvider);
  return choices.any((choice) => choice.providerId == chosen) ? chosen : null;
}

/// What the filter shows: a provider's announcements and the notices about its
/// subscription; the app's version notice only under All providers.
@riverpod
List<NoticeEntry> shownNotices(Ref ref) {
  final entries = ref.watch(noticesProvider);
  final providerId = ref.watch(activeNoticeFilterProvider);
  if (providerId == null) return entries;
  return [
    for (final entry in entries)
      if (entry.kind != NoticeKind.newVersion && entry.providerId == providerId)
        entry,
  ];
}

/// The notice the centre goes to, until it has. It is kept while the centre
/// waits for a panel to close, or for its page to be built.
@Riverpod(keepAlive: true)
class RequestedNotice extends _$RequestedNotice {
  @override
  int? build() => null;

  /// Drops a filter that would hide the notice.
  void request(int noticeId) {
    final hidden = ref
        .read(shownNoticesProvider)
        .every((entry) => entry.noticeId != noticeId);
    if (hidden) ref.read(noticeFilterProvider.notifier).to(null);
    state = noticeId;
  }

  void clear() => state = null;
}

/// The notices the open centre has shown, which are read once it closes.
@riverpod
class NoticesSeen extends _$NoticesSeen {
  @override
  Set<int> build() {
    ref.listen(shownNoticesProvider, (_, shown) {
      state = {...state, for (final entry in shown) entry.noticeId};
    });
    return {for (final entry in ref.read(shownNoticesProvider)) entry.noticeId};
  }
}

/// Whether the centre is open, so the bell that opened it closes it.
@Riverpod(keepAlive: true)
class NoticeCentreOpen extends _$NoticeCentreOpen {
  @override
  bool build() => false;

  int _lastTurn = 0;

  /// Numbers a request to open, which takes the place of one still waiting for
  /// what stands over the page to go.
  int takeTurn() => ++_lastTurn;

  bool isLastTurn(int turn) => turn == _lastTurn;

  void opened() => state = true;

  void closed() => state = false;
}

/// Whether the TV notification history is on screen right now: mounted and on
/// the current route, so neither a sub-level nor a pushed screen covers it.
class TvNoticeHistoryPresence {
  bool Function()? _isShown;

  bool get isShown => _isShown?.call() ?? false;

  void attach(bool Function() isShown) => _isShown = isShown;

  void detach(bool Function() isShown) {
    if (_isShown == isShown) _isShown = null;
  }
}

@Riverpod(keepAlive: true)
TvNoticeHistoryPresence tvNoticeHistoryPresence(Ref ref) =>
    TvNoticeHistoryPresence();
