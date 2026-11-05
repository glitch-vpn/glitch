// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_metrics.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_radio.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(WidgetTester tester, Widget child) =>
      pumpScreen(tester, Align(alignment: Alignment.topLeft, child: child));

  Finder boxes() => find.descendant(
    of: find.byType(GlitchRadio),
    matching: find.byType(Container),
  );

  group('GlitchRadio', () {
    testWidgets('is a 16 circle: an fg ring off, green with a dot on', (
      tester,
    ) async {
      await pump(tester, const GlitchRadio(value: false));
      expect(tester.getSize(find.byType(GlitchRadio)), const Size(16, 16));
      var ring =
          (tester.widget<Container>(boxes().first).decoration! as BoxDecoration)
              .border!;
      expect(ring.top.color, colors.fg);
      expect(boxes(), findsOneWidget);

      await pump(tester, const GlitchRadio(value: true));
      ring =
          (tester.widget<Container>(boxes().first).decoration! as BoxDecoration)
              .border!;
      expect(ring.top.color, colors.accentGreen);
      expect(tester.getSize(boxes().last), const Size(8, 8));
    });

    testWidgets('draws the focus ring, and dims when disabled', (tester) async {
      await pump(tester, const GlitchRadio(value: true, focused: true));
      expect(focusRing(), findsOneWidget);

      await pump(tester, const GlitchRadio(value: true, enabled: false));
      expect(
        tester.widget<Opacity>(find.byType(Opacity).first).opacity,
        GlitchMetrics.disabledOpacity,
      );
    });
  });
}
