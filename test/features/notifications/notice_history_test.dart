// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_inbox_card.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_select.dart';
import 'package:glitch_vpn/core/ui/glitch_sheet.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/notifications/application/notice_centre.dart';
import 'package:glitch_vpn/features/notifications/application/notices.dart';
import 'package:glitch_vpn/features/notifications/presentation/notification_centre.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';
import '../../support/stored_notices.dart';

final _translations = AppLocale.en.translations;
final _centre = _translations.notificationCentre;

/// The moment the history is counted from, a local time so a date head does not
/// move with the machine's zone.
final _now = DateTime(2026, 12, 3, 12);

NoticeItem _item(
  int id,
  NoticeKind kind, {
  Duration age = const Duration(hours: 1),
  int? providerId,
  String? providerName,
  String? text,
  DateTime? endsAt,
  String? version,
  bool security = false,
  int? statusCode,
  bool unread = true,
  DateTime? withdrawnAt,
}) => NoticeItem(
  id: id,
  kind: kind,
  providerId: providerId,
  providerName: providerName,
  text: text,
  endsAt: endsAt,
  version: version,
  security: security,
  statusCode: statusCode,
  arrivedAt: _now.subtract(age),
  readAt: unread ? null : _now.subtract(age),
  withdrawnAt: withdrawnAt,
);

final _history = [
  _item(
    1,
    NoticeKind.announcement,
    providerId: 1,
    providerName: 'Glitch VPN',
    text: 'Servers restart tonight',
    age: const Duration(minutes: 12),
  ),
  _item(
    2,
    NoticeKind.subscriptionEnding,
    providerId: 1,
    providerName: 'Glitch VPN',
    endsAt: DateTime(2026, 12, 4, 12),
    age: const Duration(hours: 2),
  ),
  _item(
    3,
    NoticeKind.newVersion,
    version: '1.4.1',
    security: true,
    age: const Duration(days: 1),
  ),
  _item(
    4,
    NoticeKind.updateRefused,
    providerId: 2,
    providerName: 'SecureNet VPN',
    statusCode: 403,
    text: 'Key revoked',
    age: const Duration(days: 2),
    unread: false,
  ),
  _item(
    5,
    NoticeKind.subscriptionEnded,
    providerId: 3,
    providerName: 'VPN Cloud',
    age: const Duration(days: 3),
    unread: false,
  ),
  _item(
    6,
    NoticeKind.announcement,
    providerId: 2,
    providerName: 'SecureNet VPN',
    text: 'Hysteria2 servers are in the list',
    age: const Duration(days: 12),
    unread: false,
  ),
  _item(
    7,
    NoticeKind.newVersion,
    version: '1.4.0',
    age: const Duration(days: 400),
    unread: false,
  ),
];

Future<({BuildContext context, WidgetRef ref})> _openStatic(
  WidgetTester tester, {
  ShellMode mode = ShellMode.mobile,
  List<NoticeItem>? items,
  Map<int, SubscriptionWithProvider>? subscriptions,
  ValueChanged<NoticeEntry>? onUpdate,
}) async {
  final host = await pumpPanelHost(
    tester,
    mode: mode,
    size: const Size(390, 2400),
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
        subscriptions:
            subscriptions ??
            {
              1: subscriptionWithProvider(
                providerId: 1,
                providerName: 'Glitch VPN',
                webPageUrl: 'https://glitchvpn.net/account',
              ),
              2: subscriptionWithProvider(
                providerId: 2,
                providerName: 'SecureNet VPN',
              ),
              3: subscriptionWithProvider(
                providerId: 3,
                providerName: 'VPN Cloud',
              ),
            },
        notices: items ?? _history,
      ),
      noticeMomentProvider.overrideWithValue(_now),
    ],
  );
  unawaited(showNotificationCentre(host.context, host.ref, onUpdate: onUpdate));
  await tester.pumpAndSettle();
  return host;
}

/// A name in the open filter's list, which a card's title may share.
Finder _choice(String name) => find.descendant(
  of: find.byType(GlitchMenuPanel),
  matching: find.text(name),
);

Finder _card(String text) => find.ancestor(
  of: find.text(text, findRichText: true),
  matching: find.byType(GlitchInboxCard),
);

NoticeEntry _entryAt(DateTime arrivedAt) => NoticeEntry(
  noticeId: arrivedAt.millisecondsSinceEpoch,
  kind: NoticeKind.announcement,
  arrivedAt: arrivedAt,
  unread: false,
);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    // The app's material delegates load the date symbols the heads read.
    await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  });

  group('the history', () {
    testWidgets('stands under date heads, newest first', (tester) async {
      await _openStatic(tester);

      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('THIS WEEK'), findsOneWidget);
      expect(find.text('NOVEMBER'), findsOneWidget);
      expect(find.text('NOVEMBER 2025'), findsNothing);

      final today = tester.getTopLeft(find.text('TODAY')).dy;
      final thisWeek = tester.getTopLeft(find.text('THIS WEEK')).dy;
      expect(today, lessThan(thisWeek));
      expect(
        tester
            .getTopLeft(
              find.text('Servers restart tonight', findRichText: true),
            )
            .dy,
        lessThan(tester.getTopLeft(find.text(_centre.kind.security.title)).dy),
      );
    });

    testWidgets('keeps a year in the head of an earlier year', (tester) async {
      await _openStatic(
        tester,
        items: [
          _item(
            1,
            NoticeKind.announcement,
            providerId: 1,
            providerName: 'Glitch VPN',
            text: 'Old',
            age: const Duration(days: 400),
          ),
        ],
      );

      expect(find.text('OCTOBER 2025'), findsOneWidget);
    });

    testWidgets('builds only the cards in view', (tester) async {
      await _openStatic(
        tester,
        items: [
          for (var i = 1; i <= 200; i++)
            _item(
              i,
              NoticeKind.announcement,
              providerId: 1,
              providerName: 'Glitch VPN',
              text: 'News $i',
              age: Duration(hours: i),
            ),
        ],
      );

      expect(
        tester.widgetList(find.byType(GlitchInboxCard)).length,
        lessThan(30),
      );
    });
  });

  test('notices fall under Today, This week for the six days before it, then '
      'their month', () {
    final groups = groupNotices([
      _entryAt(DateTime(2026, 12, 3, 0, 5)),
      _entryAt(DateTime(2026, 12, 2, 23, 59)),
      _entryAt(DateTime(2026, 11, 27, 8)),
      _entryAt(DateTime(2026, 11, 26, 8)),
      _entryAt(DateTime(2026, 11, 2)),
      _entryAt(DateTime(2025, 12, 1)),
    ], _now);

    expect(groups.map((g) => g.day), [
      NoticeDay.today,
      NoticeDay.thisWeek,
      NoticeDay.month,
      NoticeDay.month,
    ]);
    expect(groups.map((g) => g.entries.length), [1, 2, 2, 1]);
    expect(groups[2].month, DateTime(2026, 11));
    expect(groups[3].month, DateTime(2025, 12));
  });

  group('each kind', () {
    testWidgets('an announcement has the provider as its title and no glyph', (
      tester,
    ) async {
      await _openStatic(tester);

      final card = tester.widget<GlitchInboxCard>(
        _card('Servers restart tonight'),
      );
      expect(card.title, 'Glitch VPN');
      expect(card.icon, isNull);
      expect(card.action, isNull);
      expect(card.unread, isTrue);
    });

    testWidgets('a subscription ending names the date and offers Renew', (
      tester,
    ) async {
      await _openStatic(tester);

      final card = tester.widget<GlitchInboxCard>(
        find.byWidgetPredicate(
          (w) =>
              w is GlitchInboxCard && w.title == 'Glitch VPN' && w.icon != null,
          description: 'the ending',
        ),
      );
      expect(card.title, 'Glitch VPN');
      expect(card.action!.label, _centre.action.renew);
      expect(
        find.textContaining('This subscription ends in', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('4 December', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('an ended subscription without a site has no action', (
      tester,
    ) async {
      await _openStatic(tester);

      final card = tester.widget<GlitchInboxCard>(
        _card(_translations.subscription.ended),
      );
      expect(card.title, 'VPN Cloud');
      expect(card.action, isNull);
    });

    testWidgets('a security update takes the warning look and an ordinary '
        'Update', (tester) async {
      var updated = 0;
      await _openStatic(tester, onUpdate: (_) => updated++);

      final card = tester.widget<GlitchInboxCard>(
        _card('Glitch VPN 1.4.1 fixes a security issue'),
      );
      expect(card.title, _centre.kind.security.title);
      expect(card.warning, isTrue);
      expect(card.action!.label, _translations.appUpdate.update);

      await tester.tap(find.text(_translations.appUpdate.update).first);
      expect(updated, 1);
    });

    testWidgets('a version notice is an ordinary card', (tester) async {
      await _openStatic(
        tester,
        items: [_item(1, NoticeKind.newVersion, version: '1.4.0')],
      );

      final card = tester.widget<GlitchInboxCard>(
        _card('Glitch VPN 1.4.0 is available'),
      );
      expect(card.warning, isFalse);
      expect(card.action!.label, _translations.appUpdate.update);
    });

    testWidgets('an older version card has no Update', (tester) async {
      await _openStatic(tester, onUpdate: (_) {});
      await tester.scrollUntilVisible(
        find.text(_centre.kind.version.title),
        200,
        scrollable: find.byType(Scrollable).last,
      );

      final newer = tester.widget<GlitchInboxCard>(
        _card('Glitch VPN 1.4.1 fixes a security issue'),
      );
      final older = tester.widget<GlitchInboxCard>(
        _card('Glitch VPN 1.4.0 is available'),
      );
      expect(newer.action!.label, _translations.appUpdate.update);
      expect(older.action, isNull);
    });

    testWidgets('a withdrawn version card has no Update', (tester) async {
      await _openStatic(
        tester,
        items: [
          _item(
            1,
            NoticeKind.newVersion,
            version: '1.3.0',
            withdrawnAt: _now.subtract(const Duration(minutes: 5)),
          ),
        ],
        onUpdate: (_) {},
      );

      final card = tester.widget<GlitchInboxCard>(
        _card('Glitch VPN 1.3.0 is available'),
      );
      expect(card.action, isNull);
    });

    testWidgets('the installed version card has no Update', (tester) async {
      // pumpScreen runs at appVersion 1.0.1.
      await _openStatic(
        tester,
        items: [_item(1, NoticeKind.newVersion, version: '1.0.1')],
        onUpdate: (_) {},
      );

      final card = tester.widget<GlitchInboxCard>(
        _card('Glitch VPN 1.0.1 is available'),
      );
      expect(card.action, isNull);
    });

    testWidgets('a refusal shows the code and the answer muted at the bottom', (
      tester,
    ) async {
      await _openStatic(tester);

      expect(find.text('HTTP 403'), findsOneWidget);
      expect(find.text('Key revoked'), findsOneWidget);
      final card = tester.widget<GlitchInboxCard>(
        _card(_centre.kind.refused.text),
      );
      expect(card.action, isNull);
    });

    testWidgets('Update is disabled where nothing handles it', (tester) async {
      await _openStatic(tester);

      final card = tester.widget<GlitchInboxCard>(
        _card('Glitch VPN 1.4.1 fixes a security issue'),
      );
      expect(card.action!.onPressed, isNull);
    });
  });

  group('the filter', () {
    testWidgets('narrows to a provider: its announcements and notices, not '
        'the app\'s version', (tester) async {
      await _openStatic(tester, mode: ShellMode.desktopSimple);

      await tester.tap(find.byType(GlitchSelect<int?>));
      await tester.pumpAndSettle();
      await tester.tap(_choice('SecureNet VPN'));
      await tester.pumpAndSettle();

      expect(
        find.text('Hysteria2 servers are in the list', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('HTTP 403'), findsOneWidget);
      expect(
        find.text('Servers restart tonight', findRichText: true),
        findsNothing,
      );
      expect(find.text(_centre.kind.security.title), findsNothing);
    });

    testWidgets('lists All providers first and the providers by name', (
      tester,
    ) async {
      await _openStatic(tester, mode: ShellMode.desktopSimple);

      await tester.tap(find.byType(GlitchSelect<int?>));
      await tester.pumpAndSettle();

      final tops = [
        for (final name in [
          _translations.serverSelection.auto.allProviders,
          'Glitch VPN',
          'SecureNet VPN',
          'VPN Cloud',
        ])
          tester.getTopLeft(_choice(name)).dy,
      ];
      expect(tops, [...tops]..sort());
    });

    testWidgets('opens a sheet on the phone', (tester) async {
      await _openStatic(tester);

      await tester.tap(find.byType(GlitchSelect<int?>));
      await tester.pumpAndSettle();

      expect(find.text(_translations.connectionInfo.provider), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(GlitchSheet),
          matching: find.text('VPN Cloud'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(_translations.subscription.ended), findsOneWidget);
      expect(
        find.text('Servers restart tonight', findRichText: true),
        findsNothing,
      );
    });
  });

  group('writing to the store', () {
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

    Future<void> open(
      WidgetTester tester, {
      ShellMode mode = ShellMode.mobile,
    }) async {
      db = inMemoryStore();
      notices = NoticeRepository(db);
      feed = StreamController<List<NoticeItem>>.broadcast();
      addTearDown(feed.close);

      await tester.runAsync(() async {
        final subscriptions = SubscriptionRepository(db);
        glitch =
            valueOf(
              await subscriptions.createSubscription(
                'https://glitch.example/sub',
              ),
            ).providerId;
        secure =
            valueOf(
              await subscriptions.createSubscription(
                'https://secure.example/sub',
              ),
            ).providerId;
        for (final (id, name) in [
          (glitch, 'Glitch VPN'),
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
          'Servers restart tonight',
          at: _now.subtract(const Duration(hours: 1)),
        );
        await notices.recordAnnouncement(
          secure,
          'Maintenance is over',
          at: _now.subtract(const Duration(hours: 2)),
        );
        current = await notices.watchVisible().first;
      });

      final host = await pumpPanelHost(
        tester,
        mode: mode,
        overrides: [
          ...homeOverrides(
            vpn: FakeVpnService(),
            db: db,
            noticesStream: () async* {
              yield current;
              yield* feed.stream;
            }(),
          ),
          noticeMomentProvider.overrideWithValue(_now),
        ],
      );
      unawaited(showNotificationCentre(host.context, host.ref));
      await tester.pumpAndSettle();
    }

    Future<void> chooseClearAll(WidgetTester tester) async {
      await tester.tap(
        find.bySemanticsLabel(_translations.accessibility.moreOptions),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_centre.clearAll));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await sync(tester);
      // Not settled: the toast's own timer runs the Undo window out.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('Mark all as read marks every shown notice and keeps the '
        'cards open', (tester) async {
      await open(tester);
      expect(
        (await tester.runAsync(
          () => storedNotices(db),
        ))!.every((n) => n.readAt == null),
        isTrue,
      );

      await tester.tap(find.bySemanticsLabel(_centre.markAllRead));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await sync(tester);

      expect(
        (await tester.runAsync(
          () => storedNotices(db),
        ))!.every((n) => n.readAt != null),
        isTrue,
      );
      expect(find.byType(GlitchInboxCard), findsNWidgets(2));
    });

    testWidgets('Mark all as read under a filter reads that provider only', (
      tester,
    ) async {
      await open(tester, mode: ShellMode.desktopSimple);

      await tester.tap(find.byType(GlitchSelect<int?>));
      await tester.pumpAndSettle();
      await tester.tap(_choice('SecureNet'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(_centre.markAllRead));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));

      final stored = await tester.runAsync(() => storedNotices(db));
      expect(
        stored!.singleWhere((n) => n.providerId == secure).readAt,
        isNotNull,
      );
      expect(stored.singleWhere((n) => n.providerId == glitch).readAt, isNull);
    });

    testWidgets('Clear all dismisses every notice at once', (tester) async {
      await open(tester);

      await chooseClearAll(tester);

      expect(find.byType(GlitchInboxCard), findsNothing);
      expect(find.text(_centre.cleared), findsOneWidget);
      expect(
        (await tester.runAsync(
          () => storedNotices(db),
        ))!.every((n) => n.dismissedAt != null),
        isTrue,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('Undo restores the notices that were shown', (tester) async {
      await open(tester);

      await chooseClearAll(tester);
      await tester.tap(find.text(_translations.common.undo));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await sync(tester);

      expect(find.byType(GlitchInboxCard), findsNWidgets(2));
      expect(
        (await tester.runAsync(
          () => storedNotices(db),
        ))!.every((n) => n.dismissedAt == null),
        isTrue,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('× dismisses one notice and leaves the rest', (tester) async {
      await open(tester);

      // The newest card is Glitch VPN's.
      await tester.tap(
        find.descendant(
          of: find.byType(GlitchInboxCard).first,
          matching: find.byType(GlitchButton),
        ),
      );
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));

      final stored = await tester.runAsync(() => storedNotices(db));
      expect(
        stored!.singleWhere((n) => n.providerId == glitch).dismissedAt,
        isNotNull,
      );
      expect(
        stored.singleWhere((n) => n.providerId == secure).dismissedAt,
        isNull,
      );
    });

    testWidgets('closing the centre reads what it showed', (tester) async {
      await open(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));

      expect(
        (await tester.runAsync(
          () => storedNotices(db),
        ))!.every((n) => n.readAt != null),
        isTrue,
      );
    });
  });
}
