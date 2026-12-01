// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tablet_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/tablet_info.dart';
import 'package:glitch_vpn/features/settings/presentation/tablet_settings.dart';

import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';
import '../support/tv_harness.dart';

// Flow B's pages as K36 draws them at 1280×800 in the two themes: Settings with
// its sections in the lead, Info with the connection card and the logs, and
// the phone's shell in portrait with its content in a column. A golden cannot
// see a tap, which the tablet's widget tests drive.

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  for (final variant in goldenVariants.entries) {
    // Design golden: TB11 goldens/tablet_settings_tb11
    testWidgets('tb11 Settings, Interface, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pumpTabletPage(
          tester,
          variant.value,
          ShellDestination.settings,
          const TabletPage(
            lead: TabletSettingsSections(),
            main: TabletSettingsDetail(),
          ),
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_settings_tb11_${variant.key}.png'),
        );
      });
    });

    // Design golden: TB14 goldens/tablet_info_tb14
    testWidgets('tb14 Info, Logs, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pumpTabletPage(
          tester,
          variant.value,
          ShellDestination.info,
          const TabletPage(
            lead: TabletInfoLead(selection: ConnectionSelection.none),
            main: TabletInfoMain(),
          ),
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_info_tb14_${variant.key}.png'),
        );
      });
    });

    // The phone's shell on an 800 by 1280 window: the header and the
    // navigation across it, the content in a column of the sheet's width.
    // Design golden: TB16 goldens/tablet_portrait_tb16
    testWidgets('tb16 portrait, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pumpTvHome(
          tester,
          variant: variant.value,
          connected: true,
          liveServerId: 11,
          root: betweenTabletBars(const HomeShell(animate: false)),
          mode: ShellMode.mobile,
          size: tabletPortrait,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_portrait_tb16_${variant.key}.png'),
        );
      });
    });
  }
}
