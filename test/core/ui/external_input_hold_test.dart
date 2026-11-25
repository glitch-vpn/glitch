// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/external_input_hold.dart';
import 'package:glitch_vpn/core/ui/glitch_container_motion.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';

import '../../support/pump_screen.dart';

/// A golden cannot see when a panel starts taking input.
void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'the hold ends a guard after the sheet has stopped moving, however late '
    'the sheet came in',
    (tester) async {
      final changes = ChangeNotifier();
      addTearDown(changes.dispose);
      final hold = ExternalInputHold(changes.notifyListeners);
      addTearDown(hold.dispose);
      var taps = 0;
      await pumpScreen(
        tester,
        const Scaffold(body: Center(child: Text('home'))),
        mode: ShellMode.mobile,
      );

      // The link has arrived, and the sheet comes in a second later.
      hold.start();
      await tester.pump(const Duration(seconds: 1));
      unawaited(
        showGlitchPanel<void>(
          tester.element(find.text('home')),
          mode: ShellMode.mobile,
          rebuildOn: changes,
          builder:
              (context) => GlitchPanelContent(
                title: 'Title',
                body: GestureDetector(
                  onTap: () => taps++,
                  child: const SizedBox(
                    width: 200,
                    height: 100,
                    child: Text('body'),
                  ),
                ),
              ).withInputHeld(
                hold.held,
                onTransitionEnded: hold.transitionEnded,
              ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('body'), warnIfMissed: false);
      expect(taps, 0, reason: 'the sheet is still moving');

      await tester.pump(GlitchContainerMotion.sheetIn);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('body'), warnIfMissed: false);
      expect(taps, 0, reason: 'the guard has not run out');

      await tester.pump(GlitchContainerMotion.externalInputGuard);
      await tester.pump();
      await tester.tap(find.text('body'), warnIfMissed: false);
      expect(taps, 1);
    },
  );
}
