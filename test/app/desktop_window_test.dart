// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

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

  group('a resize keeps the window on its screen', () {
    late TestWidgetsFlutterBinding binding;

    setUp(() {
      binding = TestWidgetsFlutterBinding.ensureInitialized();
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
    });

    // What a test's platform reports: the plugin reads it past the test view.
    const ratio = 3.0;

    /// Resizes a window standing at [at] on a screen whose [workArea] the
    /// runner reports to the advanced shell, and answers where the plugin was
    /// told to move it, in physical pixels.
    Future<Offset?> moved({
      required Offset at,
      required List<int>? workArea,
      bool workAreaFails = false,
    }) async {
      expect(windowManager.getDevicePixelRatio(), ratio);
      Map<dynamic, dynamic>? sent;
      final messenger = binding.defaultBinaryMessenger;
      mockWindowManager((call) async {
        if (call.method == 'setBounds') sent = call.arguments as Map;
        if (call.method != 'getBounds') return null;
        return {
          'x': at.dx / ratio,
          'y': at.dy / ratio,
          'width': ShellMode.desktopSimple.frame.width,
          'height': ShellMode.desktopSimple.frame.height,
        };
      });
      messenger.setMockMethodCallHandler(deviceChannel, (_) async {
        if (workAreaFails) throw PlatformException(code: 'unavailable');
        return workArea;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(deviceChannel, null),
      );

      await resizeToShell(ShellMode.desktopAdvanced);

      expect(sent, contains('width'));
      final x = sent!['x'] as double?;
      if (x == null) return null;
      return Offset(
        (x * ratio).truncateToDouble(),
        ((sent!['y'] as double) * ratio).truncateToDouble(),
      );
    }

    // The advanced frame is 3540 physical pixels wide, 3558 with the resize
    // border and the whole-logical minimum; 8 may hang past either side.
    test('moving it no further than it overflows', () async {
      expect(
        await moved(at: const Offset(1000, 55), workArea: [0, 0, 4000, 3000]),
        const Offset(450, 55),
      );
    });

    test('leaving one that fits where it is', () async {
      expect(
        await moved(at: const Offset(100, 40), workArea: [0, 0, 4000, 3000]),
        isNull,
      );
    });

    test('clear of a taskbar on a screen left of the primary', () async {
      expect(
        await moved(
          at: const Offset(-4500, -20),
          workArea: [-3900, 0, 0, 3000],
        ),
        const Offset(-3908, 0),
      );
    });

    test('keeping the axis the screen cannot hold', () async {
      expect(
        await moved(at: const Offset(300, -30), workArea: [0, 0, 3000, 3000]),
        const Offset(300, 0),
      );
    });

    test('sizing it where it stands when the screen is unknown', () async {
      expect(
        await moved(
          at: const Offset(900, 900),
          workArea: null,
          workAreaFails: true,
        ),
        isNull,
      );
    });

    test('leaving a maximised or minimised one alone', () async {
      expect(await moved(at: const Offset(900, 900), workArea: null), isNull);
    });
  });
}
