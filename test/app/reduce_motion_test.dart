// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/reduce_motion.dart';
import 'package:glitch/app/window_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/utils/platform_channels.dart';
import 'package:glitch/data/data_providers.dart';

import '../support/fixtures.dart' as fixtures;
import '../support/host_says.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const gibibyte = 1024 * 1024 * 1024;

  /// The methods the channel was asked, in order.
  late List<String> asked;

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(deviceChannel, null);
  });

  void answer(Object? Function() reply) {
    asked = [];
    messenger.setMockMethodCallHandler(deviceChannel, (call) async {
      asked.add(call.method);
      return reply();
    });
  }

  Future<bool> verdictOf({
    required bool isLowRamDevice,
    required int totalMemoryBytes,
  }) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    answer(
      () => {
        'isLowRamDevice': isLowRamDevice,
        'totalMemoryBytes': totalMemoryBytes,
      },
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final verdict = await container.read(isWeakDeviceProvider.future);
    expect(asked, ['memory']);
    return verdict;
  }

  group('the device verdict', () {
    test('is on when Android calls the device low on RAM', () async {
      expect(
        await verdictOf(isLowRamDevice: true, totalMemoryBytes: 4 * gibibyte),
        isTrue,
      );
    });

    test('is on under 1.5 GiB of memory', () async {
      expect(
        await verdictOf(
          isLowRamDevice: false,
          totalMemoryBytes: weakDeviceMemoryBytes - 1,
        ),
        isTrue,
      );
    });

    test('is off at 1.5 GiB with no low-RAM flag', () async {
      expect(
        await verdictOf(
          isLowRamDevice: false,
          totalMemoryBytes: weakDeviceMemoryBytes,
        ),
        isFalse,
      );
    });

    test('is off when the channel fails', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      answer(() => throw PlatformException(code: 'broken'));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(await container.read(isWeakDeviceProvider.future), isFalse);
      expect(asked, ['memory']);
    });

    test('is off elsewhere, and never asks the channel', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      answer(() => {'isLowRamDevice': true, 'totalMemoryBytes': gibibyte});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(await container.read(isWeakDeviceProvider.future), isFalse);
      expect(asked, isEmpty);
    });

    test(
      'is read once per process, though nothing listens between reads',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        answer(() => {'isLowRamDevice': true, 'totalMemoryBytes': gibibyte});
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final first = container.listen(isWeakDeviceProvider, (_, _) {});
        await container.read(isWeakDeviceProvider.future);
        first.close();
        await Future<void>.delayed(Duration.zero);
        await container.read(isWeakDeviceProvider.future);
        expect(asked, ['memory']);
      },
    );
  });

  group('animations off on Windows', () {
    Future<ProviderContainer> start() async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(systemAnimationsDisabledProvider, (_, _) {});
      await container
          .read(systemAnimationsDisabledProvider.notifier)
          .firstAnswer;
      return container;
    }

    Future<void> push(bool disabled) =>
        hostSays(deviceChannel, 'systemAnimationsDisabledChanged', disabled);

    test('is true when Animation effects is off', () async {
      answer(() => true);
      final container = await start();
      expect(asked, ['systemAnimationsDisabled']);
      expect(container.read(systemAnimationsDisabledProvider), isTrue);
    });

    test('is false when Animation effects is on', () async {
      answer(() => false);
      final container = await start();
      expect(asked, ['systemAnimationsDisabled']);
      expect(container.read(systemAnimationsDisabledProvider), isFalse);
    });

    test('follows a change the runner pushes', () async {
      answer(() => false);
      final container = await start();

      await push(true);
      expect(container.read(systemAnimationsDisabledProvider), isTrue);
      await push(false);
      expect(container.read(systemAnimationsDisabledProvider), isFalse);
    });

    testWidgets(
      'routes follow Animation effects from the first frame',
      (tester) async {
        answer(() => true);
        final container = await start();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: WindowShell(
              device: ShellMode.desktopSimple,
              builder:
                  (_, _) => const MaterialApp(
                    home: SizedBox.shrink(key: Key('home')),
                  ),
            ),
          ),
        );
        bool disabled() => MediaQuery.disableAnimationsOf(
          tester.element(find.byKey(const Key('home'))),
        );
        expect(disabled(), isTrue);
        await push(false);
        await tester.pump();
        expect(disabled(), isFalse);
        await push(true);
        await tester.pump();
        expect(disabled(), isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    test('keeps a change pushed before the first answer arrives', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      final reply = Completer<bool>();
      messenger.setMockMethodCallHandler(
        deviceChannel,
        (call) async => reply.future,
      );
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(systemAnimationsDisabledProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      await push(true);
      reply.complete(false);
      await container
          .read(systemAnimationsDisabledProvider.notifier)
          .firstAnswer;
      expect(container.read(systemAnimationsDisabledProvider), isTrue);
    });

    test('is false when the call fails', () async {
      answer(() => throw PlatformException(code: 'broken'));
      final container = await start();
      expect(asked, ['systemAnimationsDisabled']);
      expect(container.read(systemAnimationsDisabledProvider), isFalse);
    });

    test('is false when the runner has no channel', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      messenger.setMockMethodCallHandler(deviceChannel, null);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(systemAnimationsDisabledProvider, (_, _) {});
      await container
          .read(systemAnimationsDisabledProvider.notifier)
          .firstAnswer;
      expect(container.read(systemAnimationsDisabledProvider), isFalse);
    });

    test(
      'releases the channel handler when the container is disposed',
      () async {
        answer(() => true);
        final container = await start();
        container.dispose();

        // A handler left behind would write to the disposed notifier and
        // report an error the test fails on.
        await push(true);
      },
    );
  });

  group('Reduce motion', () {
    Future<ProviderContainer> pumpedContainer(
      WidgetTester tester, {
      required bool? chosen,
      required bool weak,
      bool preferencesLoaded = true,
      bool systemAnimationsOff = false,
    }) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: systemAnimationsOff);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final container = ProviderContainer(
        overrides: [
          preferencesProvider.overrideWith(
            (ref) =>
                preferencesLoaded
                    ? Stream.value(fixtures.preferences(reduceMotion: chosen))
                    : const Stream.empty(),
          ),
          isWeakDeviceProvider.overrideWith((ref) async => weak),
        ],
      );
      addTearDown(container.dispose);
      container.listen(preferencesProvider, (_, _) {});
      container.listen(isWeakDeviceProvider, (_, _) {});
      await tester.pump();
      return container;
    }

    Future<bool> read(
      WidgetTester tester, {
      required bool? chosen,
      required bool weak,
      bool preferencesLoaded = true,
      bool systemAnimationsOff = false,
    }) async {
      final container = await pumpedContainer(
        tester,
        chosen: chosen,
        weak: weak,
        preferencesLoaded: preferencesLoaded,
        systemAnimationsOff: systemAnimationsOff,
      );
      return container.read(reduceMotionProvider);
    }

    testWidgets('follows the device while the choice is unset', (tester) async {
      expect(await read(tester, chosen: null, weak: true), isTrue);
      expect(await read(tester, chosen: null, weak: false), isFalse);
    });

    testWidgets('is on when the person turned it on, on any device', (
      tester,
    ) async {
      expect(await read(tester, chosen: true, weak: false), isTrue);
    });

    testWidgets('is off when the person turned it off, on a weak device', (
      tester,
    ) async {
      expect(await read(tester, chosen: false, weak: true), isFalse);
    });

    testWidgets('follows the device while the preferences load', (
      tester,
    ) async {
      expect(
        await read(tester, chosen: false, weak: true, preferencesLoaded: false),
        isTrue,
      );
    });

    testWidgets('is on when the system has animations off', (tester) async {
      expect(
        await read(
          tester,
          chosen: null,
          weak: false,
          systemAnimationsOff: true,
        ),
        isTrue,
      );
    });

    testWidgets('is off when the person turned it off, animations off too', (
      tester,
    ) async {
      expect(
        await read(
          tester,
          chosen: false,
          weak: false,
          systemAnimationsOff: true,
        ),
        isFalse,
      );
    });

    testWidgets('follows the system animations setting while running', (
      tester,
    ) async {
      final container = await pumpedContainer(
        tester,
        chosen: null,
        weak: false,
      );
      expect(container.read(reduceMotionProvider), isFalse);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pump();
      expect(container.read(reduceMotionProvider), isTrue);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures();
      await tester.pump();
      expect(container.read(reduceMotionProvider), isFalse);

      // The test binding checks for pending timers before the teardown runs.
      container.dispose();
      await tester.pump();
    });
  });
}
