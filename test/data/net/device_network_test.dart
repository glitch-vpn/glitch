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

    test('tells an absence and an arrival, to every listener', () async {
      const changes = EventChannel('io.github.glitchvpn/network_changes');
      messenger.setMockStreamHandler(
        changes,
        MockStreamHandler.inline(
          onListen:
              (_, events) =>
                  events
                    ..success(true)
                    ..success(false),
        ),
      );
      addTearDown(() => messenger.setMockStreamHandler(changes, null));

      const network = AndroidDeviceNetwork();
      var arrivals = 0;
      final offline = <bool>[];
      final watches = [
        network.arrivals.listen((_) => arrivals++),
        network.offlineChanges.listen(offline.add),
      ];
      await pumpEventQueue();
      expect(arrivals, 1);
      expect(offline, [true, false]);
      for (final watch in watches) {
        await watch.cancel();
      }
    });
  });

  test(
    'Windows tells what changed, and nothing of what it cannot read',
    () async {
      const none = 1, local = 2, internet = 3, constrained = 4;
      int? level = internet;
      final notices = <void Function()>[];
      final network = WindowsDeviceNetwork(
        readLevel: () => level,
        watch: (onChange) {
          notices.add(onChange);
          return () {};
        },
      );
      var arrived = 0;
      final offline = <bool>[];
      final watches = [
        network.arrivals.listen((_) => arrived++),
        network.offlineChanges.listen(offline.add),
      ];

      Future<String> after(List<int?> levels) async {
        arrived = 0;
        offline.clear();
        for (level in levels) {
          for (final notice in notices) {
            notice();
          }
        }
        await pumpEventQueue();
        return '$arrived $offline';
      }

      expect(
        await after([internet, constrained, internet, null, internet]),
        '0 [false, false, false, false, false]',
      );
      expect(await after([none, null, local]), '0 [true, false, false]');
      expect(await after([internet, internet]), '1 [false, false]');
      expect(await after([none, constrained]), '1 [true, false]');
      for (final watch in watches) {
        await watch.cancel();
      }
    },
  );

  test('Windows misses no change made as the watch begins', () async {
    const none = 1, internet = 3;
    var level = internet;
    late void Function() notice;
    final network = WindowsDeviceNetwork(
      readLevel: () => level,
      watch: (onChange) {
        level = none;
        notice = onChange;
        return () {};
      },
    );
    for (final changes in [network.arrivals, network.offlineChanges]) {
      var heard = 0;
      final watch = changes.listen((_) => heard++);
      expect(await network.isOffline(), isTrue);
      level = internet;
      notice();
      await pumpEventQueue();
      expect(heard, 1);
      await watch.cancel();
    }
  });

  test('Windows is not offline for good where it tells of no change', () async {
    const none = 1;
    final network = WindowsDeviceNetwork(
      readLevel: () => none,
      watch: (_) => null,
    );
    expect(await network.offlineChanges.first, isFalse);
  });

  test('a network with no way out of it is one, an unplugged one is not', () {
    int level(bool leadsOut, int? level) => bestLevelOf([
      (leadsOut: leadsOut, level: level),
      (leadsOut: false, level: null),
    ]);
    const unread = 0, none = 1, local = 2;
    expect(level(false, local), local);
    expect(level(false, unread), local);
    expect(level(true, null), local);
    expect(level(false, null), none);
  });

  test(
    'Windows answers, and is watched and left again',
    () async {
      const network = WindowsDeviceNetwork();
      expect(await network.isOffline(), isA<bool>());

      final watches = [
        network.arrivals.listen((_) {}),
        network.offlineChanges.listen((_) {}),
      ];
      await Future<void>.delayed(const Duration(milliseconds: 50));
      for (final watch in watches) {
        await watch.cancel();
      }
    },
    skip: Platform.isWindows ? false : 'iphlpapi is on Windows only',
  );
}
