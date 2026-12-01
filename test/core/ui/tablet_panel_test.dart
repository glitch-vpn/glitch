// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tablet_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/core/ui/glitch_sheet.dart';

import '../../support/pump_screen.dart';
import '../../support/tablet_harness.dart';

// K36, TB13 and TB15: on the tablet every container is the drawer at touch
// size, the one rule the desktop follows, and a dialog stays the phone's.

const _bodyKey = Key('tablet-panel-body');

void main() {
  setUpAll(loadAppFonts);

  Future<void> openPanel(WidgetTester tester, {bool keyboard = false}) async {
    await pumpTabletPage(
      tester,
      ThemeVariant.dark,
      ShellDestination.home,
      const TabletPage(
        lead: SizedBox.shrink(),
        main: SizedBox.expand(key: _bodyKey),
      ),
      keyboard: keyboard,
    );
    final host = tester.element(find.byKey(_bodyKey));

    unawaited(
      showGlitchPanel<void>(
        host,
        mode: host.shellMode,
        builder:
            (_) => const GlitchPanelContent(
              title: 'Panel',
              body: SizedBox(height: 100),
            ),
      ),
    );
    await pumpFrames(tester, frames: 20);
  }

  testWidgets('a panel opens as the right drawer, 536 wide, never a sheet', (
    tester,
  ) async {
    await openPanel(tester);

    expect(find.byType(GlitchSheet), findsNothing);
    final drawer = tester.getRect(find.byType(GlitchDrawer));
    expect(drawer.width, GlitchDrawer.width);
    expect(drawer.right, ShellMode.tablet.frame.width);
  });

  // The drawer is seated by the shell's region, a thing the shell's own frame
  // draws; a drawer over the whole window would pass every size above.
  testWidgets('the drawer starts under the status bar and runs to the bottom', (
    tester,
  ) async {
    await openPanel(tester);

    final drawer = tester.getRect(find.byType(GlitchDrawer));
    expect(drawer.top, tabletSystemBars.top);
    expect(drawer.bottom, ShellMode.tablet.frame.height);
  });

  testWidgets('the drawer ends at the keyboard, TB15', (tester) async {
    await openPanel(tester, keyboard: true);

    final drawer = tester.getRect(find.byType(GlitchDrawer));
    expect(drawer.top, tabletSystemBars.top);
    expect(drawer.bottom, ShellMode.tablet.frame.height - tabletKeyboardHeight);
  });
}
