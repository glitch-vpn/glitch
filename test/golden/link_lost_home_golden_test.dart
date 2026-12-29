// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/db/tables.dart' show ConnectLookChoice;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/service_resume.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';

import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';
import '../support/tv_harness.dart';

// Home while the core calls the link down under a connected tunnel (K9,
// «Reconnecting»): Connect wears its connecting look, the status line says the
// word with the timer held, and the TV's lead and the tablet's do the same.
// A golden cannot see the tap that disconnects; the widget tests drive it.

typedef _Look = ({ConnectLookChoice choice, bool reduceMotion});

const _looks = <String, _Look>{
  'mascot': (choice: ConnectLookChoice.glitchDog, reduceMotion: false),
  'still_mascot': (choice: ConnectLookChoice.glitchDog, reduceMotion: true),
  'power_comet': (choice: ConnectLookChoice.powerComet, reduceMotion: false),
  'still_power_comet': (
    choice: ConnectLookChoice.powerComet,
    reduceMotion: true,
  ),
};

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) => goldenFrames(file: 'link_lost_home', name: name, label: label, pump: pump);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  // Design golden: SM35 goldens/link_lost_home_mobile_mascot
  // Design golden: SM36 goldens/link_lost_home_mobile_still_mascot
  // Design golden: SM37 goldens/link_lost_home_mobile_power_comet
  // Design golden: SM38 goldens/link_lost_home_mobile_still_power_comet
  // Design golden: SS27 goldens/link_lost_home_simple_mascot
  // Design golden: SS28 goldens/link_lost_home_simple_still_mascot
  // Design golden: SS29 goldens/link_lost_home_simple_power_comet
  // Design golden: SS30 goldens/link_lost_home_simple_still_power_comet
  // Design golden: SP22 goldens/link_lost_home_advanced_mascot
  // Design golden: SP23 goldens/link_lost_home_advanced_still_mascot
  // Design golden: SP24 goldens/link_lost_home_advanced_power_comet
  // Design golden: SP25 goldens/link_lost_home_advanced_still_power_comet
  for (final shell in goldenShells.entries) {
    for (final look in _looks.entries) {
      for (final variant in goldenVariants.entries) {
        testWidgets('link lost home ${shell.key} ${look.key} ${variant.key}', (
          tester,
        ) async {
          await pumpHomeOver(
            tester,
            variant: variant.value,
            selection: const SelectedServer(11),
            connected: true,
            linkLost: true,
            liveServerId: 11,
            reduceMotion: look.value.reduceMotion,
            root: const HomeShell(animate: false),
            mode: shell.value,
            extraOverrides: [connectLookOverride(look.value.choice)],
          );
          // The loader never stops, so only a still look settles.
          await precacheVisibleImages(tester, settle: look.value.reduceMotion);

          await expectLater(
            find.byType(GlitchShell),
            matchesGoldenFile(
              'goldens/link_lost_home_${shell.key}_${look.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }

  // Design golden: SS69 goldens/link_lost_home_ss69
  // Design golden: SP42 goldens/link_lost_home_sp42
  for (final (frame, shell) in [('ss69', 'simple'), ('sp42', 'advanced')]) {
    goldenFrames(
      file: 'link_lost_home',
      name: frame,
      label: 'Home while Windows restores the VPN',
      platform: TargetPlatform.windows,
      variants: goldenVariants,
      subject: GlitchShell,
      pump: (tester, variant) async {
        await pumpHomeOver(
          tester,
          variant: variant,
          mode: goldenShells[shell]!,
          selection: const SelectedServer(11),
          phase: ConnectionPhase.connecting,
          root: const HomeShell(animate: false),
          extraOverrides: [
            serviceResumeProvider.overrideWithBuild(
              (ref, _) => ServiceResumeState.waiting,
            ),
            windowsKillSwitchProvider.overrideWithBuild(
              (ref, _) => const WindowsKillSwitchState(reported: true),
            ),
          ],
        );
        // The connecting loader never stops.
        await precacheVisibleImages(tester, settle: false);
      },
    );
  }

  // Design golden: TV121 goldens/link_lost_home_tv121
  // Design golden: TV122 goldens/link_lost_home_tv122
  // Design golden: TV123 goldens/link_lost_home_tv123
  // Design golden: TV124 goldens/link_lost_home_tv124
  for (final frame
      in {
        'tv121': ('mascot', ConnectLookChoice.glitchDog, false),
        'tv122': ('mascot, Reduce motion', ConnectLookChoice.glitchDog, true),
        'tv123': ('Power Comet', ConnectLookChoice.powerComet, false),
        'tv124': (
          'Power Comet, Reduce motion',
          ConnectLookChoice.powerComet,
          true,
        ),
      }.entries) {
    final (label, choice, reduceMotion) = frame.value;
    _frames(frame.key, 'Home, link lost, $label', (tester, variant) async {
      await pumpHomeOver(
        tester,
        variant: variant,
        connected: true,
        linkLost: true,
        liveServerId: 11,
        reduceMotion: reduceMotion,
        extraOverrides: [connectLookOverride(choice)],
      );
    });
  }

  // Design golden: TB30 goldens/link_lost_home_tb30
  // Design golden: TB31 goldens/link_lost_home_tb31
  // Design golden: TB32 goldens/link_lost_home_tb32
  // Design golden: TB33 goldens/link_lost_home_tb33
  for (final frame
      in {
        'tb30': ('mascot', ConnectLookChoice.glitchDog, false),
        'tb31': ('mascot, Reduce motion', ConnectLookChoice.glitchDog, true),
        'tb32': ('Power Comet', ConnectLookChoice.powerComet, false),
        'tb33': (
          'Power Comet, Reduce motion',
          ConnectLookChoice.powerComet,
          true,
        ),
      }.entries) {
    final (label, choice, reduceMotion) = frame.value;
    goldenFrames(
      file: 'link_lost_home',
      name: frame.key,
      label: 'tablet Home, link lost, $label',
      variants: goldenVariants,
      pump: (tester, variant) async {
        await pumpTabletHome(
          tester,
          variant: variant,
          connected: true,
          linkLost: true,
          liveServerId: 11,
          reduceMotion: reduceMotion,
          extraOverrides: [connectLookOverride(choice)],
        );
      },
    );
  }
}
