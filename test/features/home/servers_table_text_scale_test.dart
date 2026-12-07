// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_table_head.dart';
import 'package:glitch_vpn/core/ui/measure_line_width.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/overflow_collector.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const scales = [1.0, 1.15, 1.3, 1.6, 2.0];

  for (final scale in scales) {
    for (final ratio in scale == 1.6 ? const [1.0, 2.625, 3.0] : const [1.0]) {
      testWidgets(
        'the servers table head holds an overline at text ×$scale and $ratio px',
        (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final store = await storeWithGroups(names: ['Alpha']);
          final collector = OverflowCollector();
          await collector.collecting(() async {
            await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
            if (ratio != 1) {
              final logical =
                  tester.view.physicalSize / tester.view.devicePixelRatio;
              tester.view
                ..devicePixelRatio = ratio
                ..physicalSize = logical * ratio;
              await pumpFrames(tester);
            }
          });

          final head = find.byType(GlitchTableHead);
          final context = tester.element(head);
          final style = context.tokens.typography.overline;
          final line = lineHeightOf(context, style);
          final design = lineHeightOf(
            context,
            style,
            textScaler: TextScaler.noScaling,
          );
          expect(
            tester.getSize(head).height,
            GlitchTableHead.height * context.tokens.metrics.scale +
                (line - design),
          );
          expect(
            collector.overflows.where(
              (overflow) => overflow.contains('GlitchTableHead'),
            ),
            isEmpty,
          );
        },
      );
    }
  }
}
