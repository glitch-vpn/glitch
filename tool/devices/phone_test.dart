// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../fake_provider/vless_server.dart';
import 'android_device.dart';

/// What only a phone in the hand shows: its maker's own rules for an app that
/// is not on the screen, and a Wi-Fi that goes. The first check sets the app up
/// for the others.
///
/// Lock and restart checks need the phone's PIN in GLITCH_PHONE_PIN.
void main() {
  final pin = Platform.environment['GLITCH_PHONE_PIN'] ?? '';
  final locked = pin.isEmpty ? 'GLITCH_PHONE_PIN is not set' : null;
  Future<AndroidDevice> prepare({required bool largeAuto}) async {
    final phone = await AndroidDevice.attached(television: false);
    await phone.install(largeAuto: largeAuto);
    await phone.followSubscriptionLink();
    await phone.press(t.addConfig.submit);
    await phone.press(t.addConfig.done);
    await phone.press(t.common.next);
    await phone.press(t.onboarding.mode.advanced);
    await phone.press(t.common.done);
    await phone.press(t.navigation.settings);
    await phone.pressRow(t.settings.tab.connection);
    await phone.pressRow(t.settings.autostart.title);
    await phone.shell('input swipe 500 1600 500 600');
    await phone.pressRow(t.settings.pingAddress.title);
    await phone.press(t.settings.pingAddress.custom);
    await phone.type('http://$pingBehindServer');
    await phone.press(t.common.save);
    await phone.press(t.accessibility.back);
    await phone.press(t.navigation.home);
    await phone.allowAutostart();
    await phone.putTileInShade();
    return phone;
  }

  group('Auto with one working server in a long list', () {
    late AndroidDevice phone;
    setUpAll(() async {
      phone = await prepare(largeAuto: true);
    });
    test('a tile start without a window opens a page', () async {
      await phone.endInBackground();
      await phone.pressTile();
      expect(await phone.siteOpens(), phone.server.page);
      await phone.pressTile();
      await phone.vpnIsGone();
    });
    test('locking the phone during Connect still opens a page', () async {
      await phone.open();
      await phone.press(t.accessibility.connect);
      await phone.key('SLEEP');
      try {
        expect(await phone.siteOpens(), phone.server.page);
      } finally {
        await phone.wake(pin);
      }
    }, skip: locked);
  });

  group('A single server', () {
    late final AndroidDevice phone;
    setUpAll(() async {
      phone = await prepare(largeAuto: false);
    });

    setUp(() async {
      if (await phone.vpnNumber() != 'no VPN') return;
      await phone.pressTile();
      expect(await phone.siteOpens(), phone.server.page);
    });

    test(
      'the VPN stays on when the app is swept out of the recent ones',
      () async {
        final before = await phone.vpnNumber();
        await phone.sweepOutOfRecents();
        await Future<void>.delayed(const Duration(seconds: 15));
        expect(await phone.siteOpens(), phone.server.page);
        expect(await phone.vpnNumber(), before);
      },
    );

    test(
      'a page opens again by itself once Wi-Fi is back after 16 seconds',
      () async {
        await phone.shell('svc wifi disable');
        await Future<void>.delayed(const Duration(seconds: 16));
        expect(await phone.siteOpens(within: Duration.zero), isNull);
        await phone.shell('svc wifi enable');
        // The phone takes up to a minute to join it.
        await phone.waitFor(
          'cmd wifi status',
          'Wifi is connected',
          within: const Duration(minutes: 2),
        );
        expect(await phone.siteOpens(), phone.server.page);
      },
    );

    for (final wait in ['0', '0.2', '0.6']) {
      test('opened $wait s after a press on its tile, the app connects and '
          'disconnects', () async {
        await phone.pressTile();
        await phone.vpnIsGone();
        await phone.endInBackground();
        await phone.pressTile();
        await phone.shell('sleep $wait');
        await phone.open();
        await phone.see(t.connectionInfo.state.connected);
        expect(await phone.siteOpens(), phone.server.page);
        await phone.press(t.accessibility.disconnect);
        await phone.vpnIsGone();
      });
    }

    test('the VPN comes back after each of five crashes with its tile in the '
        'shade', () async {
      for (var crash = 1; crash <= 5; crash++) {
        // A crash within a minute of a return would end it: a stop forgets that.
        await phone.pressTile();
        await phone.vpnIsGone();
        await phone.stop();
        await phone.pressTile();
        expect(await phone.siteOpens(), phone.server.page);
        await phone.shell('cmd statusbar expand-settings; sleep 1');
        await phone.crash();
        expect(await phone.siteOpens(), phone.server.page, reason: '#$crash');
        await phone.shell('cmd statusbar collapse');
      }
    });

    test(
      'a page opens at once after five minutes of sleep',
      () async {
        final before = await phone.vpnNumber();
        await phone.sleep(const Duration(minutes: 5));
        await phone.wake(pin);
        final page = await phone.siteOpens(within: const Duration(seconds: 10));
        expect(page, phone.server.page);
        expect(await phone.vpnNumber(), before);
      },
      skip: locked,
      timeout: const Timeout(Duration(minutes: 8)),
    );

    test('the VPN is back by itself after a restart', () async {
      await phone.restart(pin);
      final page = await phone.siteOpens(within: const Duration(minutes: 2));
      expect(page, phone.server.page);
    }, skip: locked);
  });
}
