// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/play_button.dart';
import 'package:glitch_vpn/data/live_session.dart';

import '../support/pump_screen.dart';

// K42's button card, which no frame carries. Every state in the look «Lens» in the four
// themes, then the pointer's hover, the touch's press, the keyboard's focus and
// the dimmed button.

const _statesFrame = Size(620, 96);
const _aloneFrame = Size(120, 96);

PlayButton _button(ConnectionPhase phase, {bool reconnecting = false}) =>
    PlayButton(phase: phase, reconnecting: reconnecting, onPressed: () {});

/// The columns of the card's state grid.
final _states = <Widget>[
  _button(ConnectionPhase.disconnected),
  const PlayButton(phase: ConnectionPhase.disconnected),
  _button(ConnectionPhase.connecting),
  _button(ConnectionPhase.connected),
  _button(ConnectionPhase.disconnecting),
  _button(ConnectionPhase.error),
  _button(ConnectionPhase.connected, reconnecting: true),
];

void main() {
  setUpAll(loadAppFonts);

  for (final variant in allThemeVariants.entries) {
    testWidgets('Play button states ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _states,
          ),
        ),
        size: _statesFrame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/play_button_states_${variant.key}.png'),
      );
    });
  }

  for (final variant in goldenVariants.entries) {
    for (final phase in [
      ConnectionPhase.disconnected,
      ConnectionPhase.connected,
      ConnectionPhase.error,
    ]) {
      testWidgets('Play button hover on ${phase.name} ${variant.key}', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          framed(Center(child: _button(phase))),
          size: _aloneFrame,
          variant: variant.value,
          mode: ShellMode.desktopSimple,
        );
        await hoverOver(tester, find.byType(PlayButton));

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/play_button_hover_${phase.name}_${variant.key}.png',
          ),
        );
      });

      testWidgets('Play button focus on ${phase.name} ${variant.key}', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          framed(Center(child: _button(phase))),
          size: _aloneFrame,
          variant: variant.value,
          mode: ShellMode.desktopSimple,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/play_button_focus_${phase.name}_${variant.key}.png',
          ),
        );
      });
    }

    testWidgets('Play button press ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(Center(child: _button(ConnectionPhase.disconnected))),
        size: _aloneFrame,
        variant: variant.value,
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PlayButton)),
        kind: PointerDeviceKind.touch,
      );
      await tester.pump(const Duration(milliseconds: 100));

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/play_button_press_${variant.key}.png'),
      );
      await gesture.up();
    });
  }
}
