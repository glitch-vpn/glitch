// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/hotspot/presentation/hotspot_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_hotspot_service.dart';
import '../../support/fake_windows_kill_switch.dart';
import '../../support/hotspot_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

FakeWindowsKillSwitch _heldSwitch(bool on) => FakeWindowsKillSwitch(
  WindowsKillSwitchState(
    service: WindowsServicePresence.running,
    on: on,
    reported: true,
  ),
);

void main() {
  setUpAll(loadAppFonts);

  Finder blockRow() =>
      find.widgetWithText(GlitchSettingsRow, _labels.hotspot.blockWithoutVpn);

  GlitchToggle toggle(WidgetTester tester) => tester.widget<GlitchToggle>(
    find.descendant(of: blockRow(), matching: find.byType(GlitchToggle)),
  );

  testWidgets(
    'the kill switch holds Block connections without VPN on and locked',
    (tester) async {
      final killSwitch = _heldSwitch(true);
      final service = FakeHotspotService.supported(snapshot: hotspotSnapshot());
      await pumpScreen(
        tester,
        framed(const HotspotScreen()),
        mode: ShellMode.desktopSimple,
        hotspot: service,
        overrides: [
          ...hotspotOverrides(
            tunnelUp: false,
            settings: storedHotspotSettings(blockWhileVpnOff: false),
          ),
          windowsKillSwitchProvider.overrideWith(() => killSwitch),
        ],
        // The hotspot's providers rebuild on a ticker. Muted tickers leave
        // the screen loading, and those rebuilds never settle.
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      expect(toggle(tester).value, isTrue);
      expect(toggle(tester).enabled, isFalse);
      expect(
        find.text(_labels.hotspot.blockLockedByKillSwitch),
        findsOneWidget,
      );
      expect(
        find.text(_labels.hotspot.state.runningNoInternet),
        findsOneWidget,
      );

      await tester.tap(blockRow());
      await pumpFrames(tester);
      expect(service.calls, isEmpty);

      killSwitch.setOn(false);
      await pumpFrames(tester);

      expect(toggle(tester).value, isFalse);
      expect(toggle(tester).enabled, isTrue);
      expect(find.text(_labels.hotspot.blockLockedByKillSwitch), findsNothing);
      expect(find.text(_labels.hotspot.state.runningNoVpn), findsOneWidget);
      expect(service.calls, isEmpty);
    },
  );
}
