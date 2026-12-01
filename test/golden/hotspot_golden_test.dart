// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/tables.dart' show HotspotBandChoice;
import 'package:glitch_vpn/data/vpn/hotspot_service.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/hotspot_host.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

/// The hotspot is Windows only, so the phone's frame is left out.
final _desktopShells = Map.fromEntries(
  goldenShells.entries.where((shell) => shell.value.isDesktopScope),
);

/// K37 and flow H on the desktop (Windows only): the hotspot's screen in each
/// state HS1–HS5 draws, its two drawers (HS6, HP2, HS7), the rail's item, and
/// the switch in Settings › Connection (NS14, NS15, NP36).
void main() {
  setUpAll(loadAppFonts);

  final screens =
      <String, Future<void> Function(WidgetTester, ShellMode, ThemeVariant)>{
        // Design golden: HS1 goldens/hotspot_running_simple
        // Design golden: HP1 goldens/hotspot_running_advanced
        'running':
            (tester, mode, variant) => pumpHotspotScreen(
              tester,
              mode: mode,
              variant: variant,
              settings: storedHotspotSettings(
                band:
                    mode == ShellMode.desktopAdvanced
                        ? HotspotBandChoice.ghz5
                        : HotspotBandChoice.auto,
              ),
            ),
        // Design golden: HS2 goldens/hotspot_nobody_simple
        'nobody':
            (tester, mode, variant) => pumpHotspotScreen(
              tester,
              mode: mode,
              variant: variant,
              snapshot: hotspotSnapshot(devices: const []),
            ),
        // Design golden: HS3 goldens/hotspot_vpn_off_blocked_simple
        'vpn_off_blocked':
            (tester, mode, variant) => pumpHotspotScreen(
              tester,
              mode: mode,
              variant: variant,
              tunnelUp: false,
            ),
        'vpn_off_direct':
            (tester, mode, variant) => pumpHotspotScreen(
              tester,
              mode: mode,
              variant: variant,
              tunnelUp: false,
              settings: storedHotspotSettings(blockWhileVpnOff: false),
            ),
        // Design golden: HS4 goldens/hotspot_starting_simple
        'starting':
            (tester, mode, variant) => pumpHotspotScreen(
              tester,
              mode: mode,
              variant: variant,
              snapshot: hotspotSnapshot(
                status: const HotspotStatus(HotspotPhase.starting),
                devices: const [],
              ),
            ),
        // Design golden: HS5 goldens/hotspot_failed_reason_simple
        'failed_reason':
            (tester, mode, variant) => pumpHotspotScreen(
              tester,
              mode: mode,
              variant: variant,
              snapshot: hotspotSnapshot(
                status: const HotspotStatus(
                  HotspotPhase.failed,
                  HotspotReason.wifiOff,
                ),
                devices: const [],
              ),
            ),
        'failed_plain':
            (tester, mode, variant) => pumpHotspotScreen(
              tester,
              mode: mode,
              variant: variant,
              snapshot: hotspotSnapshot(
                status: const HotspotStatus(HotspotPhase.failed),
                devices: [hotspotTestDevices.last],
              ),
            ),
        'one_band':
            (tester, mode, variant) => pumpHotspotScreen(
              tester,
              mode: mode,
              variant: variant,
              snapshot: hotspotSnapshot(
                availability: const HotspotAvailability(),
              ),
            ),
        'block_limit':
            (tester, mode, variant) => pumpHotspotScreen(
              tester,
              mode: mode,
              variant: variant,
              snapshot: hotspotSnapshot(canBlockMore: false),
            ),
      };

  for (final shell in _desktopShells.entries) {
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';

      for (final screen in screens.entries) {
        testWidgets('hotspot ${screen.key} $suffix', (tester) async {
          await screen.value(tester, shell.value, variant.value);

          await expectLater(
            find.byKey(frameKey),
            matchesGoldenFile('goldens/hotspot_${screen.key}_$suffix.png'),
          );
        });
      }

      // Design golden: HS6 goldens/hotspot_network_panel_simple
      testWidgets('hotspot network panel $suffix', (tester) async {
        await pumpHotspotScreen(
          tester,
          mode: shell.value,
          variant: variant.value,
        );
        await tester.tap(find.text(_labels.hotspot.password));
        await pumpFrames(tester);
        await tester.enterText(
          find.byType(EditableText).first,
          'Glitch living room',
        );
        await pumpFrames(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/hotspot_network_panel_$suffix.png'),
        );
      });

      // Design golden: HP2 goldens/hotspot_network_panel_short_password_advanced
      testWidgets('hotspot network panel short password $suffix', (
        tester,
      ) async {
        await pumpHotspotScreen(
          tester,
          mode: shell.value,
          variant: variant.value,
          settings: storedHotspotSettings(band: HotspotBandChoice.ghz5),
        );
        await tester.tap(find.text(_labels.hotspot.password));
        await pumpFrames(tester);
        await tester.tap(find.bySemanticsLabel(_labels.hotspot.showPassword));
        await pumpFrames(tester);
        await tester.enterText(find.byType(EditableText).last, 'k7rm2x');
        await pumpFrames(tester);
        FocusManager.instance.primaryFocus?.unfocus();
        await pumpFrames(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/hotspot_network_panel_short_password_$suffix.png',
          ),
        );
      });

      testWidgets('hotspot network panel name at its limit $suffix', (
        tester,
      ) async {
        await pumpHotspotScreen(
          tester,
          mode: shell.value,
          variant: variant.value,
        );
        await tester.tap(find.text(_labels.hotspot.password));
        await pumpFrames(tester);
        await tester.enterText(
          find.byType(EditableText).first,
          'Glitch hotspot, living room TV 2 and more',
        );
        await pumpFrames(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/hotspot_network_panel_name_limit_$suffix.png',
          ),
        );
      });

      testWidgets('hotspot share panel $suffix', (tester) async {
        await pumpHotspotScreen(
          tester,
          mode: shell.value,
          variant: variant.value,
        );
        await tester.tap(find.text(_labels.hotspot.share));
        await pumpFrames(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/hotspot_share_panel_$suffix.png'),
        );
      });

      testWidgets('hotspot rail item $suffix', (tester) async {
        await pumpScreen(
          tester,
          GlitchShell(
            selected: ShellDestination.hotspot,
            hotspotShown: true,
            onSelected: (_) {},
            onToggleTheme: () {},
            onMinimize: () {},
            onClose: () {},
            body: const SizedBox.shrink(),
          ),
          mode: shell.value,
          variant: variant.value,
        );

        await expectLater(
          find.byType(GlitchShell),
          matchesGoldenFile('goldens/hotspot_rail_$suffix.png'),
        );
      });

      // Design golden: NS14 goldens/hotspot_switch_on_simple
      testWidgets('hotspot switch on $suffix', (tester) async {
        await pumpHotspotConnection(
          tester,
          mode: shell.value,
          variant: variant.value,
          snapshot: hotspotSnapshot(),
          settings: storedHotspotSettings(),
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/hotspot_switch_on_$suffix.png'),
        );
      });

      testWidgets('hotspot switch off $suffix', (tester) async {
        await pumpHotspotConnection(
          tester,
          mode: shell.value,
          variant: variant.value,
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/hotspot_switch_off_$suffix.png'),
        );
      });

      for (final reason in [
        // Design golden: NS15 goldens/hotspot_switch_unavailable_noAdapter_simple
        HotspotUnavailableReason.noAdapter,
        HotspotUnavailableReason.hardware,
        HotspotUnavailableReason.noConnection,
      ]) {
        testWidgets('hotspot switch unavailable ${reason.name} $suffix', (
          tester,
        ) async {
          await pumpHotspotConnection(
            tester,
            mode: shell.value,
            variant: variant.value,
            snapshot: hotspotSnapshot(
              status: HotspotStatus.off,
              availability: HotspotAvailability(unavailableReason: reason),
            ),
          );

          await expectLater(
            find.byKey(frameKey),
            matchesGoldenFile(
              'goldens/hotspot_switch_unavailable_${reason.name}_$suffix.png',
            ),
          );
        });
      }
    }
  }
}
