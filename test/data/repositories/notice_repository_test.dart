// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/subscription_refresh_interval.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';

import '../../support/results.dart';
import '../../support/stored_notices.dart';

final _start = DateTime(2026, 8, 1, 12);

void main() {
  late AppDatabase db;
  late NoticeRepository notices;
  late DateTime now;

  setUp(() {
    db = AppDatabase.inMemory();
    now = _start;
    notices = NoticeRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  Future<int> provider([String url = 'https://panel.example.com/sub']) async =>
      valueOf(
        await SubscriptionRepository(db).createSubscription(url),
      ).providerId;

  Future<List<Notice>> stored({NoticeKind? kind, int? providerId}) =>
      storedNotices(db, kind: kind, providerId: providerId);

  Future<void> expiry(
    int providerId, {
    required DateTime? expiresAt,
    required DateTime? seen,
  }) =>
      (db.update(db.subscriptions)
        ..where((s) => s.providerId.equals(providerId))).write(
        SubscriptionsCompanion(
          expiresAt: Value(expiresAt),
          expiresAtSeenAt: Value(seen),
        ),
      );

  group('announcements', () {
    test('arrive unread and standing', () async {
      final id = await provider();
      await notices.recordAnnouncement(id, 'Maintenance', at: now);

      final notice = (await stored()).single;
      expect(notice.kind, NoticeKind.announcement);
      expect(notice.body, 'Maintenance');
      expect(notice.dedupeKey, 'Maintenance');
      expect(notice.arrivedAt, now);
      expect(notice.readAt, isNull);
      expect(notice.withdrawnAt, isNull);
      expect(notice.pushedAt, isNull);
    });

    test('the same text again changes nothing', () async {
      final id = await provider();
      await notices.recordAnnouncement(id, 'Maintenance', at: now);
      await notices.read((await stored()).single.id);

      await notices.recordAnnouncement(
        id,
        'Maintenance',
        at: now.add(const Duration(hours: 1)),
      );

      final notice = (await stored()).single;
      expect(notice.arrivedAt, now);
      expect(notice.readAt, now);
    });

    test('a different text withdraws the standing one and adds a new '
        'unread one', () async {
      final id = await provider();
      await notices.recordAnnouncement(id, 'First', at: now);
      final later = now.add(const Duration(hours: 1));
      await notices.recordAnnouncement(id, 'Second', at: later);

      final all = await stored();
      expect(all.map((n) => n.body), ['First', 'Second']);
      expect(all.map((n) => n.withdrawnAt), [later, isNull]);
      expect(all.map((n) => n.readAt), [isNull, isNull]);
    });

    test('a missing announce withdraws the standing one and keeps it as '
        'history', () async {
      final id = await provider();
      await notices.recordAnnouncement(id, 'First', at: now);
      final later = now.add(const Duration(hours: 1));
      await notices.recordAnnouncement(id, null, at: later);

      final notice = (await stored()).single;
      expect(notice.withdrawnAt, later);
      expect(notice.body, 'First');
    });

    test('a text that returns after a withdrawal is a new item', () async {
      final id = await provider();
      await notices.recordAnnouncement(id, 'First', at: now);
      await notices.recordAnnouncement(id, null, at: now);
      await notices.recordAnnouncement(id, 'First', at: now);

      final all = await stored();
      expect(all, hasLength(2));
      expect(all.map((n) => n.withdrawnAt != null), [true, false]);
    });

    test(
      'a provider with none and a missing announce record nothing',
      () async {
        final id = await provider();
        await notices.recordAnnouncement(id, null, at: now);

        expect(await stored(), isEmpty);
      },
    );
  });

  group('retention', () {
    test(
      'keeps the 20 newest announcements of a provider and no more',
      () async {
        final id = await provider();
        for (var i = 0; i < 25; i++) {
          await notices.recordAnnouncement(
            id,
            'Text $i',
            at: now.add(Duration(minutes: i)),
          );
        }

        final kept = await stored();
        expect(kept, hasLength(Notices.announcementsPerProvider));
        expect(kept.first.body, 'Text 5');
        expect(kept.last.body, 'Text 24');
      },
    );

    test('never prunes the standing one, whatever the clock says', () async {
      final id = await provider();
      for (var i = 0; i < 25; i++) {
        await notices.recordAnnouncement(
          id,
          'Text $i',
          at: now.add(Duration(minutes: i)),
        );
      }
      await notices.recordAnnouncement(
        id,
        'Now',
        at: now.subtract(const Duration(days: 1)),
      );

      final kept = await stored();
      expect(kept, hasLength(Notices.announcementsPerProvider));
      expect(kept.last.body, 'Now');
      expect(kept.last.withdrawnAt, isNull);
      expect(kept.first.body, 'Text 6');
    });

    test('counts each provider apart and keeps its other kinds', () async {
      final a = await provider('https://a.example.com/sub');
      final b = await provider('https://b.example.com/sub');
      await notices.recordUpdateRefused(a, statusCode: 403, at: now);
      for (var i = 0; i < 22; i++) {
        await notices.recordAnnouncement(a, 'A $i', at: now);
      }
      await notices.recordAnnouncement(b, 'B', at: now);

      expect(
        await stored(kind: NoticeKind.announcement, providerId: a),
        hasLength(20),
      );
      expect(await stored(providerId: b), hasLength(1));
      expect(await stored(kind: NoticeKind.updateRefused), hasLength(1));
    });

    test('counts a dismissed announcement among the 20', () async {
      final id = await provider();
      for (var i = 0; i < 21; i++) {
        await notices.recordAnnouncement(id, 'Text $i', at: now);
        await notices.dismiss([(await stored()).last.id]);
      }

      expect(await stored(), hasLength(20));
    });
  });

  test('deleting a provider takes its notices and leaves the app\'s', () async {
    final id = await provider();
    await notices.recordAnnouncement(id, 'Text', at: now);
    await notices.recordNewVersion('1.2.0', at: now);

    await (db.delete(db.providers)..where((p) => p.id.equals(id))).go();

    expect((await stored()).map((n) => n.kind), [NoticeKind.newVersion]);
  });

  group('the end of a subscription', () {
    final end = DateTime(2026, 8, 20, 12);

    Future<List<String>> noted() async => [
      for (final n in await stored())
        if (n.kind != NoticeKind.announcement) n.dedupeKey,
    ];

    test('says nothing before the first threshold', () async {
      final id = await provider();
      await expiry(id, expiresAt: end, seen: _start);

      await notices.recordEnding(
        id,
        now: end.subtract(const Duration(days: 4)),
      );

      expect(await stored(), isEmpty);
    });

    test('the ending threshold uses the debug refresh interval', () async {
      final id = await provider();
      final threshold = end.subtract(const Duration(days: 3));
      await expiry(
        id,
        expiresAt: end,
        seen: threshold.subtract(const Duration(minutes: 3)),
      );

      await notices.recordEnding(id, now: threshold);
      expect(await stored(), isEmpty);

      final debugNotices = NoticeRepository(
        db,
        debugInterval:
            () => debugRefreshInterval(isDebugMode: true, readMinutes: () => 2),
      );
      await debugNotices.recordEnding(id, now: threshold);
      expect(await noted(), ['3d@${end.toUtc().toIso8601String()}']);
    });

    test('notes 3 days, then 1 day, then the end, each once', () async {
      final id = await provider();
      await expiry(id, expiresAt: end, seen: _start);
      final stamp = end.toUtc().toIso8601String();

      Future<void> tickAt(Duration beforeEnd) =>
          notices.recordEnding(id, now: end.subtract(beforeEnd));

      await tickAt(const Duration(days: 3));
      await tickAt(const Duration(days: 2));
      expect(await noted(), ['3d@$stamp']);

      await tickAt(const Duration(days: 1));
      await tickAt(const Duration(hours: 5));
      expect(await noted(), ['3d@$stamp', '1d@$stamp']);

      await tickAt(Duration.zero);
      await tickAt(const Duration(hours: -2));
      expect(await noted(), ['3d@$stamp', '1d@$stamp', '0d@$stamp']);
      expect((await stored()).map((n) => n.kind), [
        NoticeKind.subscriptionEnding,
        NoticeKind.subscriptionEnding,
        NoticeKind.subscriptionEnded,
      ]);
      expect((await stored()).every((n) => n.endsAt == end), isTrue);
    });

    group('with Subscription ending off', () {
      Future<int> judgedOff() async {
        final id = await provider();
        await expiry(id, expiresAt: end, seen: _start);
        await SettingsRepository(db).setEndingNotices(false);
        return id;
      }

      Future<DateTime?> seenAt(int id) async =>
          (await (db.select(db.subscriptions)
                ..where((s) => s.providerId.equals(id))).getSingle())
              .expiresAtSeenAt;

      test('records no notice, and a threshold that passed is not announced '
          'when it is switched on', () async {
        final id = await judgedOff();

        await notices.recordEnding(
          id,
          now: end.subtract(const Duration(days: 3)),
        );
        await notices.recordEnded(id, at: end);
        expect(await stored(), isEmpty);

        await SettingsRepository(db).setEndingNotices(true);
        await notices.recordEnding(
          id,
          now: end.subtract(const Duration(days: 2)),
        );

        expect(await stored(), isEmpty);
      });

      test('still notes a later threshold once it is switched on', () async {
        final id = await judgedOff();
        await notices.recordEnding(
          id,
          now: end.subtract(const Duration(days: 3)),
        );

        await SettingsRepository(db).setEndingNotices(true);
        await notices.recordEnding(
          id,
          now: end.subtract(const Duration(days: 1, hours: 6)),
        );
        expect(await stored(), isEmpty);
        await notices.recordEnding(
          id,
          now: end.subtract(const Duration(days: 1)),
        );

        expect((await stored()).single.dedupeKey, startsWith('1d@'));
      });

      test('writes nothing on a tick that crosses nothing', () async {
        final id = await judgedOff();

        await notices.recordEnding(
          id,
          now: end.subtract(const Duration(days: 4)),
        );

        expect(await seenAt(id), _start);
        expect(await stored(), isEmpty);
      });
    });

    test('inserts only the most severe of several missed thresholds', () async {
      final id = await provider();
      await expiry(id, expiresAt: end, seen: _start);

      await notices.recordEnding(id, now: end.add(const Duration(hours: 1)));

      expect((await stored()).single.kind, NoticeKind.subscriptionEnded);
    });

    test('a tick that notes nothing writes nothing', () async {
      final id = await provider();
      await expiry(id, expiresAt: end, seen: _start);

      await notices.recordEnding(
        id,
        now: end.subtract(const Duration(days: 9)),
      );

      expect(
        (await SubscriptionRepository(db).read(id))!.expiresAtSeenAt,
        _start,
      );
    });

    test('a subscription never judged only records the moment', () async {
      final id = await provider();
      await expiry(id, expiresAt: end, seen: null);

      await notices.recordEnding(
        id,
        now: end.subtract(const Duration(hours: 2)),
      );

      expect(await stored(), isEmpty);
      expect(
        (await SubscriptionRepository(db).read(id))!.expiresAtSeenAt,
        end.subtract(const Duration(hours: 2)),
      );
    });

    test(
      'a thresholds behind the moment it was last judged are not news',
      () async {
        final id = await provider();
        await expiry(
          id,
          expiresAt: end,
          seen: end.subtract(const Duration(hours: 20)),
        );

        await notices.recordEnding(
          id,
          now: end.subtract(const Duration(hours: 10)),
        );

        expect(await stored(), isEmpty);
      },
    );

    test('a daily-renewing plan fires nothing', () async {
      final id = await provider();
      for (var day = 0; day < 5; day++) {
        final at = _start.add(Duration(days: day));
        final tomorrow = at.add(const Duration(days: 1));
        await notices.restartEnding(id, now: at);
        await expiry(id, expiresAt: tomorrow, seen: at);
        await notices.recordEnding(id, now: at.add(const Duration(hours: 1)));
      }

      expect(await stored(), isEmpty);
    });

    test('restarting judges from the moment given', () async {
      final id = await provider();
      await expiry(id, expiresAt: end, seen: _start);
      await notices.restartEnding(
        id,
        now: end.subtract(const Duration(hours: 5)),
      );

      await notices.recordEnding(
        id,
        now: end.subtract(const Duration(hours: 4)),
      );

      expect(await stored(), isEmpty);
    });

    test('a subscription with no expiry notes nothing', () async {
      final id = await provider();
      await expiry(id, expiresAt: null, seen: _start);

      await notices.recordEnding(
        id,
        now: _start.add(const Duration(days: 400)),
      );

      expect(await stored(), isEmpty);
    });

    test(
      'a notice stays after the expiry moves: the ending is final',
      () async {
        final id = await provider();
        await expiry(id, expiresAt: end, seen: _start);
        await notices.recordEnding(
          id,
          now: end.subtract(const Duration(days: 3)),
        );

        await notices.restartEnding(id, now: end);
        await expiry(
          id,
          expiresAt: end.add(const Duration(days: 30)),
          seen: end,
        );

        expect(await stored(), hasLength(1));
        expect((await stored()).single.withdrawnAt, isNull);
      },
    );

    test('the end after a 402 adds no second notice', () async {
      final id = await provider();
      await expiry(id, expiresAt: end, seen: _start);
      await notices.recordEnded(id, at: end);

      await notices.recordEnding(id, now: end.add(const Duration(hours: 1)));

      expect(await stored(kind: NoticeKind.subscriptionEnded), hasLength(1));
    });

    test(
      'a 402 after the end noted by its date adds no second notice',
      () async {
        final id = await provider();
        await expiry(id, expiresAt: end, seen: _start);
        await notices.recordEnding(id, now: end.add(const Duration(hours: 1)));

        await notices.recordEnded(id, at: end.add(const Duration(hours: 2)));

        expect(await stored(kind: NoticeKind.subscriptionEnded), hasLength(1));
      },
    );

    test('a 402 after a renewal and a new end is a new notice', () async {
      final id = await provider();
      await expiry(id, expiresAt: end, seen: _start);
      await notices.recordEnding(id, now: end.add(const Duration(hours: 1)));
      final renewed = end.add(const Duration(days: 30));
      await expiry(id, expiresAt: renewed, seen: end);

      await notices.recordEnded(id, at: renewed.add(const Duration(hours: 1)));

      expect(await stored(kind: NoticeKind.subscriptionEnded), hasLength(2));
    });

    test('a 402 notes the end once until a later answer lifts it', () async {
      final id = await provider();
      await notices.recordEnded(id, at: now);
      await notices.recordEnded(id, at: now.add(const Duration(hours: 1)));
      expect(await stored(kind: NoticeKind.subscriptionEnded), hasLength(1));

      final lifted = now.add(const Duration(days: 1));
      await notices.clearEnded(id, at: lifted);
      await notices.recordEnded(id, at: lifted.add(const Duration(hours: 1)));

      final ended = await stored(kind: NoticeKind.subscriptionEnded);
      expect(ended.map((n) => n.withdrawnAt), [lifted, isNull]);
    });
  });

  group('a refused update', () {
    test('is one notice while the subscription keeps failing', () async {
      final id = await provider();
      await notices.recordUpdateRefused(
        id,
        statusCode: 403,
        responseText: 'Forbidden for you',
        at: now,
      );
      await notices.recordUpdateRefused(
        id,
        statusCode: 404,
        responseText: 'Other',
        at: now.add(const Duration(hours: 1)),
      );

      final notice = (await stored()).single;
      expect(notice.kind, NoticeKind.updateRefused);
      expect(notice.statusCode, 403);
      expect(notice.body, 'Forbidden for you');
    });

    test('reads an error page as its text', () async {
      final id = await provider();
      await notices.recordUpdateRefused(
        id,
        statusCode: 403,
        responseText:
            '<html><head><style>p { color: red }</style></head>\n'
            '<body> <b>Blocked</b>\n  for you <script>x()</script></body></html>',
        at: now,
      );

      expect((await stored()).single.body, 'Blocked for you');
    });

    test('is a new notice after a success cleared the run', () async {
      final id = await provider();
      await notices.recordUpdateRefused(id, statusCode: 403, at: now);
      final cleared = now.add(const Duration(hours: 1));
      await notices.clearUpdateRefused(id, at: cleared);
      await notices.recordUpdateRefused(
        id,
        statusCode: 403,
        at: cleared.add(const Duration(hours: 1)),
      );

      final all = await stored();
      expect(all.map((n) => n.withdrawnAt), [cleared, isNull]);
    });

    test('keeps the response text plain and cut to a length', () async {
      final id = await provider();
      await notices.recordUpdateRefused(
        id,
        statusCode: 410,
        responseText: '${String.fromCharCode(0x202e)}Gone\u0000\n${'x' * 400}',
        at: now,
      );

      final text = (await stored()).single.body!;
      expect(text.length, Notices.refusedTextLimit);
      expect(text, startsWith('Gone x'));
      expect(text, endsWith('…'));
    });

    test('keeps no text when the response had none', () async {
      final id = await provider();
      await notices.recordUpdateRefused(
        id,
        statusCode: 403,
        responseText: ' \n',
        at: now,
      );

      expect((await stored()).single.body, isNull);
    });
  });

  group('a new version', () {
    test('is one notice, and the same version again changes nothing', () async {
      await notices.recordNewVersion('1.2.0', security: true, at: now);
      await notices.recordNewVersion('1.2.0', at: now);

      final notice = (await stored()).single;
      expect(notice.kind, NoticeKind.newVersion);
      expect(notice.providerId, isNull);
      expect(notice.version, '1.2.0');
      expect(notice.security, isTrue);
    });

    test('a newer version replaces the standing one', () async {
      await notices.recordNewVersion('1.2.0', at: now);
      await notices.recordNewVersion('1.3.0', at: now);

      final all = await stored();
      expect(all.map((n) => n.version), ['1.2.0', '1.3.0']);
      expect(all.map((n) => n.withdrawnAt != null), [true, false]);
    });

    test('is removed once installed', () async {
      await notices.recordNewVersion('1.2.0', at: now);
      await notices.clearNewVersion();

      expect(await stored(), isEmpty);
    });
  });

  test('All providers off hides every announcement, and on brings back the '
      'ones whose own switch is on', () async {
    final first = await provider();
    final second = await provider('https://other.example.com/sub');
    await notices.recordAnnouncement(first, 'One', at: now);
    await notices.recordAnnouncement(second, 'Two', at: now);
    await SubscriptionRepository(db).setAnnounceEnabled(second, enabled: false);
    final settings = SettingsRepository(db);

    await settings.setAnnouncementsEnabled(false);
    expect(await notices.watchVisible().first, isEmpty);

    await settings.setAnnouncementsEnabled(true);
    expect((await notices.watchVisible().first).map((i) => i.text), ['One']);
  });

  group('an announcement recorded while it is hidden', () {
    Future<int> providerOff({required bool allProviders}) async {
      final id = await provider();
      if (allProviders) {
        await SettingsRepository(db).setAnnouncementsEnabled(false);
      } else {
        await SubscriptionRepository(db).setAnnounceEnabled(id, enabled: false);
      }
      return id;
    }

    Future<void> switchOn(int id) async {
      await SettingsRepository(db).setAnnouncementsEnabled(true);
      await SubscriptionRepository(db).setAnnounceEnabled(id, enabled: true);
    }

    for (final allProviders in [true, false]) {
      test(
        'is never pushed once ${allProviders ? 'All providers' : 'its provider'} '
        'is switched on',
        () async {
          final id = await providerOff(allProviders: allProviders);
          await notices.recordAnnouncement(id, 'Hello', at: now);

          expect(await notices.unpushed(), isEmpty);
          await switchOn(id);

          expect(await notices.unpushed(), isEmpty);
          final listed = await notices.watchVisible().first;
          expect(listed.single.pushedAt, isNotNull);
        },
      );
    }

    test('without anyone asking for the pushes in between', () async {
      final id = await providerOff(allProviders: true);
      await notices.recordAnnouncement(id, 'Hello', at: now);
      await switchOn(id);

      expect(await notices.unpushed(), isEmpty);
    });
  });

  group('the centre under All providers off', () {
    late int id;

    setUp(() async {
      id = await provider();
      await notices.recordAnnouncement(id, 'One', at: now);
      await notices.recordNewVersion('1.2.0', at: now);
      await SettingsRepository(db).setAnnouncementsEnabled(false);
    });

    test('lists only the apps own notices', () async {
      expect((await notices.watchVisible().first).map((i) => i.version), [
        '1.2.0',
      ]);
    });

    test('decides a hidden announcement as not pushed and leaves the apps own '
        'to push', () async {
      final pending = await notices.unpushed();

      expect(pending.map((i) => i.version), ['1.2.0']);
      await SettingsRepository(db).setAnnouncementsEnabled(true);
      expect(await notices.unpushed(), [isA<NoticeItem>()]);
    });

    test('read all leaves a hidden announcement unread', () async {
      await notices.readAll();
      await SettingsRepository(db).setAnnouncementsEnabled(true);

      final items = await notices.watchVisible().first;
      expect(items.firstWhere((i) => i.text == 'One').unread, isTrue);
      expect(items.firstWhere((i) => i.version == '1.2.0').unread, isFalse);
    });

    test('Clear all dismisses what was shown and leaves a hidden announcement '
        'for when it is back', () async {
      final shown = [
        for (final item in await notices.watchVisible().first) item.id,
      ];
      await notices.dismiss(shown);
      await SettingsRepository(db).setAnnouncementsEnabled(true);

      expect((await notices.watchVisible().first).map((i) => i.text), ['One']);
    });
  });

  group('what the user does', () {
    late int id;

    setUp(() async {
      id = await provider();
      await notices.recordAnnouncement(id, 'One', at: now);
      await notices.recordNewVersion('1.2.0', at: now);
    });

    Future<List<NoticeItem>> listed() => notices.watchVisible().first;

    test('lists the notices newest first, with the provider\'s name', () async {
      now = now.add(const Duration(hours: 1));
      await notices.recordAnnouncement(id, 'Two', at: now);

      final items = await listed();
      expect(items.map((i) => i.text ?? i.version), ['Two', '1.2.0', 'One']);
      expect(items.first.providerName, isNotNull);
      expect(items[1].providerName, isNull);
    });

    test('read marks one notice, once', () async {
      final target = (await listed()).last;
      await notices.read(target.id);
      now = now.add(const Duration(hours: 1));
      await notices.read(target.id);

      final read = (await stored()).firstWhere((n) => n.id == target.id);
      expect(read.readAt, _start);
      expect((await listed()).where((i) => i.unread), hasLength(1));
    });

    test('read all marks everything listed', () async {
      await notices.readAll();

      expect((await listed()).every((i) => !i.unread), isTrue);
    });

    test(
      'a read batch keeps read times and leaves other notices unread',
      () async {
        await notices.recordAnnouncement(id, 'Two', at: now);
        final items = await listed();
        await notices.read(items.first.id);
        now = now.add(const Duration(hours: 1));
        await notices.readMany([items.first.id, items[1].id]);

        final reads = {
          for (final notice in await stored()) notice.id: notice.readAt,
        };
        expect(reads[items.first.id], _start);
        expect(reads[items[1].id], now);
        expect(reads[items.last.id], isNull);
      },
    );

    test('dismiss hides one notice and keeps the row, read', () async {
      final target = (await listed()).last;
      await notices.dismiss([target.id]);

      expect((await listed()).map((i) => i.id), isNot(contains(target.id)));
      final row = (await stored()).firstWhere((n) => n.id == target.id);
      expect(row.dismissedAt, now);
      expect(row.readAt, now);
    });

    test('a dismissed text is not new again', () async {
      await notices.dismiss([(await listed()).last.id]);
      await notices.recordAnnouncement(id, 'One', at: now);

      expect(await listed(), hasLength(1));
      expect(await stored(kind: NoticeKind.announcement), hasLength(1));
    });

    test('dismissing every listed id keeps the rows', () async {
      await notices.dismiss((await listed()).map((i) => i.id));

      expect(await listed(), isEmpty);
      expect(await stored(), hasLength(2));
      expect((await stored()).every((n) => n.dismissedAt != null), isTrue);
    });

    test('restore brings back exactly the ids it is given', () async {
      final both = await listed();
      await notices.dismiss(both.map((i) => i.id));

      await notices.restore([both.first.id]);

      expect((await listed()).map((i) => i.id), [both.first.id]);
      expect(
        (await stored()).singleWhere((n) => n.id == both.last.id).dismissedAt,
        isNotNull,
      );
    });

    test('a provider switched off still records, hidden', () async {
      await SubscriptionRepository(db).setAnnounceEnabled(id, enabled: false);
      await notices.recordAnnouncement(id, 'Two', at: now);

      expect(await stored(kind: NoticeKind.announcement), hasLength(2));
      expect((await listed()).map((i) => i.kind), [NoticeKind.newVersion]);
    });

    test('read all leaves a switched-off provider notices alone', () async {
      await SubscriptionRepository(db).setAnnounceEnabled(id, enabled: false);
      await notices.readAll();

      final hidden = await stored(kind: NoticeKind.announcement);
      expect(hidden.single.readAt, isNull);
    });

    test('dismissing ids leaves a notice that is not among them', () async {
      final shown = await listed();
      await notices.dismiss([shown.first.id]);

      expect((await listed()).map((i) => i.id), [shown.last.id]);
    });

    test('an announcement hidden by the switch is never pushed', () async {
      await SubscriptionRepository(db).setAnnounceEnabled(id, enabled: false);
      expect((await notices.unpushed()).map((i) => i.kind), [
        NoticeKind.newVersion,
      ]);

      await SubscriptionRepository(db).setAnnounceEnabled(id, enabled: true);

      expect((await notices.unpushed()).map((i) => i.kind), [
        NoticeKind.newVersion,
      ]);
      final announcement = (await stored(kind: NoticeKind.announcement)).single;
      expect(announcement.pushedAt, isNotNull);
    });

    test(
      'pushes are decided once, for notices still standing and unread',
      () async {
        expect(
          (await notices.unpushed()).map((i) => i.kind),
          unorderedEquals([NoticeKind.announcement, NoticeKind.newVersion]),
        );

        await notices.markPushed([
          for (final i in await notices.unpushed()) i.id,
        ]);
        expect(await notices.unpushed(), isEmpty);

        await notices.recordAnnouncement(id, 'Two', at: now);
        await notices.recordAnnouncement(id, null, at: now);
        expect(await notices.unpushed(), isEmpty);
      },
    );
  });
}
