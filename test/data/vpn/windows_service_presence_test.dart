// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';

void main() {
  test('a presence answer is running, stopped or absent', () {
    expect(
      windowsServicePresenceFrom('running'),
      WindowsServicePresence.running,
    );
    expect(
      windowsServicePresenceFrom('stopped'),
      WindowsServicePresence.stopped,
    );
    expect(windowsServicePresenceFrom('absent'), WindowsServicePresence.absent);
    expect(windowsServicePresenceFrom(null), WindowsServicePresence.absent);
    expect(windowsServicePresenceFrom('other'), WindowsServicePresence.absent);
  });

  test(
    'off Windows the service is absent and the channel is not asked',
    () async {
      var asked = false;
      final source = PlatformWindowsServicePresence(
        isWindows: false,
        readChannel: () async {
          asked = true;
          return 'running';
        },
      );

      expect(await source.read(), WindowsServicePresence.absent);
      expect(asked, isFalse);
    },
  );

  test('a missing channel reads as no service installed', () async {
    final source = PlatformWindowsServicePresence(
      isWindows: true,
      readChannel: () async => null,
    );

    expect(await source.read(), WindowsServicePresence.absent);
  });

  test('Windows reports the channel answer', () async {
    final source = PlatformWindowsServicePresence(
      isWindows: true,
      readChannel: () async => 'stopped',
    );

    expect(await source.read(), WindowsServicePresence.stopped);
  });

  test('a block that nothing shows is told from one that does not hold; with '
      'no runner none is claimed', () async {
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    addTearDown(
      () => messenger.setMockMethodCallHandler(vpnServiceChannel, null),
    );
    final source = PlatformWindowsServicePresence(isWindows: true);
    expect(await source.blockHolds(), isFalse);
    for (final answer in [true, false, null]) {
      messenger.setMockMethodCallHandler(vpnServiceChannel, (call) async {
        expect(call.method, 'blockHolds');
        return answer;
      });
      expect(await source.blockHolds(), answer);
    }
  });

  testWidgets('a filtering engine that hangs leaves the block unknown', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      vpnServiceChannel,
      (_) => Completer<bool>().future,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        vpnServiceChannel,
        null,
      ),
    );
    bool? holds = true;
    unawaited(
      PlatformWindowsServicePresence(
        isWindows: true,
      ).blockHolds().then((answer) => holds = answer),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(holds, isNull);
  });
}
