// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/windows_tray.dart';
import 'package:glitch_vpn/app/windows_tray_settings.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/vpn/vpn_service.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fake_vpn_service.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final words = AppLocale.en.buildSync();

  test('only a sign-in launch starts with no window', () {
    expect(startsInWindowsTray([]), isFalse);
    expect(startsInWindowsTray(['--tray']), isTrue);
    expect(startsInWindowsTray(['--tray', '--glitch-admin-elevated']), isTrue);
    expect(startsInWindowsTray(['--glitch-admin-elevated']), isFalse);
    expect(startsInWindowsTray(['--tray', 'glitchvpn://example']), isFalse);
  });

  for (final (phase, icon, status, action, enabled) in [
    (
      ConnectionPhase.disconnected,
      WindowsTrayIcon.disconnected,
      'Not connected',
      'Connect',
      true,
    ),
    (
      ConnectionPhase.connecting,
      WindowsTrayIcon.connecting,
      'Connecting to Amsterdam 2…',
      'Disconnect',
      true,
    ),
    (
      ConnectionPhase.connected,
      WindowsTrayIcon.connected,
      'Connected to Amsterdam 2',
      'Disconnect',
      true,
    ),
    (
      ConnectionPhase.disconnecting,
      WindowsTrayIcon.connected,
      'Connected to Amsterdam 2',
      'Disconnect',
      false,
    ),
    (
      ConnectionPhase.error,
      WindowsTrayIcon.error,
      'Connection failed',
      'Connect',
      true,
    ),
  ]) {
    test('${phase.name} maps to the K49 tray icon, tooltip and menu', () {
      final menu = trayMenu((
        phase: phase,
        server: 'Amsterdam 2',
        hasServers: true,
      ), words);
      expect(menu.icon, icon);
      expect(menu.status, status);
      expect(menu.tooltip, 'Glitch VPN\n$status');
      expect(menu.action, action);
      expect(menu.actionDisconnects, action == 'Disconnect');
      expect(menu.actionEnabled, enabled);
      expect(menu.showWindow, 'Show window');
      expect(menu.quit, 'Quit Glitch VPN');
    });
  }

  test('Connect is disabled with no servers, including after an error', () {
    for (final phase in [ConnectionPhase.disconnected, ConnectionPhase.error]) {
      final menu = trayMenu((
        phase: phase,
        server: null,
        hasServers: false,
      ), words);
      expect(menu.action, 'Connect');
      expect(menu.actionEnabled, isFalse);
    }
  });

  test('the tray reports failures before the core is asked to connect', () {
    final menu = trayMenu(
      (phase: ConnectionPhase.disconnected, server: null, hasServers: true),
      words,
      failed: true,
    );
    expect(menu.icon, WindowsTrayIcon.error);
    expect(menu.status, 'Connection failed');
    expect(menu.actionEnabled, isTrue);
  });

  test(
    'both switches are read back from Windows after reopening the app',
    () async {
      final stored = <String, bool>{};
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        windowsTrayChannel,
        (call) async => switch (call.method) {
          'readSettings' => stored,
          'setMinimizeOnClose' =>
            stored['minimizeOnClose'] = call.arguments as bool,
          'setLaunchAtSignIn' =>
            stored['launchAtSignIn'] = call.arguments as bool,
          _ => throw MissingPluginException(),
        },
      );
      addTearDown(() {
        binding.defaultBinaryMessenger.setMockMethodCallHandler(
          windowsTrayChannel,
          null,
        );
      });

      final first = ProviderContainer.test();
      expect(
        await first.read(windowsTrayPreferencesProvider.future),
        defaultWindowsTraySettings,
      );
      final settings = first.read(windowsTrayPreferencesProvider.notifier);
      expect(
        await settings.set(WindowsTraySwitch.minimizeOnClose, false),
        isA<Ok>(),
      );
      expect(
        await settings.set(WindowsTraySwitch.launchAtSignIn, true),
        isA<Ok>(),
      );

      final reopened = ProviderContainer.test();
      expect(await reopened.read(windowsTrayPreferencesProvider.future), (
        minimizeOnClose: false,
        launchAtSignIn: true,
        firstCloseNotified: false,
      ));
    },
  );

  test(
    'the first close notice is shown after hide and survives restart',
    () async {
      var notified = false;
      final events = <String>[];
      FirstTrayCloseNotice newNotice() => FirstTrayCloseNotice(
        wasNotified: () async => notified,
        show: () async {
          events.add('notice');
          return true;
        },
        markNotified: () async => notified = true,
      );
      WindowsCloseRequests newWindow() => WindowsCloseRequests(
        shouldHide: () async => true,
        hide: () async => events.add('hide'),
        notify: newNotice().afterHide,
        stopTunnel: () async => events.add('stop'),
        exit: () async => events.add('exit'),
      );

      final first = newWindow();
      await first.close();
      await first.close();
      await newWindow().close();

      expect(notified, isTrue);
      expect(events, ['hide', 'notice', 'hide', 'hide']);
    },
  );

  test(
    'a refused Windows notice does not spend the first-close flag',
    () async {
      var notified = false;
      var attempts = 0;
      final notice = FirstTrayCloseNotice(
        wasNotified: () async => notified,
        show: () async => ++attempts == 2,
        markNotified: () async => notified = true,
      );
      await notice.afterHide();
      expect(notified, isFalse);
      await notice.afterHide();
      expect(notified, isTrue);
    },
  );

  for (final byMenu in [false, true]) {
    test(
      '${byMenu ? 'tray Quit' : 'close with the switch off'} waits for the tunnel stop',
      () async {
        final service = FakeVpnService()..stopGate = Completer<void>();
        final ready = Completer<Result<void, ConnectFailure>>();
        final events = <String>[];
        final window = WindowsCloseRequests(
          shouldHide: () async => byMenu,
          hide: () async => events.add('hide'),
          notify: () async => events.add('notice'),
          stopTunnel: () => service.stopForQuit(ready.future),
          exit:
              () async => events.add('exit after ${service.disconnects} stop'),
        );

        final quitting = byMenu ? window.quit() : window.close();
        await pumpEventQueue();
        expect(events, isEmpty);
        expect(service.disconnects, 0);
        ready.complete(const Ok(null));
        await pumpEventQueue();
        expect(events, isEmpty);
        service.stopGate!.complete();
        await quitting;

        expect(events, ['exit after 1 stop']);
      },
    );
  }

  testWidgets('a stalled startup still gets a stop before exit', (
    tester,
  ) async {
    final service = FakeVpnService();
    final ready = Completer<Result<void, ConnectFailure>>();
    int? disconnectsAtExit;
    final window = WindowsCloseRequests(
      shouldHide: () async => false,
      hide: () async => fail('Quit must not hide to the tray'),
      notify: () async => fail('Quit must not notify'),
      stopTunnel: () => service.stopForQuit(ready.future),
      exit: () async => disconnectsAtExit = service.disconnects,
    );
    final completion = expectLater(
      window.quit(),
      throwsA(isA<TimeoutException>()),
    );
    await tester.pump(const Duration(seconds: 10));
    await completion;
    expect(disconnectsAtExit, 1);
  });

  test('a refused stop does not strand a quitting app', () async {
    var exited = false;
    final window = WindowsCloseRequests(
      shouldHide: () async => false,
      hide: () async => fail('Quit must not hide to the tray'),
      notify: () async => fail('Quit must not notify'),
      stopTunnel: () async => throw StateError('Stop refused'),
      exit: () async => exited = true,
    );
    await expectLater(window.quit(), throwsStateError);
    expect(exited, isTrue);
  });
}
