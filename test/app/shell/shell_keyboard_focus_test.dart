// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/bottom_bar.dart';
import 'package:glitch_vpn/app/shell/glitch_top_bar.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/side_rail.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

// What no golden shows: the shell's controls take Tab and draw the ring only
// after it, never from a click.
void main() {
  setUpAll(loadAppFonts);

  setUp(GlitchFocusVisibility.instance.reset);

  void noop() {}

  final shells = <String, ({Widget shell, ShellMode mode, int stops})>{
    'the side rail, its items and the theme toggle': (
      shell: Row(
        children: [
          GlitchSideRail(
            destinations: ShellDestination.of(ShellMode.desktopSimple),
            selected: ShellDestination.home,
            onSelected: (_) {},
            onToggleTheme: noop,
          ),
        ],
      ),
      mode: ShellMode.desktopSimple,
      stops: 3,
    ),
    'the bottom bar': (
      shell: Align(
        alignment: Alignment.bottomCenter,
        child: GlitchBottomBar(
          destinations: ShellDestination.of(ShellMode.mobile),
          selected: ShellDestination.home,
          onSelected: (_) {},
        ),
      ),
      mode: ShellMode.mobile,
      stops: 3,
    ),
    'the desktop top bar, its actions and the window controls': (
      shell: GlitchTopBar(
        mode: ShellMode.desktopSimple,
        onAdd: noop,
        onNotifications: noop,
        onMinimize: noop,
        onClose: noop,
      ),
      mode: ShellMode.desktopSimple,
      stops: 4,
    ),
  };

  for (final MapEntry(key: name, value: shell) in shells.entries) {
    group(name, () {
      testWidgets('each Tab stop draws one ring', (tester) async {
        await pumpScreen(tester, shell.shell, mode: shell.mode);
        expect(focusRing(), findsNothing);

        for (var stop = 0; stop < shell.stops; stop++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();

          expect(focusRing(), findsOneWidget, reason: 'stop ${stop + 1}');
        }
      });

      testWidgets('a click draws no ring', (tester) async {
        await pumpScreen(tester, shell.shell, mode: shell.mode);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(focusRing(), findsOneWidget);

        await clickAt(tester, tester.getCenter(find.byType(InkWell).first));

        expect(focusRing(), findsNothing);
      });
    });
  }
}
