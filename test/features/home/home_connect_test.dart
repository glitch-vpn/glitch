// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/connect_look_provider.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/connect_looks/mascot_look.dart';
import 'package:glitch/core/ui/connect_looks/power_comet_look.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart' show ConnectLookChoice;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/features/home/presentation/home_connect.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/pump_screen.dart';
import '../../support/recording_connect_look.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester, {
    bool reduceMotion = false,
    ConnectLookChoice? choice,
    double slotWidth = MascotLook.defaultWidth,
    ConnectionPhase phase = ConnectionPhase.disconnected,
  }) => pumpScreen(
    tester,
    Center(
      child: HomeConnect(
        phase: phase,
        animate: false,
        slotWidth: slotWidth,
        onPressed: () {},
      ),
    ),
    // The tests' own core never loads, which is a failed connect.
    overrides: [vpnServiceProvider.overrideWithValue(FakeVpnService())],
    reduceMotion: reduceMotion,
    connectLook: choice,
  );

  Type lookType(WidgetTester tester) =>
      tester.widget<ConnectButton>(find.byType(ConnectButton)).look.runtimeType;

  bool still(WidgetTester tester) =>
      tester.widget<ConnectButton>(find.byType(ConnectButton)).still;

  testWidgets('Connect wears the look the choice names', (tester) async {
    await pump(tester, choice: ConnectLookChoice.glitchDog);
    expect(lookType(tester), MascotLook);

    await pump(tester, choice: ConnectLookChoice.powerComet);
    expect(lookType(tester), PowerCometLook);
  });

  testWidgets('Reduce motion stills the look and swaps nothing', (
    tester,
  ) async {
    for (final choice in ConnectLookChoice.values) {
      await pump(tester, choice: choice);
      final look = lookType(tester);
      expect(still(tester), isFalse);

      await pump(tester, choice: choice, reduceMotion: true);
      expect(lookType(tester), look, reason: choice.name);
      expect(still(tester), isTrue, reason: choice.name);
    }
  });

  testWidgets("the slot sets Power Comet's size", (tester) async {
    Future<double> discAt(double slotWidth) async {
      await pump(
        tester,
        choice: ConnectLookChoice.powerComet,
        slotWidth: slotWidth,
      );
      final scale =
          tester.element(find.byType(ConnectButton)).tokens.metrics.scale;
      return tester.getSize(find.byType(CustomPaint).first).width / scale;
    }

    expect(await discAt(217), PowerCometSize.large.disc);
    expect(await discAt(151.9), PowerCometSize.medium.disc);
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
