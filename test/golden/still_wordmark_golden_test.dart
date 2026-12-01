// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/glitch_top_bar.dart';
import 'package:glitch_vpn/app/shell/glitch_wordmark.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tv_lead_head.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';

import '../support/pump_screen.dart';

// K40's still wordmark, as the Home frames SM27, SS19, SP14, TB20 and TV87 draw
// it: the logo held on one frame of its glitch, in the header of every shell and
// at the head of the television's lead column. The tablet draws the phone's and
// the desktop's header, which these frames cover, so it has no golden of its own.

/// The close-up's own frame, a little wider and taller than the wordmark at the
/// largest interface scale.
const _closeUpFrame = Size(240, 64);

void main() {
  setUpAll(loadAppFonts);

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      testWidgets('still wordmark ${shell.key} ${variant.key}', (tester) async {
        final desktopScope = shell.value.isDesktopScope;
        await pumpScreen(
          tester,
          GlitchShell(
            selected: ShellDestination.home,
            onSelected: (_) {},
            onToggleTheme: () {},
            onMinimize: desktopScope ? () {} : null,
            onClose: desktopScope ? () {} : null,
            body: const SizedBox.shrink(),
          ),
          mode: shell.value,
          variant: variant.value,
          reduceMotion: true,
        );

        await expectLater(
          find.byType(GlitchTopBar),
          matchesGoldenFile(
            'goldens/still_wordmark_${shell.key}_${variant.key}.png',
          ),
        );
      });
    }
  }

  for (final variant in goldenTelevisionVariants.entries) {
    testWidgets('still wordmark television ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          const Align(
            alignment: Alignment.topCenter,
            child: TvLeadHead(navigation: SizedBox.shrink()),
          ),
        ),
        mode: ShellMode.television,
        variant: variant.value,
        reduceMotion: true,
      );

      await expectLater(
        find.byType(TvLeadHead),
        matchesGoldenFile(
          'goldens/still_wordmark_television_${variant.key}.png',
        ),
      );
    });
  }

  // The frame's shifts grow with the interface scale, as the wordmark does.
  for (final variant in goldenVariants.entries) {
    testWidgets('still wordmark at 1.5 scale ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(const Center(child: GlitchWordmark())),
        size: _closeUpFrame,
        scale: SettingsRepository.maximumScale,
        variant: variant.value,
        reduceMotion: true,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/still_wordmark_scaled_${variant.key}.png'),
      );
    });
  }
}
