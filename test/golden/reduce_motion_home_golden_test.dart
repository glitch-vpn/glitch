// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/connect_look_provider.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/tables.dart' show ConnectLookChoice;
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

// Home under Reduce motion (K40): Power Comet and the still mascot as Connect on
// the phone, the simple desktop and the advanced desktop, in each of the four
// states.

final _amsterdam = savedServer(1, 'Amsterdam 1', countryCode: 'nl');
final _groups = [
  ProviderWithServers(
    provider: manualProvider,
    servers: [_amsterdam, savedServer(2, 'Amsterdam 2', countryCode: 'nl')],
  ),
];

Future<void> _pumpHome(
  WidgetTester tester, {
  required ShellMode mode,
  required ConnectionPhase phase,
  required ThemeVariant variant,
  required ConnectLookChoice look,
}) => pumpHome(
  tester,
  mode: mode,
  variant: variant,
  reduceMotion: true,
  root: const HomeShell(animate: false),
  overrides: [
    ...homeOverrides(vpn: FakeVpnService(), groups: _groups),
    connectLookChoiceProvider.overrideWithValue(look),
    coreCollectingProvider.overrideWithValue(false),
    connectionPhaseProvider.overrideWithValue(phase),
    homeControllerProvider.overrideWith(
      () => SelectedHomeController(const SelectedServer(1)),
    ),
    if (phase == ConnectionPhase.connected)
      liveConnectionProvider.overrideWithValue(
        LiveSavedServer(provider: manualProvider, server: _amsterdam),
      ),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  // Design golden: SM27 goldens/reduce_motion_home_mobile_disconnected
  // Design golden: SM28 goldens/reduce_motion_home_mobile_connecting
  // Design golden: SM29 goldens/reduce_motion_home_mobile_connected
  // Design golden: SM30 goldens/reduce_motion_home_mobile_error
  // Design golden: SS19 goldens/reduce_motion_home_simple_disconnected
  // Design golden: SS20 goldens/reduce_motion_home_simple_connecting
  // Design golden: SS21 goldens/reduce_motion_home_simple_connected
  // Design golden: SS22 goldens/reduce_motion_home_simple_error
  // Design golden: SP14 goldens/reduce_motion_home_advanced_disconnected
  // Design golden: SP15 goldens/reduce_motion_home_advanced_connecting
  // Design golden: SP16 goldens/reduce_motion_home_advanced_connected
  // Design golden: SP17 goldens/reduce_motion_home_advanced_error
  for (final shell in goldenShells.entries) {
    for (final phase in [
      ConnectionPhase.disconnected,
      ConnectionPhase.connecting,
      ConnectionPhase.connected,
      ConnectionPhase.error,
    ]) {
      for (final variant in goldenVariants.entries) {
        testWidgets(
          'reduce motion home ${shell.key} ${phase.name} ${variant.key}',
          (tester) async {
            await _pumpHome(
              tester,
              look: ConnectLookChoice.powerComet,
              mode: shell.value,
              phase: phase,
              variant: variant.value,
            );
            await precacheVisibleImages(tester, settle: true);

            await expectLater(
              find.byType(GlitchShell),
              matchesGoldenFile(
                'goldens/reduce_motion_home_${shell.key}_${phase.name}_${variant.key}.png',
              ),
            );
          },
        );
      }
    }
  }

  // Design golden: SM31 goldens/still_mascot_home_mobile_disconnected
  // Design golden: SM32 goldens/still_mascot_home_mobile_connecting
  // Design golden: SM33 goldens/still_mascot_home_mobile_connected
  // Design golden: SM34 goldens/still_mascot_home_mobile_error
  // Design golden: SS23 goldens/still_mascot_home_simple_disconnected
  // Design golden: SS24 goldens/still_mascot_home_simple_connecting
  // Design golden: SS25 goldens/still_mascot_home_simple_connected
  // Design golden: SS26 goldens/still_mascot_home_simple_error
  // Design golden: SP18 goldens/still_mascot_home_advanced_disconnected
  // Design golden: SP19 goldens/still_mascot_home_advanced_connecting
  // Design golden: SP20 goldens/still_mascot_home_advanced_connected
  // Design golden: SP21 goldens/still_mascot_home_advanced_error
  for (final shell in goldenShells.entries) {
    for (final phase in [
      ConnectionPhase.disconnected,
      ConnectionPhase.connecting,
      ConnectionPhase.connected,
      ConnectionPhase.error,
    ]) {
      for (final variant in goldenVariants.entries) {
        testWidgets(
          'still mascot home ${shell.key} ${phase.name} ${variant.key}',
          (tester) async {
            await _pumpHome(
              tester,
              look: ConnectLookChoice.glitchDog,
              mode: shell.value,
              phase: phase,
              variant: variant.value,
            );
            await precacheVisibleImages(tester, settle: true);

            await expectLater(
              find.byType(GlitchShell),
              matchesGoldenFile(
                'goldens/still_mascot_home_${shell.key}_${phase.name}_${variant.key}.png',
              ),
            );
          },
        );
      }
    }
  }
}
