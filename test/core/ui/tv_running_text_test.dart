// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_motion.dart';
import 'package:glitch_vpn/core/theme/glitch_theme.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/tv_running_text.dart';

import '../../support/tv_harness.dart';

const _long = 'Office in Frankfurt behind the second router and its cable';
const _style = TextStyle(fontSize: 16, height: 1.25, fontFamily: 'Roboto');
const _width = 160.0;

// One theme a scale, so a rebuilt page is not an animated theme change.
final _themes = <double, ThemeData>{};

Widget _names({
  required List<(String, bool)> names,
  bool disableAnimations = false,
  double scale = 1,
}) => MaterialApp(
  theme: _themes.putIfAbsent(
    scale,
    () => glitchTheme(ThemeVariant.dark, scale: scale),
  ),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Material(
      child: Column(
        children: [
          for (final (name, running) in names)
            SizedBox(
              width: _width,
              child: TvRunningText(name, running: running, style: _style),
            ),
        ],
      ),
    ),
  ),
);

void main() {
  group('a running name', () {
    const overflow = 200.0;
    final forward = TvRunningTextMotion.slideForward(overflow);

    test('the timeline waits, slides at 30 dp/s, pauses, returns, waits', () {
      double at(Duration elapsed) =>
          TvRunningTextMotion.offsetAt(elapsed, overflow);

      expect(forward, const Duration(microseconds: 6666667));
      expect(at(const Duration(milliseconds: 999)), 0);
      expect(at(const Duration(seconds: 2)), closeTo(30, 0.001));
      expect(at(const Duration(seconds: 1) + forward), overflow);
      expect(
        at(const Duration(seconds: 1) + forward + const Duration(seconds: 1)),
        overflow,
      );
      expect(
        at(
          const Duration(seconds: 1) +
              forward +
              const Duration(milliseconds: 1650),
        ),
        closeTo(
          overflow * (1 - GlitchMotion.sharedCurve.transform(0.5)),
          0.001,
        ),
      );
      expect(at(TvRunningTextMotion.cycle(overflow)), 0);
    });

    testWidgets('nothing moves before 1 s, then the name slides', (
      tester,
    ) async {
      await tester.pumpWidget(_names(names: [(_long, true)]));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(runShift(tester), 0);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(runShift(tester), greaterThan(0));
    });

    testWidgets('the run reaches the end, pauses, returns and repeats', (
      tester,
    ) async {
      await tester.pumpWidget(_names(names: [(_long, true)]));
      await tester.pump();
      final first = tester.widget<Text>(find.text(_long));
      expect(first.softWrap, false);

      final end = tester.getSize(find.text(_long)).width - _width;
      final slide = TvRunningTextMotion.slideForward(end);

      // A wait is a timer, and the slide that follows starts on the next frame.
      await tester.pump(TvRunningTextMotion.wait);
      await tester.pump();
      await tester.pump(slide);
      await tester.pump(const Duration(milliseconds: 1));
      expect(runShift(tester), closeTo(end, 0.5));

      await tester.pump(TvRunningTextMotion.pauseAtEnd);
      expect(runShift(tester), closeTo(end, 0.5), reason: 'paused at the end');

      // The pause is a timer too, and the return starts on the frame after it.
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        runShift(tester),
        closeTo(end * (1 - GlitchMotion.sharedCurve.transform(0.5)), end * 0.1),
        reason:
            'half the time of the slide back is most of the way, which a linear return is not',
      );

      await tester.pump(const Duration(milliseconds: 200));
      expect(runShift(tester), 0);

      await tester.pump(TvRunningTextMotion.wait);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(runShift(tester), greaterThan(0), reason: 'a second run');
    });

    testWidgets('it asks for no frame while it waits', (tester) async {
      await tester.pumpWidget(_names(names: [(_long, true)]));
      await tester.pump(const Duration(milliseconds: 500));

      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
    });

    testWidgets('it stops, and holds no ticker, when the focus leaves', (
      tester,
    ) async {
      await tester.pumpWidget(_names(names: [(_long, true)]));
      await tester.pump(const Duration(seconds: 2));
      expect(SchedulerBinding.instance.transientCallbackCount, greaterThan(0));

      await tester.pumpWidget(_names(names: [(_long, false)]));
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(
        tester.widget<Text>(find.text(_long)).overflow,
        TextOverflow.ellipsis,
      );
    });

    testWidgets('it moves at 30 design pixels a second at the TV scale', (
      tester,
    ) async {
      await tester.pumpWidget(_names(names: [(_long, true)], scale: 1.25));
      await tester.pump();
      await tester.pump(TvRunningTextMotion.wait);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(runShift(tester), closeTo(30 * 1.25, 0.5));
    });

    testWidgets('a name that fits never runs', (tester) async {
      await tester.pumpWidget(_names(names: [('Office', true)]));
      await tester.pump(const Duration(seconds: 3));

      expect(SchedulerBinding.instance.transientCallbackCount, 0);
    });

    testWidgets('with animations off nothing runs', (tester) async {
      await tester.pumpWidget(
        _names(names: [(_long, true)], disableAnimations: true),
      );
      await tester.pump(const Duration(seconds: 3));

      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      expect(
        tester.widget<Text>(find.text(_long)).overflow,
        TextOverflow.ellipsis,
      );
    });

    testWidgets('only the focused name runs', (tester) async {
      await tester.pumpWidget(
        _names(
          names: [
            ('$_long one', false),
            ('$_long two', true),
            ('$_long three', false),
          ],
        ),
      );
      await tester.pump(const Duration(seconds: 3));

      expect(
        find.descendant(
          of: find.byType(TvRunningText),
          matching: find.byType(Transform),
        ),
        findsOneWidget,
      );
      expect(SchedulerBinding.instance.transientCallbackCount, 1);
    });
  });
}
