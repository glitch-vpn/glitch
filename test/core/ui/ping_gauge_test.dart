// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/ping_gauge.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  test('the arc is the share measured, and never under the first arc', () {
    expect(PingGauge.shareOf(measured: 0, total: 10), PingGauge.firstArc);
    expect(PingGauge.shareOf(measured: 0, total: 0), PingGauge.firstArc);
    expect(
      PingGauge.shareOf(measured: 1800, total: 4241),
      closeTo(1800 / 4241, 1e-9),
    );
    expect(PingGauge.shareOf(measured: 5, total: 5), 1);
  });

  testWidgets('reduce motion steps the arc and does not turn it', (
    tester,
  ) async {
    final measured = ValueNotifier(0);
    addTearDown(measured.dispose);
    await pumpScreen(
      tester,
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: SizedBox.square(
          dimension: PingGauge.box,
          child: ValueListenableBuilder<int>(
            valueListenable: measured,
            builder: (_, value, _) => PingGauge(measured: value, total: 10),
          ),
        ),
      ),
      settle: false,
      tickersEnabled: true,
    );

    PingGaugePainter painter() =>
        tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((paint) => paint.painter)
            .whereType<PingGaugePainter>()
            .single;

    expect(painter().turn, 0);
    expect(painter().share, PingGauge.firstArc);

    measured.value = 5;
    await tester.pump();
    expect(painter().turn, 0);
    expect(painter().share, closeTo(0.5, 1e-9));

    await tester.pump(const Duration(seconds: 1));
    expect(painter().turn, 0);
    expect(painter().share, closeTo(0.5, 1e-9));
  });

  testWidgets('the arc turns while results are still arriving', (tester) async {
    await pumpScreen(
      tester,
      const SizedBox.square(
        dimension: PingGauge.box,
        child: PingGauge(measured: 1800, total: 4241),
      ),
      reduceMotion: false,
      settle: false,
      tickersEnabled: true,
    );

    PingGaugePainter painter() =>
        tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((paint) => paint.painter)
            .whereType<PingGaugePainter>()
            .single;

    expect(painter().share, closeTo(1800 / 4241, 1e-9));
    final started = painter().turn;
    await tester.pump(const Duration(milliseconds: 500));
    expect(painter().turn, isNot(started));
  });
}
