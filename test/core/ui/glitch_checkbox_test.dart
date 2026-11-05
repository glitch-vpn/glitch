// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_metrics.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_checkbox.dart';
import 'package:glitch_vpn/core/ui/glyph_slot.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(WidgetTester tester, Widget child) =>
      pumpScreen(tester, Align(alignment: Alignment.topLeft, child: child));

  Border ring(WidgetTester tester) {
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(GlitchCheckbox),
            matching: find.byType(Container),
          )
          .first,
    );
    return (box.decoration! as BoxDecoration).border! as Border;
  }

  group('GlitchCheckbox', () {
    testWidgets('is a 16 box: an fg ring off, green with a tick on', (
      tester,
    ) async {
      await pump(tester, const GlitchCheckbox(value: false));
      expect(tester.getSize(find.byType(GlitchCheckbox)), const Size(16, 16));
      expect(ring(tester).top.color, colors.fg);
      expect(find.byType(GlyphSlot), findsNothing);

      await pump(tester, const GlitchCheckbox(value: true));
      expect(ring(tester).top.color, colors.accentGreen);
      final tick = tester.widget<GlyphSlot>(find.byType(GlyphSlot));
      expect(tick.color, colors.accentGreen);
      expect(tick.size, 12);
    });

    testWidgets('draws the focus ring, and dims when disabled', (tester) async {
      await pump(tester, const GlitchCheckbox(value: true));
      expect(focusRing(), findsNothing);

      await pump(tester, const GlitchCheckbox(value: true, focused: true));
      expect(focusRing(), findsOneWidget);

      await pump(tester, const GlitchCheckbox(value: true, enabled: false));
      expect(
        tester.widget<Opacity>(find.byType(Opacity).first).opacity,
        GlitchMetrics.disabledOpacity,
      );
    });
  });
}
