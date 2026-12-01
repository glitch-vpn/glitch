// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/connect_look_provider.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/connect_looks/mascot_look.dart';
import 'package:glitch_vpn/core/ui/connect_looks/orbit_look.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/features/home/presentation/home_connect.dart';

import '../../support/pump_screen.dart';
import '../../support/recording_connect_look.dart';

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

  Type lookType(WidgetTester tester) =>
      tester.widget<ConnectButton>(find.byType(ConnectButton)).look.runtimeType;

  testWidgets('Connect wears the mascot outside Reduce motion', (tester) async {
    await pump(tester, reduceMotion: false);
    expect(lookType(tester), MascotLook);
  });

  testWidgets('Connect wears the Orbit under Reduce motion', (tester) async {
    await pump(tester, reduceMotion: true);
    expect(lookType(tester), OrbitLook);
  });

  testWidgets('the toggle switches it without a restart', (tester) async {
    await pump(tester, reduceMotion: false);
    await pump(tester, reduceMotion: true);
    expect(lookType(tester), OrbitLook);

    await pump(tester, reduceMotion: false);
    expect(lookType(tester), MascotLook);
  });

  testWidgets("the slot sets the Orbit's size", (tester) async {
    Future<double> discAt(double slotWidth) async {
      await pumpScreen(
        tester,
        Center(
          child: HomeConnect(
            phase: ConnectionPhase.disconnected,
            animate: false,
            slotWidth: slotWidth,
          ),
        ),
        reduceMotion: true,
      );
      final scale =
          tester.element(find.byType(ConnectButton)).tokens.metrics.scale;
      return tester.getSize(find.byType(CustomPaint).first).width / scale;
    }

    expect(await discAt(217), OrbitSize.large.disc);
    expect(await discAt(151.9), OrbitSize.medium.disc);
  });

  testWidgets('Home wears the look the provider names', (tester) async {
    final look = RecordingConnectLook();
    var taps = 0;
    await pumpScreen(
      tester,
      Center(
        child: HomeConnect(
          phase: ConnectionPhase.connected,
          animate: false,
          onPressed: () => taps++,
        ),
      ),
      overrides: [
        connectLookProvider.overrideWithValue(look),
        connectSeedProvider.overrideWithValue(5),
      ],
    );
    final box = find.byKey(RecordingConnectLook.boxKey);
    expect(box, findsOneWidget);
    expect(look.last.phase, ConnectionPhase.connected);
    expect(look.last.seed, 5);
    expect(tester.getSize(box).width, MascotLook.defaultWidth);

    await tester.tap(box);
    expect(taps, 1);
  });
}
