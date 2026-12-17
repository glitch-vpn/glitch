// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/connect_looks/mascot_look.dart';
import 'package:glitch/core/ui/connect_looks/power_comet_look.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/play_button.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/pump_screen.dart';

void _noop() {}

void main() {
  setUpAll(loadAppFonts);

  final status = AppLocale.en.translations.home.status.switching;

  for (final variant in goldenVariants.entries) {
    testWidgets('mascot switching ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                ConnectButton(
                  phase: ConnectionPhase.switching,
                  look: const MascotLook(),
                  slotWidth: MascotLook.defaultWidth,
                  seed: 11,
                  animate: false,
                  onPressed: _noop,
                ),
                ConnectionStatus(
                  mode: ShellMode.mobile,
                  status: status,
                  still: true,
                ),
              ],
            ),
          ),
        ),
        variant: variant.value,
        size: const Size(393, 420),
        // The visor's loader keeps turning.
        settle: false,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/switch_mascot_${variant.key}.png'),
      );
    });

    testWidgets('power comet switching ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Center(
            child: ConnectButton(
              phase: ConnectionPhase.switching,
              look: const PowerCometLook(),
              slotWidth: 217,
              still: true,
              onPressed: _noop,
            ),
          ),
        ),
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        size: const Size(360, 280),
        settle: false,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/switch_comet_${variant.key}.png'),
      );
    });

    testWidgets('play switching ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Center(
            child: PlayButton(
              phase: ConnectionPhase.switching,
              still: true,
              onPressed: _noop,
            ),
          ),
        ),
        variant: variant.value,
        size: const Size(160, 160),
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/switch_play_${variant.key}.png'),
      );
    });

    testWidgets('switching mark ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [SwitchingMark(), ConnectedMark()],
            ),
          ),
        ),
        variant: variant.value,
        size: const Size(240, 120),
      );

      expect(find.text(status), findsOneWidget);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/switch_mark_${variant.key}.png'),
      );
    });
  }
}
