// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/tv_running_text.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

const _longServer = 'Office in Frankfurt behind the second router';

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

  testWidgets(
    'the wordmark asks for a frame at rest while a tile has the focus',
    (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
      await tester.pump(const Duration(seconds: 2));

      expect(await _framesScheduledInASecond(tester), greaterThan(0));
      expect(SchedulerBinding.instance.transientCallbackCount, 1);
    },
  );

  testWidgets('the mascot adds a second ticker to the wordmark', (
    tester,
  ) async {
    await pumpHomeOver(tester);
    await tester.pump(const Duration(seconds: 2));

    expect(SchedulerBinding.instance.transientCallbackCount, 2);
  });

  testWidgets('a running name adds no ticker while it waits for its slide', (
    tester,
  ) async {
    await pumpHomeOver(
      tester,
      groups: [...homeGroups().take(2), ownServersGroup(longName: _longServer)],
    );
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
    ]);
    expect(focusedSpot(), TvSpot(TvZone.server, 32).toString());
    final name = find.byWidgetPredicate(
      (widget) =>
          widget is TvRunningText &&
          widget.text == _longServer &&
          widget.running,
    );
    expect(name, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));

    expect(SchedulerBinding.instance.transientCallbackCount, 1);
  });
}
