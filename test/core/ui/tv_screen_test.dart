// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/tv_screen.dart';

import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

// K32: a screen opened from a page keeps a band whose way back and actions the
// D-pad walks with ← and →, and ↓ from any of them enters the content.

const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;

Widget _stop(String label) => Focus(
  focusNode: FocusNode(debugLabel: label),
  child: const SizedBox(width: 40, height: 40),
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('right and left walk the way back and the actions', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      TvScreen(
        backLabel: 'Settings',
        title: 'Screen',
        actions: [_stop('action one'), _stop('action two')],
        child: _stop('content'),
      ),
      mode: ShellMode.television,
    );
    await tester.pump();
    await tester.pump();
    expect(focusedSpot(), 'content');

    await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
    expect(focusedSpot(), tvScreenBackLabel);

    await pressKeys(tester, [_right]);
    expect(focusedSpot(), 'action one');
    await pressKeys(tester, [_right]);
    expect(focusedSpot(), 'action two');
    await pressKeys(tester, [_right]);
    expect(focusedSpot(), 'action two', reason: 'the last stops the walk');

    await pressKeys(tester, [_left, _left]);
    expect(focusedSpot(), tvScreenBackLabel);
    await pressKeys(tester, [_left]);
    expect(focusedSpot(), tvScreenBackLabel);

    await pressKeys(tester, [_right, _down]);
    expect(focusedSpot(), 'content');
  });
}
