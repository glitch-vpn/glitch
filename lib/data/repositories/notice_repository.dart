// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'repository_failure.dart';
import 'store_failure.dart';

/// How long before `expires_at` a subscription's ending is announced, longest
/// first, and the end itself. A notice fires for the first threshold crossed
/// since the expiry was last judged.
const endingThresholds = [Duration(days: 3), Duration(days: 1), Duration.zero];

/// How long the scheduler leaves a subscription between fetches on its own:
/// the user's choice, else the provider's, else [fallback]. A rejected one
/// waits longer, which the scheduler adds.
Duration refreshIntervalOf(Subscription row, {required Duration fallback}) {
  final hours = row.refreshIntervalHours ?? row.updateIntervalHours;
  return hours == null ? fallback : Duration(hours: hours);
}

const _refusedKey = 'refused';
const _paymentRequiredKey = 'payment-required';

/// One notice as the centre and the push read it. A projection rather than the
/// row, so the text of a provider that is switched off never reaches a widget
/// that only lists what is shown.
class NoticeItem {
  const NoticeItem({
    required this.id,
    required this.kind,
    required this.arrivedAt,
    this.providerId,
    this.providerName,
    this.text,
    this.releaseNotes,
    this.endsAt,
    this.version,
    this.security = false,
    this.statusCode,
    this.readAt,
    this.withdrawnAt,
    this.pushedAt,
  });

  final int id;
  final NoticeKind kind;
  final int? providerId;

  /// Null on a notice of the app's own.
  final String? providerName;
  final String? text;

  /// The notes a release notice kept, as `ReleaseManifest.storedNotes` wrote
  /// them; null on every other kind.
  final String? releaseNotes;
  final DateTime? endsAt;
  final String? version;
  final bool security;
  final int? statusCode;
  final DateTime arrivedAt;
  final DateTime? readAt;

  /// Set once the provider stopped saying it; the notice stays as history.
  final DateTime? withdrawnAt;
  final DateTime? pushedAt;

  bool get unread => readAt == null;

  /// The whole days left when an ending notice arrived, rounded up: it arrives
  /// at one of [endingThresholds], or later when the device was off.
  int get endingDays {
    final left = endsAt?.difference(arrivedAt) ?? Duration.zero;
    return max(1, (left.inMinutes / Duration.minutesPerDay).ceil());
  }
}

class NoticeRepository {
  NoticeRepository(this._db, {DateTime Function() clock = DateTime.now})
    : _clock = clock;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// What the centre lists, newest first: every notice not dismissed, leaving
  /// out a provider's announcements while the user has them switched off.
  Stream<List<NoticeItem>> watchVisible() => _joined()
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            if (_isVisible(row)) _item(row),
        ],
      )
      .reportingReadFailures();

  /// The newest release notice once, as [watchNewestVersion] gives it.
  Future<NoticeItem?> newestVersion() => watchNewestVersion().first;

  /// The newest release notice, dismissed or not: the centre may hide it, and
  /// the fact that a newer version is out stays.
  Stream<NoticeItem?> watchNewestVersion() =>
      (_joined(includeDismissed: true)
            ..where(_db.notices.kind.equals(NoticeKind.newVersion.name))
            ..limit(1))
          .watch()
          .map((rows) => rows.isEmpty ? null : _item(rows.first))
          .reportingReadFailures();

  /// Notices no push has been decided for: not dismissed, read or withdrawn.
  /// A provider's announcements while its switch is off are decided here, as
  /// not pushed, so an old text does not push when the switch comes back on.
  Future<List<NoticeItem>> unpushed() => guardedRead(
    () => _db.transaction(() async {
      final rows =
          await (_joined()..where(
                _db.notices.pushedAt.isNull() &
                    _db.notices.withdrawnAt.isNull() &
                    _db.notices.readAt.isNull() &
                    _db.notices.dismissedAt.isNull(),
              ))
              .get();
      final hidden = [
        for (final row in rows)
          if (!_isVisible(row)) row.readTable(_db.notices).id,
      ];
      await _decidePush(hidden);
      return [
        for (final row in rows)
          if (_isVisible(row)) _item(row),
      ];
    }),
  );

  /// Records that a push was posted, or decided against, for each of [ids].
  Future<Result<void, RepositoryFailure>> markPushed(Iterable<int> ids) =>
      guardedWrite(() async {
        await _decidePush(ids);
        return const Ok(null);
      });

  Future<void> _decidePush(Iterable<int> ids) async {
    await (_db.update(_db.notices)
          ..where((n) => n.id.isIn(ids) & n.pushedAt.isNull()))
        .write(NoticesCompanion(pushedAt: Value(_clock())));
  }

  /// Marks one notice read; one already read keeps its time.
  Future<Result<void, RepositoryFailure>> read(int id) =>
      guardedWrite(() async {
        await (_db.update(_db.notices)
              ..where((n) => n.id.equals(id) & n.readAt.isNull()))
            .write(NoticesCompanion(readAt: Value(_clock())));
        return const Ok(null);
      });

  /// Marks the notice of [version] read: its window was shown, so it was seen.
  Future<Result<void, RepositoryFailure>> readNewVersion(String version) =>
      guardedWrite(() async {
        await (_db.update(_db.notices)..where(
              (n) =>
                  n.kind.equals(NoticeKind.newVersion.name) &
                  n.version.equals(version) &
                  n.readAt.isNull(),
            ))
            .write(NoticesCompanion(readAt: Value(_clock())));
        return const Ok(null);
      });

  /// Marks every notice the centre lists as read.
  Future<Result<void, RepositoryFailure>> readAll() => guardedWrite(() async {
    await (_db.update(_db.notices)..where(
          (n) => n.readAt.isNull() & n.dismissedAt.isNull() & _listed(n),
        ))
        .write(NoticesCompanion(readAt: Value(_clock())));
    return const Ok(null);
  });

  /// Hides exactly the notices in [ids], read, in one transaction. The rows
  /// stay, so the same text is not new again; Clear all passes the ids it
  /// showed, so a notice that arrived since is not hidden unseen.
  Future<Result<void, RepositoryFailure>> dismiss(Iterable<int> ids) {
    final targets = ids.toList();
    return guardedWrite(
      () => _db.transaction<Result<void, RepositoryFailure>>(() async {
        final at = _clock();
        await (_db.update(_db.notices)
              ..where((n) => n.id.isIn(targets) & n.dismissedAt.isNull()))
            .write(NoticesCompanion(dismissedAt: Value(at)));
        await (_db.update(_db.notices)
              ..where((n) => n.id.isIn(targets) & n.readAt.isNull()))
            .write(NoticesCompanion(readAt: Value(at)));
        return const Ok(null);
      }),
    );
  }

  /// Brings back exactly the dismissed notices in [ids], as Undo after a clear
  /// does. They return read, as the dismissal left them.
  Future<Result<void, RepositoryFailure>> restore(Iterable<int> ids) =>
      guardedWrite(() async {
        await (_db.update(_db.notices)
              ..where((n) => n.id.isIn(ids) & n.dismissedAt.isNotNull()))
            .write(const NoticesCompanion(dismissedAt: Value(null)));
        return const Ok(null);
      });

  /// Takes the provider's announcement of a response: the standing text again
  /// changes nothing, another text withdraws the standing one and adds a new
  /// unread notice, and none withdraws it. Runs in the caller's transaction
  /// when there is one; a store error reaches the caller to report.
  Future<void> recordAnnouncement(
    int providerId,
    String? text, {
    required DateTime at,
  }) => _db.transaction(() async {
    final standing = await _standing(providerId, NoticeKind.announcement);
    if (standing.any((notice) => notice.body == text && text != null)) return;

    await _withdraw(providerId, NoticeKind.announcement, at);
    if (text == null) return;

    await _insert(
      kind: NoticeKind.announcement,
      providerId: providerId,
      dedupeKey: text,
      at: at,
      text: text,
    );
    await _pruneAnnouncements(providerId);
  });

  /// Judges a subscription's expiry against [endingThresholds] and notes the
  /// most severe one crossed: `expires_at − d` has come, and lies later than
  /// `expires_at_seen_at` plus the subscription's refresh interval. The seen
  /// time is when the expiry was first read (it moves only when the expiry
  /// does), and the interval is the scheduler's own, so a plan that renews on
  /// each refresh, whose expiry is always about a day ahead, never has a
  /// threshold fall later than the next fetch, and says nothing; a monthly plan
  /// says 3 days, 1 day and the end once each; one added 2 days before its end
  /// says 1 day and the end. Several missed thresholds make one notice, and a
  /// subscription never judged before only records the moment. The end itself
  /// adds no notice beside the one a 402 made ([recordEnded]). No network is
  /// involved, and a call that notes nothing writes nothing. With Subscription
  /// ending off the same judgement runs and only the notice is left out, so a
  /// threshold that passes meanwhile is not announced late when the switch comes
  /// on, and a later one still is.
  Future<Result<void, RepositoryFailure>> recordEnding(
    int providerId, {
    required DateTime now,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final row = await (_db.select(
        _db.subscriptions,
      )..where((s) => s.providerId.equals(providerId))).getSingleOrNull();
      if (row == null) return const Ok(null);

      final seen = row.expiresAtSeenAt;
      final end = row.expiresAt;
      if (seen == null) {
        await _setExpiryJudged(providerId, now);
        return const Ok(null);
      }
      if (end == null) return const Ok(null);

      final earliest = seen.add(
        refreshIntervalOf(row, fallback: defaultRefreshInterval),
      );
      final making = await _endingNoticesOn();
      for (final threshold in endingThresholds.reversed) {
        final due = end.subtract(threshold);
        if (now.isBefore(due) || !due.isAfter(earliest)) continue;

        final ended = threshold == Duration.zero;
        if (making && (!ended || !await _hasStandingRefusalToPay(providerId))) {
          await _insert(
            kind: ended
                ? NoticeKind.subscriptionEnded
                : NoticeKind.subscriptionEnding,
            providerId: providerId,
            dedupeKey: '${threshold.inDays}d@${end.toUtc().toIso8601String()}',
            at: now,
            endsAt: end,
          );
        }
        await _setExpiryJudged(providerId, now);
        break;
      }
      return const Ok(null);
    }),
  );

  /// Whether the provider's announcements are listed: its own switch and All
  /// providers are both on.
  Future<bool> _announcementsShown(int? providerId) async {
    final settings = await (_db.select(
      _db.appSettings,
    )..where((s) => s.id.equals(settingsRowId))).getSingleOrNull();
    if (settings?.announcementsEnabled == false) return false;
    if (providerId == null) return true;
    final subscription = await (_db.select(
      _db.subscriptions,
    )..where((s) => s.providerId.equals(providerId))).getSingleOrNull();
    return subscription?.announceEnabled == true;
  }

  Future<bool> _endingNoticesOn() async =>
      (await (_db.select(
            _db.appSettings,
          )..where((s) => s.id.equals(settingsRowId))).getSingleOrNull())
          ?.endingNotices ??
      true;

  /// Starts judging from [now] again: the expiry moved, so thresholds that lie
  /// behind it are not news.
  Future<void> restartEnding(int providerId, {required DateTime now}) =>
      _setExpiryJudged(providerId, now);

  /// The provider answered that payment is required, which is the end of the
  /// subscription. One notice stands until a response says otherwise, and none
  /// is added when the expiry date already made the notice of this end.
  Future<void> recordEnded(int providerId, {required DateTime at}) =>
      _db.transaction(() async {
        if (!await _endingNoticesOn()) return;
        final expiresAt =
            (await (_db.select(_db.subscriptions)
                      ..where((s) => s.providerId.equals(providerId)))
                    .getSingleOrNull())
                ?.expiresAt;
        final standing = await _standing(
          providerId,
          NoticeKind.subscriptionEnded,
        );
        final endNoted = standing.any(
          (notice) =>
              expiresAt != null &&
              notice.endsAt?.isAtSameMomentAs(expiresAt) == true,
        );
        if (endNoted) return;
        await _insert(
          kind: NoticeKind.subscriptionEnded,
          providerId: providerId,
          dedupeKey: _paymentRequiredKey,
          at: at,
        );
      });

  /// A response that does not require payment: a later 402 is news again.
  Future<void> clearEnded(int providerId, {required DateTime at}) =>
      _withdrawKey(
        providerId,
        NoticeKind.subscriptionEnded,
        _paymentRequiredKey,
        at,
      );

  /// A definitive refusal of an update (a 4xx other than 408 and 429): its
  /// status and the response's text, plain and cut. One notice stands while the
  /// subscription keeps failing; [clearUpdateRefused] ends the run.
  Future<void> recordUpdateRefused(
    int providerId, {
    required int statusCode,
    String? responseText,
    required DateTime at,
  }) => _db.transaction(() {
    final text = responseText == null
        ? ''
        : clampedForDisplay(
            _withoutMarkup(responseText),
            maximum: Notices.refusedTextLimit,
          );
    return _insert(
      kind: NoticeKind.updateRefused,
      providerId: providerId,
      dedupeKey: _refusedKey,
      at: at,
      text: text.isEmpty ? null : text,
      statusCode: statusCode,
    );
  });

  /// A successful update: a later refusal is a new notice.
  Future<void> clearUpdateRefused(int providerId, {required DateTime at}) =>
      _withdrawKey(providerId, NoticeKind.updateRefused, _refusedKey, at);

  /// A release of the app. The same version again changes nothing; a newer one
  /// withdraws the standing notice and takes its place.
  Future<Result<void, RepositoryFailure>> recordNewVersion(
    String version, {
    bool security = false,
    String? storedNotes,
    bool seen = false,
    required DateTime at,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final standing = await _standing(null, NoticeKind.newVersion);
      if (standing.any((notice) => notice.version == version)) {
        return const Ok(null);
      }

      await _withdraw(null, NoticeKind.newVersion, at);
      await _insert(
        kind: NoticeKind.newVersion,
        providerId: null,
        dedupeKey: version,
        at: at,
        text: storedNotes,
        version: version,
        security: security,
        readAt: seen ? at : null,
      );
      return const Ok(null);
    }),
  );

  /// Removes the release notice, once the version it names is installed.
  Future<Result<void, RepositoryFailure>> clearNewVersion() =>
      guardedWrite(() async {
        await (_db.delete(
          _db.notices,
        )..where((n) => n.kind.equals(NoticeKind.newVersion.name))).go();
        return const Ok(null);
      });

  /// An error page is markup: its text without the tags, and without the
  /// scripts and styles whose content is not text at all.
  static String _withoutMarkup(String html) =>
      html.replaceAll(_scriptOrStyle, ' ').replaceAll(_tag, ' ');

  static final _scriptOrStyle = RegExp(
    r'<(script|style)\b[^>]*>.*?</\1\s*>',
    caseSensitive: false,
    dotAll: true,
  );
  static final _tag = RegExp(r'<[^>]*>');

  Future<bool> _hasStandingRefusalToPay(int providerId) async =>
      (await _standing(
        providerId,
        NoticeKind.subscriptionEnded,
      )).any((notice) => notice.dedupeKey == _paymentRequiredKey);

  Future<void> _setExpiryJudged(int providerId, DateTime at) async {
    await (_db.update(_db.subscriptions)
          ..where((s) => s.providerId.equals(providerId)))
        .write(SubscriptionsCompanion(expiresAtSeenAt: Value(at)));
  }

  Future<List<Notice>> _standing(int? providerId, NoticeKind kind) =>
      (_db.select(_db.notices)..where(
            (n) =>
                n.kind.equals(kind.name) &
                n.withdrawnAt.isNull() &
                (providerId == null
                    ? n.providerId.isNull()
                    : n.providerId.equals(providerId)),
          ))
          .get();

  Future<void> _withdraw(int? providerId, NoticeKind kind, DateTime at) async {
    await (_db.update(_db.notices)..where(
          (n) =>
              n.kind.equals(kind.name) &
              n.withdrawnAt.isNull() &
              (providerId == null
                  ? n.providerId.isNull()
                  : n.providerId.equals(providerId)),
        ))
        .write(NoticesCompanion(withdrawnAt: Value(at)));
  }

  Future<void> _withdrawKey(
    int providerId,
    NoticeKind kind,
    String dedupeKey,
    DateTime at,
  ) async {
    await (_db.update(_db.notices)..where(
          (n) =>
              n.kind.equals(kind.name) &
              n.providerId.equals(providerId) &
              n.dedupeKey.equals(dedupeKey) &
              n.withdrawnAt.isNull(),
        ))
        .write(NoticesCompanion(withdrawnAt: Value(at)));
  }

  /// Insert or ignore: the unique index holds one standing notice per key, so
  /// a second writer adding the same notice adds nothing.
  Future<void> _insert({
    required NoticeKind kind,
    required int? providerId,
    required String dedupeKey,
    required DateTime at,
    String? text,
    DateTime? endsAt,
    String? version,
    bool security = false,
    int? statusCode,
    DateTime? readAt,
  }) async {
    // An announcement that arrives hidden is decided as not pushed now: nothing
    // listens to hidden notices, so it would push when the switch comes back on.
    final hidden =
        kind == NoticeKind.announcement &&
        !await _announcementsShown(providerId);
    await _db
        .into(_db.notices)
        .insert(
          NoticesCompanion.insert(
            kind: kind,
            providerId: Value(providerId),
            dedupeKey: dedupeKey,
            arrivedAt: at,
            pushedAt: Value(hidden ? at : null),
            body: Value(text),
            endsAt: Value(endsAt),
            version: Value(version),
            security: Value(security),
            statusCode: Value(statusCode),
            readAt: Value(readAt),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> _pruneAnnouncements(int providerId) async {
    final newest = _db.selectOnly(_db.notices)
      ..addColumns([_db.notices.id])
      ..where(
        _db.notices.kind.equals(NoticeKind.announcement.name) &
            _db.notices.providerId.equals(providerId),
      )
      ..orderBy([OrderingTerm.desc(_db.notices.id)])
      ..limit(Notices.announcementsPerProvider);
    await (_db.delete(_db.notices)..where(
          (n) =>
              n.kind.equals(NoticeKind.announcement.name) &
              n.providerId.equals(providerId) &
              n.withdrawnAt.isNotNull() &
              n.id.isNotInQuery(newest),
        ))
        .go();
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined({
    bool includeDismissed = false,
  }) =>
      (_db.select(_db.notices)..orderBy([
            (n) => OrderingTerm.desc(n.arrivedAt),
            (n) => OrderingTerm.desc(n.id),
          ]))
          .join([
            leftOuterJoin(
              _db.providers,
              _db.providers.id.equalsExp(_db.notices.providerId),
            ),
            leftOuterJoin(
              _db.subscriptions,
              _db.subscriptions.providerId.equalsExp(_db.notices.providerId),
            ),
            leftOuterJoin(
              _db.appSettings,
              _db.appSettings.id.equals(settingsRowId),
            ),
          ])
        ..where(
          includeDismissed
              ? const Constant(true)
              : _db.notices.dismissedAt.isNull(),
        );

  bool _isVisible(TypedResult row) =>
      row.readTable(_db.notices).kind != NoticeKind.announcement ||
      (row.readTableOrNull(_db.subscriptions)?.announceEnabled == true &&
          row.readTableOrNull(_db.appSettings)?.announcementsEnabled == true);

  NoticeItem _item(TypedResult row) {
    final notice = row.readTable(_db.notices);
    return NoticeItem(
      id: notice.id,
      kind: notice.kind,
      providerId: notice.providerId,
      providerName: row.readTableOrNull(_db.providers)?.name,
      text: notice.kind == NoticeKind.newVersion ? null : notice.body,
      releaseNotes: notice.kind == NoticeKind.newVersion ? notice.body : null,
      endsAt: notice.endsAt,
      version: notice.version,
      security: notice.security,
      statusCode: notice.statusCode,
      arrivedAt: notice.arrivedAt,
      readAt: notice.readAt,
      withdrawnAt: notice.withdrawnAt,
      pushedAt: notice.pushedAt,
    );
  }

  /// A notice the centre lists: any kind, except the announcements of a
  /// provider whose switch is off, and all of them while All providers is off.
  Expression<bool> _listed($NoticesTable n) =>
      n.kind.equals(NoticeKind.announcement.name).not() |
      (n.providerId.isInQuery(
            _db.selectOnly(_db.subscriptions)
              ..addColumns([_db.subscriptions.providerId])
              ..where(_db.subscriptions.announceEnabled.equals(true)),
          ) &
          existsQuery(
            _db.selectOnly(_db.appSettings)
              ..addColumns([_db.appSettings.id])
              ..where(_db.appSettings.announcementsEnabled.equals(true)),
          ));
}
