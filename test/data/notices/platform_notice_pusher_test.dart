// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/notices/notice_holds.dart';
import 'package:glitch/data/notices/platform_notice_pusher.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';

import '../../support/fake_notice_push_texts.dart';
import '../../support/results.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test/notices');
  late AppDatabase db;
  late NoticeRepository notices;
  late List<MethodCall> calls;
  late List<int> active;
  late bool onScreen;
  late String answer;
  late int providerId;

  setUp(() async {
    db = AppDatabase.inMemory();
    addTearDown(db.close);
    notices = NoticeRepository(db, clock: () => DateTime(2026, 8, 1, 12));
    providerId =
        valueOf(
          await SubscriptionRepository(
            db,
          ).createSubscription('https://panel.example.com/sub'),
        ).providerId;
    calls = [];
    active = [];
    onScreen = false;
    answer = 'posted';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'activeIds' => active,
            'post' => answer,
            _ => null,
          };
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
  });

  PlatformNoticePusher pusher() => PlatformNoticePusher(
    holds: NoticeHolds(),
    notices: notices,
    texts: FakeNoticePushTexts(),
    appOnScreen: () => onScreen,
    channel: channel,
  );

  Iterable<MethodCall> posts() => calls.where((c) => c.method == 'post');

  test('leaves a held provider\'s notices until its update ends', () async {
    final holds = NoticeHolds();
    addTearDown(holds.dispose);
    final other =
        valueOf(
          await SubscriptionRepository(
            db,
          ).createSubscription('https://other.example.com/sub'),
        ).providerId;
    final holding = PlatformNoticePusher(
      notices: notices,
      texts: FakeNoticePushTexts(),
      appOnScreen: () => onScreen,
      holds: holds,
      channel: channel,
    );
    final update = Completer<void>();
    final held = holds.during({providerId}, () => update.future);
    for (final id in [providerId, other]) {
      await notices.recordUpdateRefused(
        id,
        statusCode: 404,
        at: DateTime(2026, 8, 1),
      );
    }

    await holding.push();
    expect(posts(), hasLength(1));

    final released = holds.released.first;
    update.complete();
    await held;
    await released;
    await holding.push();
    expect(posts(), hasLength(2));
  });

  test('a notice told again is counted once in the shade', () async {
    await notices.recordUpdateRefused(
      providerId,
      statusCode: 404,
      at: DateTime(2026, 8, 1),
    );
    await pusher().push();
    active = [(await notices.watchVisible().first).single.id];
    await notices.tellRefusalAgain(providerId);
    await pusher().push();

    expect(
      [for (final post in posts()) (post.arguments as Map)['summary']],
      ['1 notices', '1 notices'],
    );
  });

  test('posts each unpushed notice once and records it as pushed', () async {
    await notices.recordAnnouncement(
      providerId,
      'See [the page](https://example.com) **now**',
      at: DateTime(2026, 8, 1),
    );

    await pusher().push();
    await pusher().push();

    final post = posts().single.arguments as Map<Object?, Object?>;
    expect(post['channel'], 'announcements');
    expect(post['text'], 'See the page now');
    expect(post['spans'], [
      {'start': 13, 'end': 16, 'bold': true, 'italic': false},
    ]);
    expect(post['sound'], false);
    expect(await notices.unpushed(), isEmpty);
  });

  test('posts a refused update in the announcements channel', () async {
    await notices.recordUpdateRefused(
      providerId,
      statusCode: 403,
      at: DateTime(2026, 8, 1),
    );

    await pusher().push();

    final post = posts().single.arguments as Map<Object?, Object?>;
    expect(post['channel'], 'announcements');
  });

  test('records without posting while the app is on screen', () async {
    onScreen = true;
    await notices.recordAnnouncement(
      providerId,
      'Maintenance',
      at: DateTime(2026, 8, 1),
    );

    await pusher().push();

    expect(posts(), isEmpty);
    expect(await notices.unpushed(), isEmpty);
  });

  test(
    'hands what it recorded to the interface while the app is on screen',
    () async {
      onScreen = true;
      await notices.recordAnnouncement(
        providerId,
        'Maintenance',
        at: DateTime(2026, 8, 1),
      );
      final arrived = <List<NoticeItem>>[];

      await PlatformNoticePusher(
        holds: NoticeHolds(),
        notices: notices,
        texts: FakeNoticePushTexts(),
        appOnScreen: () => onScreen,
        onArrivedOnScreen: arrived.add,
        channel: channel,
      ).push();

      expect(arrived.single.single.text, 'Maintenance');
      expect(posts(), isEmpty);
    },
  );

  test('hands the interface nothing for a notice it posted', () async {
    await notices.recordAnnouncement(
      providerId,
      'Maintenance',
      at: DateTime(2026, 8, 1),
    );
    final arrived = <List<NoticeItem>>[];

    await PlatformNoticePusher(
      holds: NoticeHolds(),
      notices: notices,
      texts: FakeNoticePushTexts(),
      appOnScreen: () => onScreen,
      onArrivedOnScreen: arrived.add,
      channel: channel,
    ).push();

    expect(arrived, isEmpty);
  });

  group('where the system has no shade', () {
    PlatformNoticePusher desktop(List<List<NoticeItem>> arrived) =>
        PlatformNoticePusher(
          holds: NoticeHolds(),
          notices: notices,
          texts: FakeNoticePushTexts(),
          appOnScreen: () => onScreen,
          postsToSystem: false,
          onArrivedOnScreen: arrived.add,
          channel: channel,
        );

    test(
      'hands the interface a notice while the window is on screen',
      () async {
        onScreen = true;
        await notices.recordAnnouncement(
          providerId,
          'Maintenance',
          at: DateTime(2026, 8, 1),
        );
        final arrived = <List<NoticeItem>>[];

        await desktop(arrived).push();

        expect(arrived.single.single.text, 'Maintenance');
        expect(await notices.unpushed(), isEmpty);
        expect(calls, isEmpty);
      },
    );

    test(
      'leaves it undecided while the window is away, and never posts',
      () async {
        await notices.recordAnnouncement(
          providerId,
          'Maintenance',
          at: DateTime(2026, 8, 1),
        );
        final arrived = <List<NoticeItem>>[];

        await desktop(arrived).push();
        await desktop(arrived).syncChannels();
        await desktop(arrived).cancel([1]);

        expect(arrived, isEmpty);
        expect(await notices.unpushed(), hasLength(1));
        expect(calls, isEmpty);
      },
    );
  });

  test('records a notice the host declined to post', () async {
    answer = 'declined';
    await notices.recordAnnouncement(
      providerId,
      'Maintenance',
      at: DateTime(2026, 8, 1),
    );

    await pusher().push();

    expect(posts(), hasLength(1));
    expect(await notices.unpushed(), isEmpty);
  });

  test('leaves a notice undecided while its channel does not exist', () async {
    answer = 'noChannel';
    await notices.recordAnnouncement(
      providerId,
      'Maintenance',
      at: DateTime(2026, 8, 1),
    );

    await pusher().push();

    expect(await notices.unpushed(), hasLength(1));
  });

  test('takes down a posted notice the user has read', () async {
    await notices.recordAnnouncement(
      providerId,
      'Maintenance',
      at: DateTime(2026, 8, 1),
    );
    final id = (await notices.watchVisible().first).single.id;
    await notices.read(id);
    active = [id];

    await pusher().push();

    final cancel = calls.singleWhere((c) => c.method == 'cancel');
    expect((cancel.arguments as Map)['ids'], [id]);
  });

  test('creates the channels with the names it was given', () async {
    await pusher().syncChannels();

    expect(calls.single.arguments, {
      'announcements': 'Announcements',
      'updates': 'Updates',
    });
  });
}
