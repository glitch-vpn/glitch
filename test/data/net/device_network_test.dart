// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/device_network.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group("Android's answer", () {
    const channel = MethodChannel('io.github.glitchvpn/network');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('is offline only when the system says so', () async {
      const network = AndroidDeviceNetwork();
      expect(await network.isOffline(), isFalse);

      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'isOffline',
      );
      expect(await network.isOffline(), isTrue);
    });
  });

  test(
    'Windows tells of a network only when there was none before it',
    () async {
      const none = 1, local = 2, internet = 3, constrained = 4;
      int? level = internet;
      late void Function() hintChanged;
      var arrived = 0;
      final watch = WindowsDeviceNetwork(
        readLevel: () => level,
        watchHint: (onChange) {
          hintChanged = onChange;
          return () {};
        },
      ).arrivals.listen((_) => arrived++);
      addTearDown(watch.cancel);

      Future<int> after(List<int?> levels) async {
        arrived = 0;
        for (level in levels) {
          hintChanged();
        }
        await pumpEventQueue();
        return arrived;
      }

      expect(await after([internet, constrained, internet, null, internet]), 0);
      expect(await after([none, local]), 0);
      expect(await after([internet, internet]), 1);
      expect(await after([none, constrained]), 1);
    },
  );

  test(
    'Windows answers, and is watched and left again',
    () async {
      const network = WindowsDeviceNetwork();
      expect(await network.isOffline(), isA<bool>());

      final watch = network.arrivals.listen((_) {});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await watch.cancel();
    },
    skip: Platform.isWindows ? false : 'iphlpapi is on Windows only',
  );
}
