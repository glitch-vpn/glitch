// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/failure_text.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/data/db/tables.dart' show HotspotBandChoice;
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/vpn/hotspot_service.dart';
import 'package:glitch/features/hotspot/application/hotspot_screen_state.dart';
import 'package:glitch/features/hotspot/application/wifi_join_payload.dart';
import 'package:glitch/features/hotspot/presentation/hotspot_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/copy_button.dart';
import '../../support/fake_hotspot_service.dart';
import '../../support/hotspot_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();
final _shortMessage = _labels.hotspot.passwordShort(
  min: HotspotService.passphraseMinLength,
);

/// The hotspot's screen acts through the service and shows what it reports.
void main() {
  setUpAll(loadAppFonts);

  Finder button(String label) =>
      find.widgetWithText(GlitchButton, label, skipOffstage: false);

  testWidgets('reads from the top of a body that centres its pages', (
    tester,
  ) async {
    // The desktop shell lays its body out in a row that centres it.
    await pumpScreen(
      tester,
      framed(const Row(children: [Expanded(child: HotspotScreen())])),
      mode: ShellMode.desktopSimple,
      hotspot: FakeHotspotService.supported(snapshot: hotspotSnapshot()),
      overrides: hotspotOverrides(),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);

    final scroll = find.descendant(
      of: find.byType(HotspotScreen),
      matching: find.byType(SingleChildScrollView),
    );
    expect(
      tester.getTopLeft(scroll.first).dy,
      tester.getTopLeft(find.byKey(frameKey)).dy,
    );
  });

  testWidgets('Block blocks the device of its row, Unblock unblocks', (
    tester,
  ) async {
    final service = await pumpHotspotScreen(tester);

    await tester.tap(button(_labels.hotspot.block).at(1));
    await tester.tap(button(_labels.hotspot.unblock));
    await pumpFrames(tester);

    expect(service.calls, [
      'block 78:C8:81:0A:3C:91',
      'unblock A4:6C:F1:9B:02:5E',
    ]);
  });

  testWidgets('a failed Retry is reported', (tester) async {
    final service = await pumpHotspotScreen(
      tester,
      snapshot: hotspotSnapshot(
        status: const HotspotStatus(HotspotPhase.failed),
        devices: const [],
      ),
    );
    service.retryResult = const Err(StoreUnavailable(StoreUnreadable()));

    await tester.tap(button(_labels.hotspot.retry));
    await pumpFrames(tester);

    expect(
      find.text(const StoreUnavailable(StoreUnreadable()).localized(_labels)),
      findsOneWidget,
    );
  });

  testWidgets('the limit is told on the disabled Block', (tester) async {
    await pumpHotspotScreen(
      tester,
      snapshot: hotspotSnapshot(canBlockMore: false),
    );

    expect(
      find.byTooltip(
        _labels.hotspot.blockLimit(max: HotspotService.maxBlockedDevices),
      ),
      findsNWidgets(3),
    );
  });

  test('the limits the service names are the ones its checks hold', () {
    bool name(int bytes) => HotspotService.isValidName('a' * bytes);
    bool password(int length) => HotspotService.isValidPassphrase('a' * length);

    expect(name(HotspotService.nameMaxBytes), isTrue);
    expect(name(HotspotService.nameMaxBytes + 1), isFalse);
    expect(password(HotspotService.passphraseMinLength), isTrue);
    expect(password(HotspotService.passphraseMinLength - 1), isFalse);
    expect(password(HotspotService.passphraseMaxLength), isTrue);
    expect(password(HotspotService.passphraseMaxLength + 1), isFalse);
  });

  testWidgets('Block is disabled once no more can be blocked', (tester) async {
    final service = await pumpHotspotScreen(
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
    final service = await pumpHotspotScreen(tester);

    await tester.tap(find.text(_labels.hotspot.blockWithoutVpn));
    await pumpFrames(tester);

    expect(service.calls, ['setBlockWhileVpnOff false']);
  });

  testWidgets('a failed start offers Retry, and says why', (tester) async {
    final service = await pumpHotspotScreen(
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
    await pumpHotspotScreen(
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
    await pumpHotspotScreen(tester, tunnelUp: false);

    expect(find.text(_labels.hotspot.state.runningNoInternet), findsOneWidget);
  });

  testWidgets('no devices is one line and no count', (tester) async {
    await pumpHotspotScreen(
      tester,
      snapshot: hotspotSnapshot(devices: const []),
    );

    expect(find.text(_labels.hotspot.noDevices), findsOneWidget);
    expect(find.textContaining(' of 8'), findsNothing);
  });

  testWidgets('the band line is there only where the adapter has bands', (
    tester,
  ) async {
    await pumpHotspotScreen(
      tester,
      snapshot: hotspotSnapshot(availability: const HotspotAvailability()),
    );

    expect(find.text(_labels.hotspot.band), findsNothing);
  });

  group('the network panel', () {
    Future<FakeHotspotService> openPanel(WidgetTester tester) async {
      final service = await pumpHotspotScreen(tester);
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
      expect(find.text(_shortMessage), findsNothing);
      FocusManager.instance.primaryFocus?.unfocus();
      await pumpFrames(tester);

      expect(find.text(_shortMessage), findsOneWidget);
      expect(tester.widget<GlitchButton>(save()).onPressed, isNull);
    });

    testWidgets('the password is typed masked until the eye is pressed', (
      tester,
    ) async {
      await openPanel(tester);

      EditableText password() =>
          tester.widget<EditableText>(find.byType(EditableText).last);
      expect(password().obscureText, isTrue);
      await tester.enterText(find.byType(EditableText).last, 'correct horse');
      await pumpFrames(tester);
      expect(password().controller.text, 'correct horse');
      expect(password().obscureText, isTrue);

      await tester.tap(find.bySemanticsLabel(_labels.hotspot.showPassword));
      await pumpFrames(tester);
      expect(password().obscureText, isFalse);
    });

    Future<void> typeAndLeave(
      WidgetTester tester, {
      required int field,
      required String text,
    }) async {
      await tester.enterText(find.byType(EditableText).at(field), text);
      await pumpFrames(tester);
      FocusManager.instance.primaryFocus?.unfocus();
      await pumpFrames(tester);
    }

    testWidgets('a name stops at its byte limit and counts toward it', (
      tester,
    ) async {
      await openPanel(tester);
      EditableText name() =>
          tester.widget<EditableText>(find.byType(EditableText).first);

      await tester.enterText(find.byType(EditableText).first, 'a' * 25);
      await pumpFrames(tester);
      expect(find.text('25/32'), findsNothing);

      await tester.enterText(find.byType(EditableText).first, 'a' * 26);
      await pumpFrames(tester);
      expect(find.text('26/32'), findsOneWidget);

      // Seventeen two-byte letters would be 34 bytes: the last is refused.
      await tester.enterText(find.byType(EditableText).first, 'ж' * 17);
      await pumpFrames(tester);
      expect(name().controller.text, 'ж' * 16);
      expect(find.text('32/32'), findsOneWidget);
      expect(tester.widget<GlitchButton>(save()).onPressed, isNotNull);
    });

    testWidgets('an empty name holds Save', (tester) async {
      await openPanel(tester);

      await tester.enterText(find.byType(EditableText).first, '');
      await pumpFrames(tester);

      expect(tester.widget<GlitchButton>(save()).onPressed, isNull);
    });

    testWidgets(
      'a band the adapter lacks neither changes the panel nor is lost',
      (tester) async {
        await pumpHotspotScreen(
          tester,
          settings: storedHotspotSettings(band: HotspotBandChoice.ghz5),
          snapshot: hotspotSnapshot(
            availability: const HotspotAvailability(
              bands: [HotspotBandChoice.auto, HotspotBandChoice.ghz2_4],
            ),
          ),
        );
        await tester.tap(find.text(_labels.hotspot.password));
        await pumpFrames(tester);
        expect(tester.widget<GlitchButton>(save()).onPressed, isNull);

        await tester.enterText(find.byType(EditableText).first, 'Living room');
        await pumpFrames(tester);
        await tester.tap(save());
        await pumpFrames(tester);

        expect(
          find.byType(EditableText),
          findsNothing,
          reason: 'Save closed the panel',
        );
      },
    );

    testWidgets('a password over the limit says how long it may be', (
      tester,
    ) async {
      await openPanel(tester);

      await typeAndLeave(
        tester,
        field: 1,
        text: 'a' * (HotspotService.passphraseMaxLength + 1),
      );

      expect(
        find.text(
          _labels.hotspot.passwordLong(max: HotspotService.passphraseMaxLength),
        ),
        findsOneWidget,
      );
      expect(tester.widget<GlitchButton>(save()).onPressed, isNull);
    });

    testWidgets('a password with other characters names the ones it takes', (
      tester,
    ) async {
      await openPanel(tester);

      await typeAndLeave(tester, field: 1, text: 'пароль-пароль');

      expect(find.text(_labels.hotspot.passwordChars), findsOneWidget);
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

    testWidgets('the password is copied as a secret', (tester) async {
      final secrets = <String?>[];
      captureSecretClipboard(secrets.add);
      await openPanel(tester);

      await tester.tap(findIconButton(_labels.accessibility.copy));
      await pumpFrames(tester);

      expect(secrets, [hotspotTestPassphrase]);
    });

    testWidgets('a band the adapter lacks is not offered', (tester) async {
      await pumpHotspotScreen(
        tester,
        snapshot: hotspotSnapshot(
          availability: const HotspotAvailability(
            bands: [HotspotBandChoice.auto, HotspotBandChoice.ghz2_4],
          ),
        ),
      );
      await tester.tap(find.text(_labels.hotspot.password));
      await pumpFrames(tester);

      expect(find.text(_labels.hotspot.band24), findsWidgets);
      expect(find.text(_labels.hotspot.band5), findsNothing);
    });
  });

  group('Share Wi-Fi', () {
    testWidgets('names the network and its password whole', (tester) async {
      await pumpHotspotScreen(tester);

      await tester.tap(find.text(_labels.hotspot.share));
      await pumpFrames(tester);

      expect(find.text(hotspotTestPassphrase), findsOneWidget);
      expect(find.text(hotspotTestName), findsWidgets);
    });

    testWidgets('copies the password alone as a secret', (tester) async {
      final plain = <String?>[];
      final secrets = <String?>[];
      captureClipboard(plain.add);
      captureSecretClipboard(secrets.add);
      await pumpHotspotScreen(tester);
      await tester.tap(find.text(_labels.hotspot.share));
      await pumpFrames(tester);

      final copies = findIconButton(_labels.accessibility.copy);
      await tester.tap(copies.first);
      await tester.tap(copies.last);
      await pumpFrames(tester);

      expect(plain, [hotspotTestName]);
      expect(secrets, [hotspotTestPassphrase]);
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
          killSwitchOn: false,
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

    test('a blocked device stands after the others', () {
      final state = hotspotScreenStateOf(
        snapshot: hotspotSnapshot(
          devices: [hotspotTestDevices.last, ...hotspotTestDevices.take(3)],
        ),
        settings: settings,
        tunnelUp: true,
        killSwitchOn: false,
      );

      expect(state.devices.map((device) => device.blocked), [
        false,
        false,
        false,
        true,
      ]);
    });

    test('a blocked device that is away holds no place', () {
      final state = hotspotScreenStateOf(
        snapshot: hotspotSnapshot(),
        settings: settings,
        tunnelUp: true,
        killSwitchOn: false,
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
    await pumpHotspotScreen(tester);

    expect(
      tester.widget<GlitchToggle>(find.byType(GlitchToggle)).value,
      isTrue,
    );
  });
}
