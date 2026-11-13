// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/desktop_window.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';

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
  group('the window close guard', () {
    test('destroys the window only after the clean-up finished', () async {
      final events = <String>[];
      final cleanUp = Completer<void>();
      final guard = WindowCloseGuard(
        beforeClose: () async {
          events.add('clean-up starts');
          await cleanUp.future;
          events.add('clean-up ends');
        },
        destroy: () async => events.add('destroy'),
        timeout: const Duration(seconds: 5),
      );

      final closing = guard.onWindowClose();
      await Future<void>.delayed(Duration.zero);
      expect(events, ['clean-up starts']);

      cleanUp.complete();
      await closing;
      expect(events, ['clean-up starts', 'clean-up ends', 'destroy']);
    });

    test('destroys the window when the clean-up fails or hangs', () async {
      var destroyed = 0;
      await WindowCloseGuard(
        beforeClose: () async => throw StateError('boom'),
        destroy: () async => destroyed++,
        timeout: const Duration(seconds: 5),
      ).onWindowClose();
      await WindowCloseGuard(
        beforeClose: () => Completer<void>().future,
        destroy: () async => destroyed++,
        timeout: const Duration(milliseconds: 10),
      ).onWindowClose();

      expect(destroyed, 2);
    });

    test(
      'a second close while the first is cleaning up does nothing',
      () async {
        var cleanUps = 0;
        var destroyed = 0;
        final guard = WindowCloseGuard(
          beforeClose: () async => cleanUps++,
          destroy: () async => destroyed++,
          timeout: const Duration(seconds: 5),
        );

        await Future.wait([guard.onWindowClose(), guard.onWindowClose()]);

        expect((cleanUps, destroyed), (1, 1));
      },
    );
  });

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
}
