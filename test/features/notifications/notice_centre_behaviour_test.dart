// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_inbox_card.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_section.dart';
import 'package:glitch/core/ui/glitch_select.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/notifications/application/notice_centre.dart';
import 'package:glitch/features/notifications/application/notices.dart';
import 'package:glitch/features/notifications/presentation/notice_list.dart';
import 'package:glitch/features/notifications/presentation/notification_centre.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';
import '../../support/stored_notices.dart';

// What the centre does as the person uses it, driven from the bell and the
// menu as they are. `notice_history_test.dart` holds the items and the lists.

final _translations = AppLocale.en.translations;
final _centre = _translations.notificationCentre;
final _now = DateTime(2026, 12, 3, 12);

NoticeItem _announcement(
  int id,
  int providerId,
  String provider,
  String text, {
  Duration age = const Duration(hours: 1),
}) => announcementNotice(
  id: id,
  providerId: providerId,
  providerName: provider,
  text: text,
  arrivedAt: _now.subtract(age),
);

Map<int, SubscriptionWithProvider> _subscriptions() => {
  1: subscriptionWithProvider(providerId: 1, providerName: 'Example VPN'),
  2: subscriptionWithProvider(providerId: 2, providerName: 'SecureNet VPN'),
};

Future<void> _pumpShellWithBell(
  WidgetTester tester, {
  ShellMode mode = ShellMode.mobile,
  required List<NoticeItem> items,
  Stream<List<NoticeItem>>? stream,
  DateTime Function()? clock,
  AppDatabase? db,
}) => pumpScreen(
  tester,
  Consumer(
    builder:
        (context, ref, _) => GlitchShell(
          selected: ShellDestination.home,
          onSelected: (_) {},
          onToggleTheme: () {},
          onNotifications:
              () => unawaited(showNotificationCentre(context, ref)),
          onMinimize: mode.isDesktopScope ? () {} : null,
          onClose: mode.isDesktopScope ? () {} : null,
          body: const SizedBox.expand(),
        ),
  ),
  mode: mode,
  overrides: [
    ...homeOverrides(
      vpn: FakeVpnService(),
      db: db,
      subscriptions: _subscriptions(),
      notices: items,
      noticesStream: stream,
    ),
    if (clock == null)
      noticeMomentProvider.overrideWithValue(_now)
    else
      clockProvider.overrideWithValue(clock),
  ],
);

Finder get _bell =>
    find.bySemanticsLabel(_translations.accessibility.notifications).first;

Future<void> _openFromBell(WidgetTester tester) async {
  await tester.tap(_bell);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  });

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets('the bell opens the centre and closes it again on $mode', (
      tester,
    ) async {
      await _pumpShellWithBell(
        tester,
        mode: mode,
        items: [_announcement(1, 1, 'Example VPN', 'News')],
      );
      expect(find.byType(GlitchDrawer), findsNothing);

      await _openFromBell(tester);
      expect(find.byType(GlitchDrawer), findsOneWidget);

      await _openFromBell(tester);
      expect(find.byType(GlitchDrawer), findsNothing);
    });
  }

  testWidgets('each opening counts its dates from the clock of that moment', (
    tester,
  ) async {
    var clock = DateTime(2026, 12, 3, 23, 30);
    await _pumpShellWithBell(
      tester,
      clock: () => clock,
      items: [
        NoticeItem(
          id: 1,
          kind: NoticeKind.announcement,
          providerId: 1,
          providerName: 'Example VPN',
          text: 'Late news',
          arrivedAt: DateTime(2026, 12, 3, 23),
        ),
      ],
    );

    await _openFromBell(tester);
    expect(find.text('TODAY'), findsOneWidget);
    await _openFromBell(tester);

    clock = DateTime(2026, 12, 4, 0, 30);
    await _openFromBell(tester);

    expect(find.text('TODAY'), findsNothing);
    expect(find.text('THIS WEEK'), findsOneWidget);
  });

  test('a daylight-saving night does not make a day vanish', () {
    // 29 March 2026 is 23 hours long in Central Europe.
    final groups = groupNotices([
      NoticeEntry(
        noticeId: 1,
        kind: NoticeKind.announcement,
        arrivedAt: DateTime(2026, 3, 29, 12),
        unread: false,
      ),
    ], DateTime(2026, 3, 30, 12));

    expect(groups.single.day, NoticeDay.thisWeek);
  });

  group('on a phone', () {
    final items = [
      _announcement(1, 1, 'Example VPN', 'One'),
      _announcement(2, 2, 'SecureNet VPN', 'Two'),
    ];

    testWidgets('the filter has the width it is drawn at', (tester) async {
      await _pumpShellWithBell(tester, items: items);
      await _openFromBell(tester);

      expect(tester.getSize(find.byType(GlitchSelect<int?>)).width, 200);
    });

    testWidgets('the Provider sheet marks the one in force with its radio', (
      tester,
    ) async {
      await _pumpShellWithBell(tester, items: items);
      await _openFromBell(tester);

      await tester.tap(find.byType(GlitchSelect<int?>));
      await tester.pumpAndSettle();

      expect(
        tester
            .widgetList<RadioChoiceItem>(find.byType(RadioChoiceItem))
            .where((item) => item.picked)
            .map((item) => item.name),
        [_translations.serverSelection.auto.allProviders],
      );
      expect(find.byType(GlitchDrawer), findsOneWidget);
    });

    testWidgets('the × and the unread dot read their own words', (
      tester,
    ) async {
      await _pumpShellWithBell(tester, items: items);
      await _openFromBell(tester);

      expect(find.bySemanticsLabel(_centre.dismiss), findsWidgets);
      expect(find.bySemanticsLabel(_centre.unread), findsWidgets);
    });
  });

  group('a long list', () {
    final long = [
      for (var i = 1; i <= 60; i++)
        _announcement(
          i,
          1 + i % 2,
          i.isEven ? 'SecureNet VPN' : 'Example VPN',
          'News $i',
          age: Duration(days: i * 2),
        ),
    ];

    // The goldens do not scroll the last card to the system navigation bar.
    for (final bottomInset in [0.0, 48.0]) {
      testWidgets('the last card ends above a system inset of $bottomInset', (
        tester,
      ) async {
        final items = long.take(12).toList();
        final padding = FakeViewPadding(bottom: bottomInset);
        tester.view.padding = padding;
        tester.view.viewPadding = padding;
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.view.resetViewPadding);

        await _pumpShellWithBell(tester, items: items);
        await _openFromBell(tester);
        final list = find.byType(NoticeList);
        await tester.drag(list, const Offset(0, -3000));
        await tester.pumpAndSettle();

        final scroll = tester.state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)),
        );
        expect(scroll.position.pixels, scroll.position.maxScrollExtent);
        final drawer = find.byType(GlitchDrawer);
        final metrics = tester.element(drawer).tokens.metrics;
        final last = find.byKey(ValueKey(items.last.id));
        final screenBottom = ShellMode.mobile.frame.height;
        expect(tester.getBottomLeft(drawer).dy, screenBottom);
        expect(
          tester.getBottomLeft(last).dy,
          closeTo(screenBottom - bottomInset - metrics.spacingSm, 0.01),
        );
      });
    }

    testWidgets('keeps the head and the scrolled group\'s date head pinned', (
      tester,
    ) async {
      await _pumpShellWithBell(tester, items: long);
      await _openFromBell(tester);
      final head = tester.getTopLeft(find.byType(GlitchSelect<int?>)).dy;

      await tester.drag(find.byType(NoticeList), const Offset(0, -1400));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.byType(GlitchSelect<int?>)).dy, head);
      final list = tester.getTopLeft(find.byType(NoticeList)).dy;
      final heads = find.byType(GlitchSectionTitle);
      expect(heads, findsWidgets);
      expect(tester.getTopLeft(heads.first).dy, closeTo(list, 2));
    });

    testWidgets('a date head holds as the list is pulled past its end', (
      tester,
    ) async {
      await _pumpShellWithBell(tester, items: long);
      await _openFromBell(tester);
      final list = find.byType(NoticeList);
      await tester.drag(list, const Offset(0, -20000));
      await tester.pumpAndSettle();
      final position =
          tester
              .state<ScrollableState>(
                find.descendant(of: list, matching: find.byType(Scrollable)),
              )
              .position;
      expect(position.pixels, position.maxScrollExtent);
      double headTop() =>
          tester.getTopLeft(find.byType(GlitchSectionTitle).first).dy;
      expect(headTop(), closeTo(tester.getTopLeft(list).dy, 2));

      await expectHeldWhilePulledUp(
        tester,
        at: tester.getCenter(list),
        held: headTop,
      );
    });

    for (final (name, scrolled, offset) in [
      ('end', -20000.0, const Offset(0, -60)),
      ('start', 0.0, const Offset(0, 60)),
    ]) {
      testWidgets('and as it is flung from its very $name', (tester) async {
        await _pumpShellWithBell(tester, items: long);
        await _openFromBell(tester);
        final list = find.byType(NoticeList);
        await tester.drag(list, Offset(0, scrolled));
        await tester.pumpAndSettle();
        await expectHeldWhileFlung(
          tester,
          at: tester.getCenter(list),
          offset: offset,
          held:
              () => [
                for (final head in find.byType(GlitchSectionTitle).evaluate())
                  tester.getTopLeft(find.byWidget(head.widget)).dy,
              ],
        );
      });
    }

    testWidgets('pulses a dot once, not again when scrolling builds its card '
        'anew', (tester) async {
      await _pumpShellWithBell(tester, items: long);
      await _openFromBell(tester);
      GlitchInboxCard first() =>
          tester.widget<GlitchInboxCard>(find.byType(GlitchInboxCard).first);
      expect(first().pulses, isTrue);

      await tester.drag(find.byType(NoticeList), const Offset(0, -6000));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(NoticeList), const Offset(0, 12000));
      await tester.pumpAndSettle();

      expect(first().pulses, isFalse);
    });
  });

  group('against the store', () {
    late AppDatabase db;
    late NoticeRepository notices;
    late StreamController<List<NoticeItem>> feed;
    late List<NoticeItem> current;
    late int glitch;
    late int secure;

    Future<void> sync(WidgetTester tester) async {
      await tester.runAsync(() async {
        current = await notices.watchVisible().first;
        feed.add(current);
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pump();
    }

    Future<List<Notice>> stored(WidgetTester tester) async =>
        (await tester.runAsync(() => storedNotices(db)))!;

    Future<void> open(
      WidgetTester tester, {
      ShellMode mode = ShellMode.desktopSimple,
    }) async {
      db = inMemoryStore();
      notices = NoticeRepository(db);
      feed = StreamController<List<NoticeItem>>.broadcast();
      addTearDown(feed.close);

      await tester.runAsync(() async {
        final subscriptions = SubscriptionRepository(db);
        glitch =
            valueOf(
              await subscriptions.createSubscription('https://g.example/sub'),
            ).providerId;
        secure =
            valueOf(
              await subscriptions.createSubscription('https://s.example/sub'),
            ).providerId;
        for (final (id, name) in [
          (glitch, 'Example VPN'),
          (secure, 'SecureNet'),
        ]) {
          await subscriptions.applySuccess(
            id,
            at: _now.subtract(const Duration(days: 30)),
            title: name,
          );
        }
        await notices.recordAnnouncement(
          glitch,
          'Glitch one',
          at: _now.subtract(const Duration(hours: 1)),
        );
        await notices.recordAnnouncement(
          secure,
          'Secure one',
          at: _now.subtract(const Duration(hours: 2)),
        );
        current = await notices.watchVisible().first;
      });

      await _pumpShellWithBell(
        tester,
        mode: mode,
        items: const [],
        db: db,
        stream: () async* {
          yield current;
          yield* feed.stream;
        }(),
      );
      await _openFromBell(tester);
    }

    Future<void> filterTo(WidgetTester tester, String name) async {
      await tester.tap(find.byType(GlitchSelect<int?>));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(GlitchMenuPanel),
          matching: find.text(name),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> clearAll(WidgetTester tester) async {
      await tester.tap(
        find.bySemanticsLabel(_translations.accessibility.moreOptions),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_centre.clearAll));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await sync(tester);
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('Clear all under a filter dismisses that provider\'s notices '
        'only, and the list falls back to All providers', (tester) async {
      await open(tester);

      await filterTo(tester, 'SecureNet');
      await clearAll(tester);

      final rows = await stored(tester);
      expect(
        rows.singleWhere((n) => n.providerId == secure).dismissedAt,
        isNotNull,
      );
      expect(
        rows.singleWhere((n) => n.providerId == glitch).dismissedAt,
        isNull,
      );
      // The filtered provider has nothing left: the list shows All providers.
      expect(find.text('Glitch one', findRichText: true), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(GlitchSelect<int?>),
          matching: find.text(_translations.serverSelection.auto.allProviders),
        ),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
    });

    testWidgets(
      'a notice that arrives after Clear all stays listed, and Undo brings '
      'back the cleared ones beside it',
      (tester) async {
        await open(tester);

        await clearAll(tester);
        await tester.runAsync(
          () => notices.recordAnnouncement(
            glitch,
            'Glitch two',
            at: _now.add(const Duration(minutes: 1)),
          ),
        );
        await sync(tester);

        expect(find.text('Glitch two', findRichText: true), findsOneWidget);

        await tester.tap(find.text(_translations.common.undo));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await sync(tester);

        final shown = tester.widgetList<GlitchInboxCard>(
          find.byType(GlitchInboxCard),
        );
        expect(shown, hasLength(3));
        final rows = await stored(tester);
        expect(rows.where((n) => n.dismissedAt != null), isEmpty);
        await tester.pumpAndSettle();
      },
    );

    testWidgets('closing reads what was shown, not a notice that arrived under '
        'a filter that hid it', (tester) async {
      await open(tester);

      await filterTo(tester, 'Example VPN');
      await tester.runAsync(
        () => notices.recordAnnouncement(
          secure,
          'Secure two',
          at: _now.add(const Duration(minutes: 1)),
        ),
      );
      await sync(tester);

      await tester.tap(_bell);
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));

      final rows = await stored(tester);
      expect(rows.singleWhere((n) => n.body == 'Secure two').readAt, isNull);
      expect(rows.singleWhere((n) => n.body == 'Secure one').readAt, isNotNull);
      expect(rows.singleWhere((n) => n.body == 'Glitch one').readAt, isNotNull);
    });
  });
}
