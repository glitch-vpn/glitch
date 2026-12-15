// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/window_seen.dart';

/// Counts the frames a ticker under it asks for, which stop while its
/// [TickerMode] is off.
class _Spinner extends StatefulWidget {
  const _Spinner();

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  /// The platform override is released before the test ends, where Flutter's
  /// check for a changed debug variable looks.
  void desktopTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        try {
          await body(tester);
          await tester.pumpWidget(const SizedBox());
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    bool startsHidden = false,
  }) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    if (startsHidden) container.read(windowSeenProvider.notifier).startHidden();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: WindowSeenTickers(child: _Spinner()),
        ),
      ),
    );
    return container;
  }

  bool animating(WidgetTester tester) =>
      tester.state<_SpinnerState>(find.byType(_Spinner)).controller.isAnimating;

  bool tickerActive(WidgetTester tester) =>
      tester
          .state<_SpinnerState>(find.byType(_Spinner))
          .controller
          .lastElapsedDuration !=
      null;

  desktopTest('tickers run while the window is seen', (tester) async {
    await pumpApp(tester);
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.binding.hasScheduledFrame, isTrue);
    expect(animating(tester), isTrue);
  });

  desktopTest('tickers wait for the first show on a tray launch', (
    tester,
  ) async {
    final container = await pumpApp(tester, startsHidden: true);
    await tester.pump();
    expect(container.read(windowSeenProvider), isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);

    container.read(windowSeenProvider.notifier).onWindowEvent('show');
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);
  });

  for (final (hide, show) in [('hide', 'show'), ('minimize', 'restore')]) {
    desktopTest('tickers stop on $hide and run again on $show', (tester) async {
      final container = await pumpApp(tester);
      final seen = container.read(windowSeenProvider.notifier);

      seen.onWindowEvent(hide);
      await tester.pump();
      // The frame the mute itself asked for, after which none is asked for.
      await tester.pump();
      expect(container.read(windowSeenProvider), isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);

      seen.onWindowEvent(show);
      await tester.pump();
      expect(container.read(windowSeenProvider), isTrue);
      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(tickerActive(tester), isTrue);
    });
  }

  desktopTest('a hidden window that is also minimised stays unseen until both '
      'end', (tester) async {
    final container = await pumpApp(tester);
    final seen = container.read(windowSeenProvider.notifier);

    seen.onWindowEvent('minimize');
    seen.onWindowEvent('hide');
    seen.onWindowEvent('show');
    expect(container.read(windowSeenProvider), isFalse);

    seen.onWindowEvent('restore');
    expect(container.read(windowSeenProvider), isTrue);
  });

  desktopTest('a lifecycle that says hidden stops the tickers too', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(container.read(windowSeenProvider), isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(container.read(windowSeenProvider), isTrue);
  });

  desktopTest('a visible unfocused window stays seen', (tester) async {
    final container = await pumpApp(tester);
    await tester.pump(const Duration(milliseconds: 100));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(container.read(windowSeenProvider), isTrue);
    expect(animating(tester), isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  desktopTest('a window event that means nothing leaves it seen', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    container.read(windowSeenProvider.notifier).onWindowEvent('blur');
    expect(container.read(windowSeenProvider), isTrue);
  });

  desktopTest('a window behind another is seen and not in front', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    expect(container.read(windowInFrontProvider), isTrue);
    container.read(windowInFrontProvider.notifier).onWindowEvent('blur');
    expect(container.read(windowSeenProvider), isTrue);
    expect(container.read(windowInFrontProvider), isFalse);

    container.read(windowInFrontProvider.notifier).onWindowEvent('focus');
    expect(container.read(windowInFrontProvider), isTrue);
  });

  desktopTest('a window that opens behind another starts out of front', (
    tester,
  ) async {
    const channel = MethodChannel('window_manager');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'isFocused' ? false : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(windowInFrontProvider);
    await tester.pump();

    expect(container.read(windowInFrontProvider), isFalse);
  });

  desktopTest('a minimised or hidden window is not in front', (tester) async {
    final container = await pumpApp(tester);
    final seen = container.read(windowSeenProvider.notifier);

    seen.onWindowEvent('minimize');
    expect(container.read(windowInFrontProvider), isFalse);
    seen.onWindowEvent('restore');
    expect(container.read(windowInFrontProvider), isTrue);

    seen.onWindowEvent('hide');
    expect(container.read(windowInFrontProvider), isFalse);
    seen.onWindowEvent('show');
    expect(container.read(windowInFrontProvider), isTrue);
  });

  desktopTest('hiding and showing asks once whether the window is focused', (
    tester,
  ) async {
    var focusedQueries = 0;
    const channel = MethodChannel('window_manager');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'isFocused') focusedQueries += 1;
      return call.method == 'isFocused' ? true : null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    final container = await pumpApp(tester);
    container.read(windowInFrontProvider);
    await tester.pump();
    expect(focusedQueries, 1);

    final seen = container.read(windowSeenProvider.notifier);
    seen.onWindowEvent('minimize');
    seen.onWindowEvent('restore');
    seen.onWindowEvent('hide');
    seen.onWindowEvent('show');
    await tester.pump();
    expect(focusedQueries, 1);
  });

  testWidgets('a phone is unseen while inactive or paused', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final container = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(animating(tester), isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      await tester.pump();
      expect(container.read(windowSeenProvider), isFalse);
      expect(
        TickerMode.valuesOf(tester.element(find.byType(_Spinner))).enabled,
        isFalse,
      );
      expect(tester.binding.hasScheduledFrame, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(container.read(windowSeenProvider), isTrue);
      expect(tester.binding.hasScheduledFrame, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      expect(container.read(windowSeenProvider), isFalse);
      expect(
        TickerMode.valuesOf(tester.element(find.byType(_Spinner))).enabled,
        isFalse,
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(const SizedBox());
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a phone is in front only while it is resumed', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final container = await pumpApp(tester);
      expect(container.read(windowInFrontProvider), isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(container.read(windowInFrontProvider), isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(container.read(windowInFrontProvider), isTrue);
      await tester.pumpWidget(const SizedBox());
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
