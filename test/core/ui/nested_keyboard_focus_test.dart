// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

// What no golden shows: a control nested in a row rings alone, and the row
// rings only while it is the one in focus.
void main() {
  setUpAll(loadAppFonts);

  setUp(GlitchFocusVisibility.instance.reset);

  testWidgets('a button inside a row rings alone, and the row rings when it '
      'is the one in focus', (tester) async {
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: Builder(
          builder:
              (context) => GlitchSurface(
                calm: context.tokens.colors.surface,
                onTap: () {},
                decoration: (fill, _) => BoxDecoration(color: fill),
                child: SizedBox(
                  width: 240,
                  height: 56,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: GlitchButton.icon(
                      icon: context.tokens.icons.more,
                      semanticLabel: 'More',
                      onPressed: () {},
                    ),
                  ),
                ),
              ),
        ),
      ),
      // The button's ink lands on a live ticker.
      tickersEnabled: true,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(focusRing(within: find.byType(GlitchButton)), findsNothing);
    expect(focusRing(), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(focusRing(within: find.byType(GlitchButton)), findsOneWidget);
    expect(focusRing(), findsOneWidget);
  });
}
