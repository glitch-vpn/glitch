// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tv_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_home.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

// K32: one focus, visible, never lost. Choosing a page from the navigation
// hands the focus to that page, not to nothing.

void main() {
  setUpAll(loadAppFonts);

  for (final target in [ShellDestination.settings, ShellDestination.info]) {
    testWidgets('choosing $target leaves the focus on a live element', (
      tester,
    ) async {
      var selected = ShellDestination.home;
      await pumpHome(
        tester,
        root: StatefulBuilder(
          builder:
              (context, setState) => TvShell(
                destinations: ShellDestination.of(ShellMode.television),
                selected: selected,
                onSelected:
                    (destination) => setState(() => selected = destination),
                home: TvHome(
                  destinations: ShellDestination.of(ShellMode.television),
                  selected: selected,
                  onSelected:
                      (destination) => setState(() => selected = destination),
                  onAddConfig: () {},
                  animateMascot: false,
                  mascotSeed: 11,
                ),
                body: const SizedBox.shrink(),
              ),
        ),
        mode: ShellMode.television,
        overrides: homeOverrides(
          db: inMemoryStore(),
          vpn: FakeVpnService(),
          groups: tvGroups(),
          subscriptions: tvSubscriptions(),
        ),
      );
      await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
      final steps = ShellDestination.of(ShellMode.television).indexOf(target);
      await pressKeys(tester, [
        for (var step = 0; step < steps; step++) LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.select,
      ]);
      await pumpFrames(tester);

      expect(selected, target);
      final focus = FocusManager.instance.primaryFocus;
      expect(focus?.debugLabel, contains('pill'));
      expect(focus?.context, isNotNull);
    });
  }
}
