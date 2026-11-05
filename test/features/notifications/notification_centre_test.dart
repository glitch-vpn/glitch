// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_inbox_card.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/notifications/application/announcements.dart';
import 'package:glitch_vpn/features/notifications/presentation/notification_centre.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';

final _translations = AppLocale.en.translations;

/// A subscription with [announce] stored for real, and the centre opened over
/// a shell that reads its projection as a value: a drift stream outlives the
/// widget tree.
class _Centre {
  _Centre(this.tester);

  final WidgetTester tester;
  late final SubscriptionRepository repository;
  late final int providerId;

  Future<void> open(String? announce) async {
    final db = inMemoryStore();
    repository = SubscriptionRepository(db);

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
            title: 'Glitch VPN',
            announce: announce,
          );
          return repository.watchAll().first;
        }))!;

    final host = await pumpPanelHost(
      tester,
      overrides: [
        ...homeOverrides(
          vpn: FakeVpnService(),
          db: db,
          subscriptions: {for (final row in snapshot) row.providerId: row},
        ),
        announcementMomentProvider.overrideWithValue(
          DateTime.utc(2026, 8, 5, 12),
        ),
      ],
    );

    unawaited(showNotificationCentre(host.context, host.ref));
    await tester.pumpAndSettle();
  }

  Future<AnnouncementReading> reading() async =>
      (await tester.runAsync(
        () => repository.read(providerId),
      ))!.announceReading;

  Future<void> close() async {
    await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a card is unread while the centre is open and read once it '
      'closes', (tester) async {
    final centre = _Centre(tester);
    await centre.open('Servers restart tonight');

    expect(
      find.text('Servers restart tonight', findRichText: true),
      findsOneWidget,
    );
    expect(await centre.reading(), AnnouncementReading.unread);

    await centre.close();

    expect(await centre.reading(), AnnouncementReading.read);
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

    await tester.tap(find.bySemanticsLabel(_translations.accessibility.close));
    await tester.pumpAndSettle();

    expect(await centre.reading(), AnnouncementReading.dismissed);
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
