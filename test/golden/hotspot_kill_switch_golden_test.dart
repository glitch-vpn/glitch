// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/hotspot/presentation/hotspot_screen.dart';

import '../support/fake_hotspot_service.dart';
import '../support/fake_windows_kill_switch.dart';
import '../support/hotspot_host.dart';
import '../support/pump_screen.dart';

const _on = WindowsKillSwitchState(
  service: WindowsServicePresence.running,
  on: true,
  reported: true,
);

/// The hotspot is Windows only, so the phone's frame is left out.
final _desktopShells = Map.fromEntries(
  goldenShells.entries.where((shell) => shell.value.isDesktopScope),
);

void main() {
  setUpAll(loadAppFonts);

  for (final shell in _desktopShells.entries) {
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';

      // Design golden: HS8 goldens/hotspot_kill_switch_held_simple
      testWidgets('hotspot held by the kill switch $suffix', (tester) async {
        final service = FakeHotspotService.supported(
          snapshot: hotspotSnapshot(),
        );
        await pumpScreen(
          tester,
          framed(const HotspotScreen()),
          mode: shell.value,
          variant: variant.value,
          hotspot: service,
          overrides: [
            ...hotspotOverrides(
              tunnelUp: false,
              settings: storedHotspotSettings(blockWhileVpnOff: false),
            ),
            windowsKillSwitchProvider.overrideWith(
              () => FakeWindowsKillSwitch(_on),
            ),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/hotspot_kill_switch_held_$suffix.png'),
        );
      });
    }
  }
}
