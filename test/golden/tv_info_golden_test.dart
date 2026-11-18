// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';

import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_info_harness.dart';

// Flow T's Info as K35 draws it, at 960x540 in the four themes: the Logs and
// Routing Inspector rows in the lead and K22's card in main (TV31), and the
// Logs screen under it (TV32), and the Routing Inspector screen (TV36).

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) {
  for (final variant in goldenTelevisionVariants.entries) {
    testWidgets('$name $label, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pump(tester, variant.value);
        await settleTv(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tv_info_${name}_${variant.key}.png'),
        );
      });
    });
  }
}

void main() {
  setUpAll(loadAppFonts);

  // TV31: the D-pad on Logs.
  _frames('tv31', 'Info', (tester, variant) async {
    await pumpTvInfo(tester, variant: variant);
  });

  // TV32: Logs opened from Info, the D-pad gone up from the level to the way
  // back.
  _frames('tv32', 'Logs', (tester, variant) async {
    await pumpTvInfo(tester, variant: variant);
    await pressKeys(tester, [
      LogicalKeyboardKey.select,
      LogicalKeyboardKey.arrowUp,
    ]);
  });

  // TV32 with the D-pad on a row among others: the ring stands whole round the
  // row, over the rows above and below it.
  _frames('tv32_row', 'Logs, a row in the list', (tester, variant) async {
    await pumpTvInfo(tester, variant: variant);
    await pressKeys(tester, [
      LogicalKeyboardKey.select,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
    ]);
  });

  // TV32 with the D-pad on the first row of a list scrolled to its start: the
  // ring keeps its top stroke at the list's edge.
  _frames('tv32_first_row', 'Logs, the first row', (tester, variant) async {
    await pumpTvInfo(tester, variant: variant);
    await pressKeys(tester, [LogicalKeyboardKey.select]);
    tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position
        .jumpTo(0);
    await pumpFrames(tester, frames: 3);
    await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
  });

  // TV36: the Routing Inspector opened from Info, the D-pad on the tab in force.
  _frames('tv36', 'Routing Inspector', (tester, variant) async {
    await pumpTvInspector(tester, variant: variant);
  });

  // TV36 with the D-pad on a connection among others.
  _frames('tv36_row', 'Routing Inspector, a row in the list', (
    tester,
    variant,
  ) async {
    await pumpTvInspector(tester, variant: variant);
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
    ]);
  });
}
