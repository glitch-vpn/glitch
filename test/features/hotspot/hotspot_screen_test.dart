// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/data/db/tables.dart' show HotspotBandChoice;
import 'package:glitch_vpn/data/vpn/hotspot_service.dart';
import 'package:glitch_vpn/features/hotspot/application/hotspot_screen_state.dart';
import 'package:glitch_vpn/features/hotspot/application/wifi_join_payload.dart';
import 'package:glitch_vpn/features/hotspot/presentation/hotspot_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fake_hotspot_service.dart';
import '../../support/hotspot_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

/// The hotspot's screen acts through the service and shows what it reports.
void main() {
  setUpAll(loadAppFonts);

  Future<FakeHotspotService> pumpHotspot(
    WidgetTester tester, {
    HotspotSnapshot? snapshot,
    bool tunnelUp = true,
    ShellMode mode = ShellMode.desktopSimple,
  }) async {
    final service = FakeHotspotService.supported(
      snapshot: snapshot ?? hotspotSnapshot(),
    );
    await pumpScreen(
      tester,
      framed(const HotspotScreen()),
      mode: mode,
      hotspot: service,
      overrides: hotspotOverrides(tunnelUp: tunnelUp),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    return service;
  }

  Finder button(String label) =>
      find.widgetWithText(GlitchButton, label, skipOffstage: false);

  testWidgets('Block blocks the device of its row, Unblock unblocks', (
    tester,
  ) async {
    final service = await pumpHotspot(tester);

    await tester.tap(button(_labels.hotspot.block).at(1));
    await tester.tap(button(_labels.hotspot.unblock));
    await pumpFrames(tester);

    expect(service.calls, [
      'block 78:C8:81:0A:3C:91',
      'unblock A4:6C:F1:9B:02:5E',
    ]);
  });

  testWidgets('Block is disabled once no more can be blocked', (tester) async {
    final service = await pumpHotspot(
      tester,
      snapshot: hotspotSnapshot(canBlockMore: false),
    );

    for (var row = 0; row < 3; row++) {
      await tester.tap(button(_labels.hotspot.block).at(row));
    }
    await tester.tap(button(_labels.hotspot.unblock));
    await pumpFrames(tester);

    expect(service.calls, ['unblock A4:6C:F1:9B:02:5E']);
  });

  testWidgets('the block switch writes the opposite', (tester) async {
    final service = await pumpHotspot(tester);

    await tester.tap(find.text(_labels.hotspot.blockWithoutVpn));
    await pumpFrames(tester);

    expect(service.calls, ['setBlockWhileVpnOff false']);
  });

  testWidgets('a failed start offers Retry, and says why', (tester) async {
    final service = await pumpHotspot(
      tester,
      snapshot: hotspotSnapshot(
        status: const HotspotStatus(HotspotPhase.failed, HotspotReason.busy),
        devices: const [],
      ),
    );

    expect(
      find.text(
        _labels.hotspot.state.failedWith(reason: _labels.hotspot.reason.busy),
      ),
      findsOneWidget,
    );
    expect(find.text(_labels.hotspot.share), findsNothing);
    await tester.tap(button(_labels.hotspot.retry));
    await pumpFrames(tester);

    expect(service.calls, ['retry']);
  });

  testWidgets('starting keeps Share Wi-Fi in its place, disabled', (
    tester,
  ) async {
    await pumpHotspot(
      tester,
      snapshot: hotspotSnapshot(
        status: const HotspotStatus(HotspotPhase.starting),
        devices: const [],
      ),
    );

    final share = tester.widget<GlitchButton>(button(_labels.hotspot.share));
    expect(share.onPressed, isNull);
    expect(find.text(_labels.hotspot.state.starting), findsOneWidget);
  });

  testWidgets('with the tunnel down the state says what the devices get', (
    tester,
  ) async {
    await pumpHotspot(tester, tunnelUp: false);

    expect(find.text(_labels.hotspot.state.runningNoInternet), findsOneWidget);
  });

  testWidgets('no devices is one line and no count', (tester) async {
    await pumpHotspot(tester, snapshot: hotspotSnapshot(devices: const []));

    expect(find.text(_labels.hotspot.noDevices), findsOneWidget);
    expect(find.textContaining(' of 8'), findsNothing);
  });

  testWidgets('the band line is there only where the adapter has bands', (
    tester,
  ) async {
    await pumpHotspot(
      tester,
      snapshot: hotspotSnapshot(availability: const HotspotAvailability()),
    );

    expect(find.text(_labels.hotspot.band), findsNothing);
  });

  group('the network panel', () {
    Future<FakeHotspotService> openPanel(WidgetTester tester) async {
      final service = await pumpHotspot(tester);
      await tester.tap(find.text(_labels.hotspot.password));
      await pumpFrames(tester);
      return service;
    }

    Finder save() => button(_labels.common.save);

    testWidgets('Save waits for a change', (tester) async {
      await openPanel(tester);

      expect(tester.widget<GlitchButton>(save()).onPressed, isNull);
    });

    testWidgets('Save writes name, password and band together', (tester) async {
      final service = await openPanel(tester);

      await tester.enterText(find.byType(EditableText).first, 'Living room');
      await tester.tap(find.text(_labels.hotspot.band5));
      await pumpFrames(tester);
      await tester.tap(save());
      await pumpFrames(tester);

      expect(service.calls, [
        'saveNetwork Living room $hotspotTestPassphrase ${HotspotBandChoice.ghz5.name}',
      ]);
    });

    testWidgets('a name Windows cannot take holds Save', (tester) async {
      await openPanel(tester);

      await tester.enterText(find.byType(EditableText).first, '');
      await pumpFrames(tester);

      expect(tester.widget<GlitchButton>(save()).onPressed, isNull);
    });

    testWidgets('a short password is named once its field is left', (
      tester,
    ) async {
      await openPanel(tester);
      await tester.tap(find.bySemanticsLabel(_labels.hotspot.showPassword));
      await pumpFrames(tester);

      await tester.enterText(find.byType(EditableText).last, 'k7rm2x');
      await pumpFrames(tester);
      expect(find.text(_labels.hotspot.passwordShort), findsNothing);
      FocusManager.instance.primaryFocus?.unfocus();
      await pumpFrames(tester);

      expect(find.text(_labels.hotspot.passwordShort), findsOneWidget);
      expect(tester.widget<GlitchButton>(save()).onPressed, isNull);
    });

    testWidgets('a new password is minted and shown', (tester) async {
      await openPanel(tester);

      await tester.tap(find.bySemanticsLabel(_labels.hotspot.newPassword));
      await pumpFrames(tester);

      final shown = tester.widget<EditableText>(find.byType(EditableText).last);
      expect(shown.controller.text, isNot(hotspotTestPassphrase));
      expect(HotspotService.isValidPassphrase(shown.controller.text), isTrue);
      expect(tester.widget<GlitchButton>(save()).onPressed, isNotNull);
    });

    testWidgets('a band the adapter lacks is not offered', (tester) async {
      final service = FakeHotspotService.supported(
        snapshot: hotspotSnapshot(
          availability: const HotspotAvailability(
            bands: [HotspotBandChoice.auto, HotspotBandChoice.ghz2_4],
          ),
        ),
      );
      await pumpScreen(
        tester,
        framed(const HotspotScreen()),
        mode: ShellMode.desktopSimple,
        hotspot: service,
        overrides: hotspotOverrides(),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.hotspot.password));
      await pumpFrames(tester);

      expect(find.text(_labels.hotspot.band24), findsWidgets);
      expect(find.text(_labels.hotspot.band5), findsNothing);
    });
  });

  group('Share Wi-Fi', () {
    testWidgets('names the network and its password whole', (tester) async {
      await pumpHotspot(tester);

      await tester.tap(find.text(_labels.hotspot.share));
      await pumpFrames(tester);

      expect(find.text(hotspotTestPassphrase), findsOneWidget);
      expect(find.text(hotspotTestName), findsWidgets);
    });
  });

  group('the screen state', () {
    final settings = storedHotspotSettings();

    HotspotLook lookOf(
      HotspotSnapshot snapshot, {
      bool tunnelUp = true,
      bool block = true,
    }) =>
        hotspotScreenStateOf(
          snapshot: snapshot,
          settings: storedHotspotSettings(blockWhileVpnOff: block),
          tunnelUp: tunnelUp,
        ).look;

    test('running is told by the tunnel and the block switch', () {
      final on = hotspotSnapshot();
      expect(lookOf(on), HotspotLook.running);
      expect(lookOf(on, tunnelUp: false), HotspotLook.withoutInternet);
      expect(lookOf(on, tunnelUp: false, block: false), HotspotLook.withoutVpn);
    });

    test('a hotspot not yet reported on reads as starting', () {
      expect(
        lookOf(hotspotSnapshot(status: HotspotStatus.off)),
        HotspotLook.starting,
      );
    });

    test('a blocked device that is away holds no place', () {
      final state = hotspotScreenStateOf(
        snapshot: hotspotSnapshot(),
        settings: settings,
        tunnelUp: true,
      );

      expect(state.devicesOnNetwork, 3);
    });
  });

  group('the code that joins the network', () {
    test('is the WPA standard with the name and the password', () {
      expect(
        wifiJoinPayload(name: 'Glitch 7F3A', passphrase: 'k7rm2xqp9vtd'),
        'WIFI:T:WPA;S:Glitch 7F3A;P:k7rm2xqp9vtd;;',
      );
    });

    test('escapes what the format reserves', () {
      expect(
        wifiJoinPayload(name: r'a;b,c:d"e\f', passphrase: 'p;q'),
        r'WIFI:T:WPA;S:a\;b\,c\:d\"e\\f;P:p\;q;;',
      );
    });
  });

  testWidgets('the toggle of the block switch follows the stored value', (
    tester,
  ) async {
    await pumpHotspot(tester);

    expect(
      tester.widget<GlitchToggle>(find.byType(GlitchToggle)).value,
      isTrue,
    );
  });
}
