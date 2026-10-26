// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/traffic_bar.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpBar(WidgetTester tester, double fraction) => pumpScreen(
    tester,
    Center(
      child: SizedBox(
        width: 200,
        child: TrafficBar(fraction: fraction, color: Colors.green),
      ),
    ),
  );

  double fillWidth(WidgetTester tester) =>
      tester
          .getSize(
            find.descendant(
              of: find.byType(FractionallySizedBox),
              matching: find.byType(DecoratedBox),
            ),
          )
          .width;

  testWidgets('fills a share of the track', (tester) async {
    await pumpBar(tester, 0.625);

    expect(fillWidth(tester), 125);
    expect(tester.getSize(find.byType(TrafficBar)).height, 4);
  });

  testWidgets('never draws past the track', (tester) async {
    await pumpBar(tester, 1.4);

    expect(fillWidth(tester), 200);
  });
}
