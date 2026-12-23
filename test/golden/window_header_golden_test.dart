// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/app/window_seen.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';

import '../support/pump_screen.dart';

// K1's desktop header alone, one row per state, at the narrowest window: calm
// with an unread notice, under the pointer (add and close), minimise pressed,
// the bell in keyboard focus, under an open dialog, behind another window with
// minimise under the pointer, and on the first run, which has no rail.

void main() {
  setUpAll(loadAppFonts);

  setUp(GlitchFocusVisibility.instance.reset);

  for (final variant in goldenVariants.entries) {
    testWidgets('the window header ${variant.key}', (tester) async {
      void noop() {}
      GlitchTopBar header({bool held = false, bool hasRail = true}) =>
          GlitchTopBar(
            mode: ShellMode.desktopSimple,
            hasRail: hasRail,
            unreadNotifications: true,
            onAdd: held ? null : noop,
            onNotifications: held ? null : noop,
            onMinimize: noop,
            onClose: noop,
          );

      // Seven rows of the header, 8 apart.
      const rows = 7 * 40.0 + 6 * 8.0;
      await pumpScreen(
        tester,
        framed(
          Column(
            spacing: 8,
            children: [
              header(),
              header(),
              header(),
              header(),
              header(held: true),
              ProviderScope(
                overrides: [
                  windowInFrontProvider.overrideWithBuild((_, _) => false),
                ],
                child: header(),
              ),
              header(hasRail: false),
            ],
          ),
        ),
        mode: ShellMode.desktopSimple,
        size: Size(ShellMode.desktopSimple.frame.width, rows),
        variant: variant.value,
        // The fills and glyphs ease into their states; the wordmark holds a
        // frame, so the pumps settle.
        tickersEnabled: true,
        reduceMotion: true,
      );

      Finder control(int row, int index) {
        final bar = find.byType(GlitchTopBar).at(row);
        final icons = tester.element(bar).tokens.icons;
        return switch (index) {
          0 => find.descendant(of: bar, matching: find.byIcon(icons.add)),
          1 => find.descendant(
            of: bar,
            matching: find.byIcon(icons.notifications),
          ),
          _ => find
              .descendant(of: bar, matching: find.byType(GlitchSurface))
              .at(index - 2),
        };
      }

      // The row's controls, left to right: add, the bell, minimise and close.
      var mice = 0;
      Future<TestGesture> mouseOn(int row, int index) =>
          hoverOver(tester, control(row, index), device: ++mice);

      await mouseOn(1, 0);
      await mouseOn(1, 3);
      await (await mouseOn(2, 2)).down(tester.getCenter(control(2, 2)));
      await mouseOn(5, 2);
      // Three rows of four stops, then add and the bell of the fourth.
      for (var stop = 0; stop < 3 * 4 + 2; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pumpAndSettle();

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/window_header_${variant.key}.png'),
      );
    });
  }
}
