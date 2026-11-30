// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/power_button.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/features/home/presentation/home_connect.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(WidgetTester tester, {required bool reduceMotion}) =>
      pumpScreen(
        tester,
        HomeConnect(
          phase: ConnectionPhase.disconnected,
          animate: false,
          onPressed: () {},
        ),
        reduceMotion: reduceMotion,
      );

  testWidgets('Connect is the mascot outside Reduce motion', (tester) async {
    await pump(tester, reduceMotion: false);
    expect(find.byType(ConnectButton), findsOneWidget);
    expect(find.byType(PowerButton), findsNothing);
  });

  testWidgets('Connect is the power button under Reduce motion', (
    tester,
  ) async {
    await pump(tester, reduceMotion: true);
    expect(find.byType(PowerButton), findsOneWidget);
    expect(find.byType(ConnectButton), findsNothing);
  });

  testWidgets('the toggle switches it without a restart', (tester) async {
    await pump(tester, reduceMotion: false);
    await pump(tester, reduceMotion: true);
    expect(find.byType(PowerButton), findsOneWidget);

    await pump(tester, reduceMotion: false);
    expect(find.byType(ConnectButton), findsOneWidget);
  });

  testWidgets('the mascot slot sets the power button\'s size', (tester) async {
    await pumpScreen(
      tester,
      HomeConnect(
        phase: ConnectionPhase.disconnected,
        animate: false,
        mascotWidth: 151.9,
        onPressed: () {},
      ),
      reduceMotion: true,
    );
    expect(
      tester.widget<PowerButton>(find.byType(PowerButton)).size,
      PowerButtonSize.medium,
    );
  });
}
