// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_container_header.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_inbox_card.dart';
import 'package:glitch/core/ui/glitch_sheet.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/notifications/application/notices.dart';
import 'package:glitch/features/notifications/presentation/notification_centre.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';
import '../../support/stored_notices.dart';

final _translations = AppLocale.en.translations;

/// A subscription with an announcement stored for real, and the centre opened over
/// a shell that reads its projection as a value: a drift stream outlives the
/// widget tree.
class _Centre {
  _Centre(this.tester);

  final WidgetTester tester;
  late final AppDatabase db;
  late final int providerId;

  Future<void> open(
    String? announce, {
    ShellMode mode = ShellMode.mobile,
    Size? viewport,
  }) async {
    db = inMemoryStore();
    final repository = SubscriptionRepository(db);

    final snapshot =
        (await tester.runAsync(() async {
          final created = valueOf(
            await repository.createSubscription(
              'https://panel.example.com/sub',
            ),
          );
          providerId = created.providerId;
          await repository.applySuccess(
            providerId,
            at: DateTime.utc(2026, 8, 5, 10),
            title: 'Example VPN',
            announce: announce,
          );
          return (
            await repository.watchAll().first,
            await NoticeRepository(db).watchVisible().first,
          );
        }))!;

    final host = await pumpPanelHost(
      tester,
      mode: mode,
      overrides: [
        ...homeOverrides(
          vpn: FakeVpnService(),
          db: db,
          subscriptions: {for (final row in snapshot.$1) row.providerId: row},
          notices: snapshot.$2,
        ),
        noticeMomentProvider.overrideWithValue(DateTime.utc(2026, 8, 5, 12)),
      ],
    );

    if (viewport != null) {
      tester.view.physicalSize = viewport;
      await tester.pumpAndSettle();
    }
    unawaited(showNotificationCentre(host.context, host.ref));
    await tester.pumpAndSettle();
  }

  Future<Notice> notice() async =>
      (await tester.runAsync(() => storedNotices(db)))!.single;

  Future<void> close() async {
    await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in [320.0, 390.0, 650.0]) {
    testWidgets('phone drawer fits a $width viewport', (tester) async {
      final centre = _Centre(tester);
      final viewport = Size(width, ShellMode.mobile.frame.height);
      await centre.open('Servers restart tonight', viewport: viewport);

      expect(find.byType(GlitchSheet), findsNothing);
      final drawer = tester.getRect(find.byType(GlitchDrawer));
      // The centre takes the screen's width under the top bar, which stays.
      expect(drawer.left, 0);
      expect(drawer.right, viewport.width);
      expect(drawer.top, GlitchTopBar.mobileHeight);
      expect(drawer.bottom, viewport.height);
      expect(tester.takeException(), isNull);
    });
  }

  // The phone's centre covers the width: no scrim is left to tap. The
  // television's is a section of Settings.
  for (final mode in ShellMode.values.where(
    (mode) => mode != ShellMode.mobile && !mode.isTelevision,
  )) {
    testWidgets('barrier closes $mode centre and marks it read', (
      tester,
    ) async {
      final centre = _Centre(tester);
      await centre.open('Servers restart tonight', mode: mode);
      expect((await centre.notice()).readAt, isNull);

      final drawer = tester.getRect(find.byType(GlitchDrawer));
      await tester.tapAt(Offset(drawer.left - 16, drawer.center.dy));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));

      expect(find.byType(GlitchDrawer), findsNothing);
      expect((await centre.notice()).readAt, isNotNull);
    });
  }

  testWidgets('phone drawer close button marks announcements read', (
    tester,
  ) async {
    final centre = _Centre(tester);
    await centre.open('Servers restart tonight');
    expect((await centre.notice()).readAt, isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(GlitchContainerHeader),
        matching: find.bySemanticsLabel(_translations.accessibility.close),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));

    expect(find.byType(GlitchDrawer), findsNothing);
    expect((await centre.notice()).readAt, isNotNull);
  });

  testWidgets('system back closes phone drawer and marks announcements read', (
    tester,
  ) async {
    final centre = _Centre(tester);
    await centre.open('Servers restart tonight');
    expect((await centre.notice()).readAt, isNull);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));

    expect(find.byType(GlitchDrawer), findsNothing);
    expect((await centre.notice()).readAt, isNotNull);
  });

  testWidgets('a card is unread while the centre is open and read once it '
      'closes', (tester) async {
    final centre = _Centre(tester);
    await centre.open('Servers restart tonight');

    expect(
      find.text('Servers restart tonight', findRichText: true),
      findsOneWidget,
    );
    expect((await centre.notice()).readAt, isNull);
    expect(
      tester.widget<GlitchInboxCard>(find.byType(GlitchInboxCard)).unread,
      isTrue,
    );

    await centre.close();

    expect((await centre.notice()).readAt, isNotNull);
  });

  testWidgets('a card shows when its text arrived, as a distance', (
    tester,
  ) async {
    final centre = _Centre(tester);
    await centre.open('Servers restart tonight');

    expect(
      find.text(_translations.notificationCentre.time.hours(n: 2)),
      findsOneWidget,
    );
  });

  testWidgets('× removes the card until a different text arrives', (
    tester,
  ) async {
    final centre = _Centre(tester);
    await centre.open('Servers restart tonight');

    await tester.tap(
      find.descendant(
        of: find.byType(GlitchInboxCard),
        matching: find.bySemanticsLabel(
          _translations.notificationCentre.dismiss,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect((await centre.notice()).dismissedAt, isNotNull);
  });

  testWidgets('a link in a card asks before it opens, and a bare address is '
      'only text', (tester) async {
    final centre = _Centre(tester);
    await centre.open(
      'Read **this**: [status page](https://status.example.net/a) or '
      'https://other.example.net/b',
    );

    final text = find.text(
      'Read this: status page or https://other.example.net/b',
      findRichText: true,
    );
    expect(text, findsOneWidget);

    // The link's first characters stand after "Read this: ".
    await tester.tapAt(tester.getTopLeft(text) + const Offset(90, 10));
    await tester.pumpAndSettle();

    expect(find.text('Open this link?'), findsOneWidget);
    expect(find.text('status.example.net'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getTopLeft(text) + const Offset(250, 30));
    await tester.pumpAndSettle();
    expect(find.text('Open this link?'), findsNothing);
  });

  testWidgets('with nothing to show the centre says so in one line', (
    tester,
  ) async {
    final centre = _Centre(tester);
    await centre.open(null);

    expect(find.text(_translations.notificationCentre.empty), findsOneWidget);
    expect(find.byType(GlitchInboxCard), findsNothing);
  });

  testWidgets('a 300-character announcement stands whole in its card', (
    tester,
  ) async {
    final text = '${'word ' * 59}word!';
    expect(text.length, 300);
    final centre = _Centre(tester);
    await centre.open(text);

    final body = tester.widget<RichText>(find.text(text, findRichText: true));
    expect(body.maxLines, isNull);
    expect(body.overflow, isNot(TextOverflow.ellipsis));
  });
}
