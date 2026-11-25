// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// On a stick's GPU every frame redraws the whole page, so Home at rest draws
// nothing: the focused mascot's frame cycle (K32) is the only motion.

Future<int> _framesScheduledInASecond(WidgetTester tester) async {
  var scheduled = 0;
  for (var step = 0; step < 60; step++) {
    await tester.pump(const Duration(milliseconds: 16));
    if (SchedulerBinding.instance.hasScheduledFrame) scheduled++;
  }
  return scheduled;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Home schedules no frame while the focus stands on a tile', (
    tester,
  ) async {
    await pumpTvHome(tester);
    await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
    await tester.pump(const Duration(seconds: 2));

    expect(await _framesScheduledInASecond(tester), 0);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });

  testWidgets('Home runs one ticker while the focus stands on the mascot', (
    tester,
  ) async {
    await pumpTvHome(tester);
    await tester.pump(const Duration(seconds: 2));

    expect(SchedulerBinding.instance.transientCallbackCount, 1);
  });
}
