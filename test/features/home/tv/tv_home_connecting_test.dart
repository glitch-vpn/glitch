// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

final _labels = AppLocale.en.translations;

// OK on Connect ends a connect in progress; Back keeps climbing (K32, TV127).
void main() {
  setUpAll(loadAppFonts);

  Future<void> focusConnect(WidgetTester tester) async {
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowLeft,
    ]);
    expect(focusedSpot(), const TvSpot(TvZone.connect).toString());
  }

  testWidgets('OK on Connect while connecting stops the attempt', (
    tester,
  ) async {
    final vpn = await pumpHomeOver(tester, phase: ConnectionPhase.connecting);
    await focusConnect(tester);

    await pressKeys(tester, [LogicalKeyboardKey.select]);

    expect(vpn.disconnects, 1);
  });

  testWidgets('Back on Connect while connecting does not stop it', (
    tester,
  ) async {
    final vpn = await pumpHomeOver(tester, phase: ConnectionPhase.connecting);
    await focusConnect(tester);

    await tester.binding.handlePopRoute();
    await pumpFrames(tester);

    expect(vpn.disconnects, 0);
    expect(find.text(_labels.home.exit.title), findsOneWidget);
    expect(find.text(_labels.home.exit.body), findsOneWidget);
  });
}
