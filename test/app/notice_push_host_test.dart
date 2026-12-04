// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io' show Platform;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/background_refresh_host.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/notifications/presentation/notice_toast_listener.dart';

import '../support/fake_notice_push_texts.dart';
import '../support/pump_screen.dart';
import '../support/results.dart';

// The desktop has no system shade: a notice a refresh records while the window
// is on screen reaches the interface as a toast, through the host the app root
// watches. Android's own path posts to the shade instead.
void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'a notice recorded while the window is on screen raises the toast',
    (tester) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final notices = NoticeRepository(db);
      final providerId =
          valueOf(
            await SubscriptionRepository(
              db,
            ).createSubscription('https://panel.example.com/sub'),
          ).providerId;

      await pumpScreen(
        tester,
        const NoticeToastListener(child: SizedBox.expand()),
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          noticePushTextsProvider.overrideWithValue(FakeNoticePushTexts()),
          appOnScreenProvider.overrideWithValue(() => true),
        ],
        // The toast counts down on a ticker.
        tickersEnabled: true,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NoticeToastListener)),
      );
      container.read(backgroundRefreshHostProvider);

      await tester.runAsync(() async {
        await notices.recordAnnouncement(
          providerId,
          'Maintenance on **Friday**',
          at: DateTime(2026, 8, 1),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
      await tester.pump();

      expect(find.text('Maintenance on Friday'), findsOneWidget);

      // A drift stream closes on a timer the tree's disposal starts.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    },
    skip: Platform.isAndroid,
  );
}
