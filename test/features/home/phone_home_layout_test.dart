// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_status.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

// SM1, SM2, SM6 and SM7 at the frame's 390 x 844: the select column hangs from
// the bottom of the body, 10 above the navigation's 120, so with no status bar
// the button spans 658-714, and with one the bar spans 682-714 and the button
// 618-674. Nothing is reserved for an absent bar.

const _frame = Size(390, 844);
const _columnBottom = 714.0;

final _example = subscriptionProvider(2, 'Example VPN');

Future<void> _pump(
  WidgetTester tester, {
  required bool withSubscription,
  bool metered = true,
}) async {
  final provider = withSubscription ? _example : manualProvider;
  await pumpHome(
    tester,
    root: const HomeScreen(),
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(
            provider: provider,
            servers: [savedServer(1, 'A', providerId: provider.id)],
          ),
        ],
        subscriptions: {
          if (withSubscription)
            provider.id: subscriptionWithProvider(
              providerId: provider.id,
              providerName: 'Example VPN',
              trafficDown: metered ? 3 * 1024 * 1024 * 1024 : null,
              trafficTotal: metered ? 20 * 1024 * 1024 * 1024 : null,
            ),
        },
      ),
      statusBarMomentProvider.overrideWithValue(DateTime(2026, 8, 10, 12)),
      clockProvider.overrideWithValue(() => DateTime(2026, 8, 10, 12)),
    ],
    size: _frame,
  );

  final container = ProviderScope.containerOf(
    tester.element(find.byType(HomeScreen)),
  );
  await container.read(homeControllerProvider.notifier).selectServer(1);
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('puts the button at the bottom when there is no subscription', (
    tester,
  ) async {
    await _pump(tester, withSubscription: false);

    final button = tester.getRect(find.byType(SelectServerButton));
    expect(find.byType(SubscriptionStatusBar), findsNothing);
    expect(button.bottom, _columnBottom);
    expect(button.top, _columnBottom - SelectServerButton.height);
    expect(button.width, SelectServerButton.maxWidth);
  });

  testWidgets('holds no room for a subscription with nothing to show', (
    tester,
  ) async {
    await _pump(tester, withSubscription: true, metered: false);

    final button = tester.getRect(find.byType(SelectServerButton));
    expect(find.byType(SubscriptionStatusBar), findsNothing);
    expect(button.top, _columnBottom - SelectServerButton.height);
    expect(button.bottom, _columnBottom);
  });

  testWidgets('lifts the button over the status bar with a subscription', (
    tester,
  ) async {
    await _pump(tester, withSubscription: true);

    final button = tester.getRect(find.byType(SelectServerButton));
    final bar = tester.getRect(find.byType(SubscriptionStatusBar));
    expect(bar.bottom, _columnBottom);
    expect(button.bottom, bar.top - 8);
    expect(button.top, 618);
    expect(bar.top, 682);
  });

  testWidgets('centres the mascot and its status in the body above', (
    tester,
  ) async {
    await _pump(tester, withSubscription: true);

    final hero = tester
        .getRect(find.byType(ConnectButton))
        .expandToInclude(tester.getRect(find.byType(ConnectionStatus)));
    final columnTop = tester.getRect(find.byType(SelectServerButton)).top;
    expect(hero.center.dy, closeTo(columnTop / 2, 1));
  });
}
