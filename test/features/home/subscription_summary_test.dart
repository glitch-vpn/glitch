// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/notice_text.dart';
import 'package:glitch/core/ui/traffic_bar.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/presentation/subscription_summary.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

/// The moment every date in these frames is counted from.
final _now = DateTime(2026, 8, 26, 13, 4);

void main() {
  setUpAll(loadAppFonts);

  group('the subscription summary', () {
    Future<void> pumpSummary(
      WidgetTester tester,
      SubscriptionWithProvider subscription,
    ) async {
      await pumpHome(
        tester,
        root: SingleChildScrollView(
          child: SubscriptionSummary(
            group: const ProviderGroupKey(1),
            subscription: subscription,
            serverCount: 30,
            onMeasurePings: () {},
            refreshing: false,
            onRefresh: () {},
          ),
        ),
        overrides: [clockProvider.overrideWithValue(() => _now)],
      );
    }

    testWidgets('a device limit takes precedence over the kept list state', (
      tester,
    ) async {
      for (final state in SubscriptionState.values) {
        await pumpSummary(
          tester,
          subscriptionWithProvider(
            state: state,
            refusalText: 'Subscription expired',
            noServers: const NoServers(
              NoServersReason.deviceLimit,
              keepsServers: true,
            ),
          ),
        );
        expect(
          find.text(_labels.subscription.noServers.deviceLimit),
          findsOneWidget,
        );
        expect(find.byType(NoticeText), findsNothing);
      }
    });

    testWidgets('a refusal over saved servers dates the next allowance', (
      tester,
    ) async {
      await pumpSummary(
        tester,
        subscriptionWithProvider(
          state: SubscriptionState.ended,
          noServers: NoServers(
            NoServersReason.trafficUsed,
            keepsServers: true,
            refillAt: DateTime(2026, 9, 12),
          ),
        ),
      );
      expect(find.text('Traffic used up'), findsOneWidget);
      expect(find.text('Resets 12.09'), findsOneWidget);
    });

    testWidgets('draws the bar and the end of a metered plan', (tester) async {
      await pumpSummary(
        tester,
        subscriptionWithProvider(
          trafficUp: 10 * gb,
          trafficTotal: 20 * gb,
          expiresAt: DateTime(2026, 10),
        ),
      );

      expect(find.byType(TrafficBar), findsOneWidget);
      expect(find.text('10 GB / 20 GB'), findsOneWidget);
      expect(
        find.text(_labels.subscription.expires(date: '01.10.2026')),
        findsOne,
      );
    });

    testWidgets('draws no bar and no limit for an unlimited plan', (
      tester,
    ) async {
      await pumpSummary(
        tester,
        subscriptionWithProvider(
          trafficUp: 10 * gb,
          expiresAt: DateTime(2026, 10),
        ),
      );

      expect(find.byType(TrafficBar), findsNothing);
      expect(find.textContaining('GB'), findsNothing);
      expect(
        find.text(_labels.subscription.expires(date: '01.10.2026')),
        findsOne,
      );
    });

    testWidgets('says the limit is reached and dates its refill', (
      tester,
    ) async {
      await pumpSummary(
        tester,
        subscriptionWithProvider(
          trafficUp: 20 * gb,
          trafficTotal: 20 * gb,
          expiresAt: DateTime(2026, 8, 1),
          refillAt: DateTime(2026, 9, 12),
        ),
      );

      expect(find.text('20 GB / 20 GB'), findsOneWidget);
      expect(find.text(_labels.subscription.expired), findsOneWidget);
      expect(find.text(_labels.subscription.refill(date: '12.09')), findsOne);
    });

    testWidgets('names the limit as reached when nothing refills it', (
      tester,
    ) async {
      await pumpSummary(
        tester,
        subscriptionWithProvider(
          trafficUp: 20 * gb,
          trafficTotal: 20 * gb,
          expiresAt: DateTime(2026, 10),
        ),
      );

      expect(
        find.text(_labels.serverSelection.summary.limitReached),
        findsOneWidget,
      );
    });

    testWidgets('draws one danger line when payment is required', (
      tester,
    ) async {
      await pumpSummary(
        tester,
        subscriptionWithProvider(
          state: SubscriptionState.paymentRequired,
          trafficTotal: 20 * gb,
        ),
      );

      expect(find.text(_labels.subscription.paymentRequired), findsOneWidget);
      expect(find.byType(TrafficBar), findsNothing);
    });

    testWidgets('draws the refusal of a provider that rejected the update', (
      tester,
    ) async {
      await pumpSummary(
        tester,
        subscriptionWithProvider(
          state: SubscriptionState.rejected,
          refusalText: 'Renew at https://pay.example/plan',
        ),
      );

      expect(find.text(_labels.subscription.updateRejected), findsOneWidget);
      expect(
        tester.widget<NoticeText>(find.byType(NoticeText)).text,
        'Renew at https://pay.example/plan',
      );
    });

    testWidgets('counts the servers of the provider', (tester) async {
      await pumpSummary(tester, subscriptionWithProvider());

      expect(
        find.text(_labels.serverSelection.serverCount(n: 30)),
        findsOneWidget,
      );
    });

    testWidgets('warns about an insecure address', (tester) async {
      await pumpSummary(tester, subscriptionWithProvider(insecure: true));

      expect(find.text(_labels.subscription.insecure), findsOneWidget);
    });

    testWidgets('offers Account and Support only where there are links', (
      tester,
    ) async {
      await pumpSummary(tester, subscriptionWithProvider());

      expect(find.byType(GlitchButton), findsNWidgets(2));
    });

    testWidgets('draws its actions as ghost icon buttons, as K11 does', (
      tester,
    ) async {
      await pumpHome(
        tester,
        root: SingleChildScrollView(
          child: SubscriptionSummary(
            group: const ProviderGroupKey(1),
            subscription: subscriptionWithProvider(),
            serverCount: 30,
            onMeasurePings: () {},
            refreshing: false,
            onRefresh: () {},
            onOpenAccount: () {},
            onOpenSupport: () {},
          ),
        ),
        overrides: [clockProvider.overrideWithValue(() => _now)],
      );

      final buttons = tester.widgetList<GlitchButton>(
        find.byType(GlitchButton),
      );
      expect(buttons, hasLength(4));
      expect(
        buttons.map((button) => button.type),
        everyElement(GlitchButtonType.iconButton),
      );
      expect(buttons.any((button) => button.tonal), isFalse);
    });
  });
}
