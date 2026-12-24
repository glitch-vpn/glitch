// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/desktop_window.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/utils/platform_channels.dart';
import 'package:window_manager/window_manager.dart';

import '../support/window_manager_channel.dart';

/// The client area `window_manager` gives the bounds at [ratio], in physical
/// pixels: it truncates logical × ratio for the size, truncates the minimum to
/// whole logical pixels before scaling it, and Windows holds the window to the
/// minimum. Its resize border is 8 on the left, the right and the bottom.
({int width, int height}) _client(
  WindowBounds bounds,
  double ratio, {
  required int topInset,
}) {
  int outer(double size, double minimum) {
    final sized = (size * ratio).truncate();
    final floor = (minimum.truncate() * ratio).truncate();
    return sized > floor ? sized : floor;
  }

  return (
    width: outer(bounds.size.width, bounds.minimum.width) - 16,
    height: outer(bounds.size.height, bounds.minimum.height) - 8 - topInset,
  );
}

const _desktopShells = [ShellMode.desktopSimple, ShellMode.desktopAdvanced];

/// A live run sees one scale; this walks the scales Windows offers, where the
/// plugin's truncation drops half a pixel the eye cannot see in a golden.
void main() {
  group('the client area holds the frame', () {
    for (final ratio in [1.0, 1.25, 1.5, 1.75, 2.0, 2.25, 2.5, 3.0]) {
      for (final topInset in [0, 1]) {
        test('at $ratio with a top inset of $topInset', () {
          for (final mode in _desktopShells) {
            final frame = mode.frame;
            final client = _client(
              windowBounds(frame, ratio, topInset: topInset),
              ratio,
              topInset: topInset,
            );

            expect(client.width, greaterThanOrEqualTo(frame.width * ratio));
            expect(client.height, greaterThanOrEqualTo(frame.height * ratio));
            expect(client.width, lessThanOrEqualTo(frame.width * ratio + 2));
            expect(client.height, lessThanOrEqualTo(frame.height * ratio + 2));
          }
        });
      }
    }
  });

  // The minimum reaches only whole logical pixels × ratio, so a window height
  // whose physical pixels that cannot hit — odd at 2.0, 1103 at 1.5 — comes
  // out one pixel over.
  group('the client area is the frame exactly', () {
    for (final (ratio, topInset, heightOver) in [
      (1.0, 0, 0),
      (1.0, 1, 0),
      (1.5, 0, 1),
      (1.5, 1, 0),
      (2.0, 0, 0),
      (2.0, 1, 1),
    ]) {
      test('at $ratio with a top inset of $topInset, '
          'save $heightOver of height', () {
        for (final mode in _desktopShells) {
          final frame = mode.frame;
          final client = _client(
            windowBounds(frame, ratio, topInset: topInset),
            ratio,
            topInset: topInset,
          );

          expect(client.width, frame.width * ratio);
          expect(client.height, frame.height * ratio + heightOver);
        }
      });
    }
  });

  group('resizes', () {
    late List<String> printed;
    late DebugPrintCallback restore;

    setUp(() {
      printed = [];
      restore = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
      addTearDown(() => debugPrint = restore);
    });

    test('one that fails leaves the next to run', () async {
      final applied = <ShellMode>[];
      final resizes = WindowResizes((mode) async {
        if (mode == ShellMode.desktopAdvanced) {
          throw PlatformException(code: 'resize', message: 'C:\\Users\\x');
        }
        applied.add(mode);
      });

      resizes.add(ShellMode.desktopSimple);
      resizes.add(ShellMode.desktopAdvanced);
      await resizes.add(ShellMode.mobile);

      expect(applied, [ShellMode.desktopSimple, ShellMode.mobile]);
      expect(printed, [
        'window resize to desktopAdvanced failed: PlatformException(resize)',
      ]);
    });

    test('they run in the order they were asked for', () async {
      final applied = <ShellMode>[];
      final resizes = WindowResizes((mode) async {
        await Future<void>.delayed(
          Duration(milliseconds: mode == ShellMode.desktopSimple ? 20 : 0),
        );
        applied.add(mode);
      });

      resizes.add(ShellMode.desktopSimple);
      await resizes.add(ShellMode.desktopAdvanced);

      expect(applied, [ShellMode.desktopSimple, ShellMode.desktopAdvanced]);
    });
  });

  group('a window on its screen', () {
    late TestWidgetsFlutterBinding binding;

    setUp(() {
      binding = TestWidgetsFlutterBinding.ensureInitialized();
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
    });

    // What a test's platform reports: the plugin reads it past the test view.
    const ratio = 3.0;

    /// Has the runner report [workArea] and the plugin's window stand at [at],
    /// and answers the window the plugin's calls leave, in physical pixels.
    _Window windowOn({
      required Offset at,
      required List<int>? workArea,
      bool workAreaFails = false,
      bool maximised = false,
    }) {
      expect(windowManager.getDevicePixelRatio(), ratio);
      final window = _Window(at, ShellMode.desktopSimple.frame * ratio);
      final messenger = binding.defaultBinaryMessenger;
      mockWindowManager((call) async {
        switch (call.method) {
          case 'getBounds':
            return {
              'x': window.at.dx / ratio,
              'y': window.at.dy / ratio,
              'width': window.size.width / ratio,
              'height': window.size.height / ratio,
            };
          case 'setMinimumSize':
            window.takeMinimum(call.arguments as Map, ratio);
          case 'setBounds':
            window.take(call.arguments as Map, ratio);
          case 'isMaximized':
            return maximised;
          case 'isMinimized' || 'isFullScreen':
            return false;
        }
        return null;
      });
      messenger.setMockMethodCallHandler(deviceChannel, (_) async {
        if (workAreaFails) throw PlatformException(code: 'unavailable');
        return workArea;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(deviceChannel, null),
      );
      return window;
    }

    Future<Offset> moved({
      required Offset at,
      required List<int>? workArea,
      bool workAreaFails = false,
      bool maximised = false,
    }) async {
      final window = windowOn(
        at: at,
        workArea: workArea,
        workAreaFails: workAreaFails,
        maximised: maximised,
      );
      await resizeToShell(ShellMode.desktopAdvanced);
      return window.at;
    }

    // The advanced frame is 3540 physical pixels wide, 3558 with the resize
    // border and the whole-logical minimum; 8 may hang past either side.
    test('moves no further than it overflows', () async {
      expect(
        await moved(at: const Offset(1000, 55), workArea: [0, 0, 4000, 3000]),
        const Offset(450, 55),
      );
    });

    test('that fits stays where it is', () async {
      expect(
        await moved(at: const Offset(100, 40), workArea: [0, 0, 4000, 3000]),
        const Offset(100, 40),
      );
    });

    test('moves clear of a taskbar on a screen left of the primary', () async {
      expect(
        await moved(
          at: const Offset(-4500, -20),
          workArea: [-3900, 0, 0, 3000],
        ),
        const Offset(-3908, 0),
      );
    });

    test('is sized where it stands when the screen is unknown', () async {
      expect(
        await moved(
          at: const Offset(900, 900),
          workArea: null,
          workAreaFails: true,
        ),
        const Offset(900, 900),
      );
    });

    test('is not moved while it is maximised', () async {
      expect(
        await moved(
          at: const Offset(900, 900),
          workArea: [0, 0, 3840, 2016],
          maximised: true,
        ),
        const Offset(900, 900),
      );
    });

    /// A window [window] whole on the screen of [workArea], its header's edge
    /// at or under the screen's: only the resize border passes the others.
    void expectWhole(_Window window, List<int> workArea) {
      final [left, top, right, bottom] = workArea;
      final rect = window.at & window.size;
      expect(rect.left, greaterThanOrEqualTo(left - 8));
      expect(rect.top, greaterThanOrEqualTo(top));
      expect(rect.right, lessThanOrEqualTo(right + 8));
      expect(rect.bottom, lessThanOrEqualTo(bottom + 8));
      expect(window.minimum.width, lessThanOrEqualTo(rect.width));
      expect(window.minimum.height, lessThanOrEqualTo(rect.height));
    }

    // 744x730 is 2232x2190 here, and 1180x730 is 3540x2190. The third screen
    // leaves a height the minimum's whole logical pixels cannot reach.
    for (final workArea in [
      [0, 0, 3840, 2016],
      [-3300, 90, -20, 1950],
      [0, 0, 3840, 2017],
    ]) {
      for (final mode in _desktopShells) {
        test('shorter than the ${mode.name} frame, $workArea, is whole '
            'after a resize', () async {
          final window = windowOn(
            at: const Offset(300, -30),
            workArea: workArea,
          );
          await resizeToShell(mode);

          expectWhole(window, workArea);
          expect(window.size.height, workArea[3] - workArea[1] + 8);
        });
      }

      test('opens whole on $workArea', () async {
        final window = windowOn(at: const Offset(300, 300), workArea: workArea);
        final [left, top, right, bottom] = workArea;
        final display = {
          'id': '1',
          'name': 'screen',
          'size': {'width': (right - left) / ratio, 'height': 1080 / ratio},
          'visiblePosition': {'dx': left / ratio, 'dy': top / ratio},
          'visibleSize': {
            'width': (right - left) / ratio,
            'height': (bottom - top) / ratio,
          },
          'scaleFactor': ratio,
        };
        const screens = MethodChannel(
          'dev.leanflutter.plugins/screen_retriever',
        );
        final messenger = binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          screens,
          (call) async => switch (call.method) {
            'getPrimaryDisplay' => display,
            'getAllDisplays' => {
              'displays': [display],
            },
            _ => {'dx': 0.0, 'dy': 0.0},
          },
        );
        addTearDown(() => messenger.setMockMethodCallHandler(screens, null));

        await showDesktopWindow(ShellMode.desktopSimple);

        expectWhole(window, workArea);
      });
    }
  });
}

/// The system's window as the plugin's calls leave it: a size held to the
/// minimum, each truncated the way the plugin truncates it.
class _Window {
  _Window(this.at, this.size);

  Offset at;
  Size size;
  Size minimum = Size.zero;

  void takeMinimum(Map<dynamic, dynamic> sent, double ratio) {
    double side(String name) =>
        ((sent[name] as double).truncate() * ratio).truncateToDouble();
    minimum = Size(side('width'), side('height'));
  }

  void take(Map<dynamic, dynamic> sent, double ratio) {
    double? physical(String name) => switch (sent[name]) {
      final double value => (value * ratio).truncateToDouble(),
      _ => null,
    };
    if ((physical('x'), physical('y')) case (final x?, final y?)) {
      at = Offset(x, y);
    }
    if ((physical('width'), physical('height')) case (
      final width?,
      final height?,
    )) {
      size = Size(
        math.max(width, minimum.width),
        math.max(height, minimum.height),
      );
    }
  }
}
