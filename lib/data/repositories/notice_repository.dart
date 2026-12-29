// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'repository_failure.dart';
import 'store_failure.dart';

const _refusedKey = 'refused';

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
    this.version,
    this.security = false,
    this.statusCode,
    this.refusalReason,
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
  final String? version;
  final bool security;
  final int? statusCode;

  /// Why the provider refused the update, where its answer said.
  final RefusalReason? refusalReason;
  final DateTime arrivedAt;
  final DateTime? readAt;

  /// Set once the provider stopped saying it; the notice stays as history.
  final DateTime? withdrawnAt;
  final DateTime? pushedAt;

  bool get unread => readAt == null;

  NoticeItem withRefusalReason(RefusalReason? refusalReason) => NoticeItem(
    id: id,
    kind: kind,
    arrivedAt: arrivedAt,
    providerId: providerId,
    providerName: providerName,
    text: text,
    releaseNotes: releaseNotes,
    version: version,
    security: security,
    statusCode: statusCode,
    refusalReason: refusalReason,
    readAt: readAt,
    withdrawnAt: withdrawnAt,
    pushedAt: pushedAt,
  );
}

class NoticeRepository {
  NoticeRepository(this._db, {DateTime Function() clock = DateTime.now})
    : _clock = clock;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// What the centre lists, newest first: every notice not dismissed, leaving
  /// out a provider's announcements while the user has them switched off.
  Stream<List<NoticeItem>> watchVisible() =>
      _joined()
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
    await (_db.update(_db.notices)..where(
      (n) => n.id.isIn(ids) & n.pushedAt.isNull(),
    )).write(NoticesCompanion(pushedAt: Value(_clock())));
  }

  /// Marks one notice read; one already read keeps its time.
  Future<Result<void, RepositoryFailure>> read(int id) => readMany([id]);

  /// Marks the notices in [ids] read together, keeping existing read times.
  Future<Result<void, RepositoryFailure>> readMany(Iterable<int> ids) =>
      guardedWrite(() async {
        await (_db.update(_db.notices)..where(
          (n) => n.id.isIn(ids) & n.readAt.isNull(),
        )).write(NoticesCompanion(readAt: Value(_clock())));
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
        )).write(NoticesCompanion(readAt: Value(_clock())));
        return const Ok(null);
      });

  /// Marks every notice the centre lists as read.
  Future<Result<void, RepositoryFailure>> readAll() => guardedWrite(() async {
    await (_db.update(_db.notices)..where(
      (n) => n.readAt.isNull() & n.dismissedAt.isNull() & _listed(n),
    )).write(NoticesCompanion(readAt: Value(_clock())));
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
        await (_db.update(_db.notices)..where(
          (n) => n.id.isIn(targets) & n.dismissedAt.isNull(),
        )).write(NoticesCompanion(dismissedAt: Value(at)));
        await (_db.update(_db.notices)..where(
          (n) => n.id.isIn(targets) & n.readAt.isNull(),
        )).write(NoticesCompanion(readAt: Value(at)));
        return const Ok(null);
      }),
    );
  }

  /// Brings back exactly the dismissed notices in [ids], as Undo after a clear
  /// does. They return read, as the dismissal left them.
  Future<Result<void, RepositoryFailure>> restore(Iterable<int> ids) =>
      guardedWrite(() async {
        await (_db.update(_db.notices)..where(
          (n) => n.id.isIn(ids) & n.dismissedAt.isNotNull(),
        )).write(const NoticesCompanion(dismissedAt: Value(null)));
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

  /// Whether the provider's announcements are listed: its own switch and All
  /// providers are both on.
  Future<bool> _announcementsShown(int? providerId) async {
    final settings =
        await (_db.select(_db.appSettings)
          ..where((s) => s.id.equals(settingsRowId))).getSingleOrNull();
    if (settings?.announcementsEnabled == false) return false;
    if (providerId == null) return true;
    final subscription =
        await (_db.select(_db.subscriptions)
          ..where((s) => s.providerId.equals(providerId))).getSingleOrNull();
    return subscription?.announceEnabled == true;
  }

  /// The latest answer belongs to the same notice until [clearUpdateRefused],
  /// also where that was dismissed. Returns whether this one made a new notice.
  Future<bool> recordUpdateRefused(
    int providerId, {
    required int statusCode,
    String? responseText,
    RefusalReason? reason,
    required DateTime at,
  }) => _db.transaction(() async {
    final text = refusalPlainText(
      responseText ?? '',
      maximum: Notices.refusedTextLimit,
    );
    final body = text.isEmpty ? null : text;
    final updated = await _writeStandingRefusal(
      providerId,
      NoticesCompanion(
        body: Value(body),
        statusCode: Value(statusCode),
        refusalReason: Value(reason),
      ),
    );
    if (updated != 0) return false;
    return _insert(
      kind: NoticeKind.updateRefused,
      providerId: providerId,
      dedupeKey: _refusedKey,
      at: at,
      text: body,
      statusCode: statusCode,
      refusalReason: reason,
    );
  });

  /// A successful update: a later refusal is a new notice.
  Future<void> clearUpdateRefused(int providerId, {required DateTime at}) =>
      _writeStandingRefusal(
        providerId,
        NoticesCompanion(withdrawnAt: Value(at)),
      );

  /// The subscription is asked at another provider's address: nothing the old
  /// one was noted for stands.
  Future<void> withdrawAll(int providerId) async {
    await (_db.update(_db.notices)..where(
      (n) => n.providerId.equals(providerId) & n.withdrawnAt.isNull(),
    )).write(NoticesCompanion(withdrawnAt: Value(_clock())));
  }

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
        await (_db.delete(_db.notices)
          ..where((n) => n.kind.equals(NoticeKind.newVersion.name))).go();
        return const Ok(null);
      });

  Future<List<Notice>> _standing(int? providerId, NoticeKind kind) =>
      (_db.select(_db.notices)..where(
        (n) =>
            n.kind.equals(kind.name) &
            n.withdrawnAt.isNull() &
            (providerId == null
                ? n.providerId.isNull()
                : n.providerId.equals(providerId)),
      )).get();

  Future<void> _withdraw(int? providerId, NoticeKind kind, DateTime at) async {
    await (_db.update(_db.notices)..where(
      (n) =>
          n.kind.equals(kind.name) &
          n.withdrawnAt.isNull() &
          (providerId == null
              ? n.providerId.isNull()
              : n.providerId.equals(providerId)),
    )).write(NoticesCompanion(withdrawnAt: Value(at)));
  }

  Expression<bool> standingRefusal(Expression<int> providerId) {
    final notices = _db.notices;
    return notices.kind.equals(NoticeKind.updateRefused.name) &
        notices.providerId.equalsExp(providerId) &
        notices.dedupeKey.equals(_refusedKey) &
        notices.withdrawnAt.isNull();
  }

  Future<int> _writeStandingRefusal(int providerId, NoticesCompanion changes) =>
      (_db.update(_db.notices)
        ..where((_) => standingRefusal(Variable(providerId)))).write(changes);

  /// Insert or ignore: the unique index holds one standing notice per key, so
  /// a second writer adding the same notice adds nothing.
  Future<bool> _insert({
    required NoticeKind kind,
    required int? providerId,
    required String dedupeKey,
    required DateTime at,
    String? text,
    String? version,
    bool security = false,
    int? statusCode,
    RefusalReason? refusalReason,
    DateTime? readAt,
  }) async {
    // An announcement that arrives hidden is decided as not pushed now: nothing
    // listens to hidden notices, so it would push when the switch comes back on.
    final hidden =
        kind == NoticeKind.announcement &&
        !await _announcementsShown(providerId);
    final inserted = await _db
        .into(_db.notices)
        .insertReturningOrNull(
          NoticesCompanion.insert(
            kind: kind,
            providerId: Value(providerId),
            dedupeKey: dedupeKey,
            arrivedAt: at,
            pushedAt: Value(hidden ? at : null),
            body: Value(text),
            version: Value(version),
            security: Value(security),
            statusCode: Value(statusCode),
            refusalReason: Value(refusalReason),
            readAt: Value(readAt),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return inserted != null;
  }

  Future<void> _pruneAnnouncements(int providerId) async {
    final newest =
        _db.selectOnly(_db.notices)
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
    )).go();
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined({
    bool includeDismissed = false,
  }) => (_db.select(_db.notices)..orderBy([
    (n) => OrderingTerm.desc(n.arrivedAt),
    (n) => OrderingTerm.desc(n.id),
  ])).join([
    leftOuterJoin(
      _db.providers,
      _db.providers.id.equalsExp(_db.notices.providerId),
    ),
    leftOuterJoin(
      _db.subscriptions,
      _db.subscriptions.providerId.equalsExp(_db.notices.providerId),
    ),
    leftOuterJoin(_db.appSettings, _db.appSettings.id.equals(settingsRowId)),
  ])..where(
    includeDismissed ? const Constant(true) : _db.notices.dismissedAt.isNull(),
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
      version: notice.version,
      security: notice.security,
      statusCode: notice.statusCode,
      refusalReason: notice.refusalReason,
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

/// Plain words only. A whole page of markup carries no provider message.
String refusalPlainText(String text, {required int maximum}) {
  if (text.trimLeft().startsWith('<')) return '';
  return clampedForDisplay(
    text.replaceAll(_scriptOrStyle, ' ').replaceAll(_tag, ' '),
    maximum: maximum,
  );
}

final _scriptOrStyle = RegExp(
  r'<(script|style)\b[^<>]*>.*?(?:</\1\s*>|$)',
  caseSensitive: false,
  dotAll: true,
);
final _tag = RegExp(r'<[^<>]*>');
