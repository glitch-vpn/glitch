// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/dense_remove_button.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';

import '../../support/panel_host.dart' show pumpPanelHost;
import '../../support/pump_screen.dart';

/// Nothing here sits under a `Scaffold`: the toast reaches its own layer rather
/// than a `ScaffoldMessenger`, so the harness deliberately withholds one.
Widget _trigger({
  GlitchToastType type = GlitchToastType.success,
  String? title,
  String? message = 'Server not selected',
  GlitchToastCountdown? countdown,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  int count = 1,
}) => Builder(
  builder:
      (context) => Center(
        child: TextButton(
          onPressed: () {
            final toasts = GlitchToastMessenger.maybeOf(context)!;
            for (var index = 0; index < count; index++) {
              toasts.show(
                type: type,
                title: title,
                message:
                    message == null || countdown != null
                        ? null
                        : '$message $index',
                countdown: countdown,
                actionLabel: actionLabel,
                onAction: onAction,
                duration: duration,
              );
            }
          },
          child: const Text('show'),
        ),
      ),
);

Future<void> _tapTrigger(WidgetTester tester) async {
  await tester.tap(find.text('show'));
  await tester.pump();
}

/// The move that crosses the touch slop is what the recogniser spends on
/// accepting the gesture, so the toast only reliably sees what follows it.
Future<TestGesture> _dragBy(WidgetTester tester, double distance) async {
  final sign = distance.isNegative ? -1.0 : 1.0;
  final gesture = await tester.startGesture(
    tester.getCenter(find.byType(GlitchToast)),
  );
  await gesture.moveBy(
    Offset(kDragSlopDefault * sign, 0),
    timeStamp: const Duration(milliseconds: 100),
  );
  await tester.pump();
  await gesture.moveBy(
    Offset(distance, 0),
    timeStamp: const Duration(milliseconds: 1100),
  );
  await tester.pump();
  return gesture;
}

/// The settle is over a frame after its own duration — an interpolation is
/// done only once the clock is strictly past it.
Future<void> _release(WidgetTester tester, TestGesture gesture) async {
  await gesture.up();
  await tester.pump();
  await tester.pump(GlitchToast.swipeSettle);
  await tester.pump(GlitchToast.swipeSettle);
  await tester.pump();
}

Future<void> _swipe(WidgetTester tester, double distance) async =>
    _release(tester, await _dragBy(tester, distance));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a toast reaches the overlay with no scaffold in the tree', (
    tester,
  ) async {
    await pumpScreen(tester, _trigger());
    expect(find.byType(GlitchToast), findsNothing);

    await _tapTrigger(tester);

    expect(find.byType(GlitchToast), findsOneWidget);
    expect(find.text('Server not selected 0'), findsOneWidget);
  });

  testWidgets('a message is the line and the title under it is not drawn', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(title: 'Configuration added', message: 'Amsterdam 1 added'),
    );
    await _tapTrigger(tester);

    expect(find.text('Configuration added'), findsNothing);
    expect(find.text('Amsterdam 1 added 0'), findsOneWidget);
  });

  for (final (mode, height) in [
    (ShellMode.mobile, 48.0),
    (ShellMode.desktopSimple, 40.0),
  ]) {
    testWidgets('a toast is one line ${height.toInt()} tall on ${mode.name}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        _trigger(
          message:
              'A long server name that would wrap onto a second line '
              'if the toast let it, and it does not',
          actionLabel: 'Undo',
          onAction: () {},
        ),
        mode: mode,
      );
      await _tapTrigger(tester);

      final size = tester.getSize(find.byType(GlitchToast));
      expect(size.height, height);
      expect(
        size.width,
        mode == ShellMode.mobile ? 390 - 32 : GlitchToast.maxWidth,
      );
    });
  }

  testWidgets('the desktop toast hugs a short text from 328', (tester) async {
    await pumpScreen(
      tester,
      _trigger(message: null, title: 'Done'),
      mode: ShellMode.desktopSimple,
    );
    await _tapTrigger(tester);

    expect(
      tester.getSize(find.byType(GlitchToast)).width,
      GlitchToast.minWidth,
    );
  });

  testWidgets('the dismiss is a dense 24 control with a 12 glyph', (
    tester,
  ) async {
    await pumpScreen(tester, _trigger());
    await _tapTrigger(tester);

    expect(tester.getSize(find.byType(DenseRemoveButton)).width, 32);
    final surface = find.descendant(
      of: find.byType(DenseRemoveButton),
      matching: find.byType(GlitchSurface),
    );
    expect(tester.getSize(surface), const Size.square(24));
    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byType(DenseRemoveButton),
        matching: find.byType(Icon),
      ),
    );
    expect(icon.size, GlitchTokens.of(ThemeVariant.dark).metrics.iconXs);
  });

  testWidgets('dismissing removes the toast from the overlay', (tester) async {
    await pumpScreen(tester, _trigger());
    await _tapTrigger(tester);

    await tester.tap(find.byType(DenseRemoveButton));
    await tester.pump();

    expect(find.byType(GlitchToast), findsNothing);
  });

  testWidgets('the countdown dismisses the toast on its own', (tester) async {
    await pumpScreen(tester, _trigger());
    await _tapTrigger(tester);
    expect(find.byType(GlitchToast), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.byType(GlitchToast), findsNothing);
  });

  testWidgets('the stack never shows more than the design draws', (
    tester,
  ) async {
    await pumpScreen(tester, _trigger(count: 5));
    await _tapTrigger(tester);

    expect(find.byType(GlitchToast), findsNWidgets(GlitchToast.stackDepth));
    expect(find.text('Server not selected 4'), findsOneWidget);
    expect(find.text('Server not selected 0'), findsNothing);
  });

  testWidgets('a toast pushed out of the stack does not come back later', (
    tester,
  ) async {
    await pumpScreen(tester, _trigger(count: 5));
    await _tapTrigger(tester);

    for (var toast = 0; toast < GlitchToast.stackDepth; toast++) {
      await tester.pump(
        GlitchToast.duration + const Duration(milliseconds: 500),
      );
    }

    expect(find.byType(GlitchToast), findsNothing);
  });

  testWidgets('a toast behind the newest holds its countdown until it shows', (
    tester,
  ) async {
    await pumpScreen(tester, _trigger(count: 2));
    await _tapTrigger(tester);

    await tester.pump(GlitchToast.duration + const Duration(milliseconds: 500));

    expect(find.byType(GlitchToast), findsOneWidget);
    expect(find.text('Server not selected 0'), findsOneWidget);

    await tester.pump(GlitchToast.duration + const Duration(milliseconds: 500));

    expect(find.byType(GlitchToast), findsNothing);
  });

  testWidgets('a countdown holds its place when a toast lands on top of it', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(
        countdown: (seconds) => 'gone in $seconds',
        duration: const Duration(seconds: 5),
      ),
    );
    await _tapTrigger(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('gone in 3'), findsOneWidget);

    await _tapTrigger(tester);
    await tester.pump();

    expect(find.text('gone in 3'), findsOneWidget);
    expect(find.text('gone in 5'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('gone in 4'), findsOneWidget);
    expect(find.text('gone in 3'), findsOneWidget);
  });

  testWidgets('the toast clears the status bar on compact', (tester) async {
    const statusBar = 44.0;
    tester.view.viewPadding = const FakeViewPadding(top: statusBar);

    await pumpScreen(tester, _trigger());
    await _tapTrigger(tester);

    expect(
      tester.getTopLeft(find.byType(GlitchToast)).dy,
      statusBar + GlitchTokens.of(ThemeVariant.dark).metrics.spacingMd,
    );
  });

  testWidgets('the stack grows down from the newest, not off the top', (
    tester,
  ) async {
    await pumpScreen(tester, _trigger(count: 3));
    await _tapTrigger(tester);

    final newest = tester.getRect(
      find.ancestor(
        of: find.text('Server not selected 2'),
        matching: find.byType(GlitchToast),
      ),
    );
    final oldest = tester.getRect(
      find.ancestor(
        of: find.text('Server not selected 0'),
        matching: find.byType(GlitchToast),
      ),
    );

    expect(newest.top, lessThan(oldest.top));
    expect(newest.top, greaterThanOrEqualTo(0));
    expect(oldest.bottom, lessThan(ShellMode.mobile.frame.height));
  });

  for (final direction in {'right': 1.0, 'left': -1.0}.entries) {
    testWidgets('a swipe ${direction.key} past the threshold dismisses', (
      tester,
    ) async {
      await pumpScreen(tester, _trigger(), tickersEnabled: true);
      await _tapTrigger(tester);

      await _swipe(tester, 240 * direction.value);

      expect(find.byType(GlitchToast), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a swipe short of the threshold springs back', (tester) async {
    await pumpScreen(tester, _trigger(), tickersEnabled: true);
    await _tapTrigger(tester);

    final resting = tester.getCenter(find.byType(GlitchToast));
    final gesture = await _dragBy(tester, 20);
    expect(tester.getCenter(find.byType(GlitchToast)).dx, isNot(resting.dx));

    await _release(tester, gesture);

    expect(find.byType(GlitchToast), findsOneWidget);
    expect(tester.getCenter(find.byType(GlitchToast)), resting);
  });

  testWidgets('two dismissals in one frame remove the toast once', (
    tester,
  ) async {
    await pumpScreen(tester, _trigger());
    await _tapTrigger(tester);
    await tester.pump(const Duration(seconds: 1));

    final close = find.byType(DenseRemoveButton);
    await tester.tap(close, warnIfMissed: false);
    await tester.tap(close, warnIfMissed: false);
    await tester.pump();

    expect(find.byType(GlitchToast), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pump(GlitchToast.duration);
    expect(tester.takeException(), isNull);

    await _tapTrigger(tester);
    expect(find.byType(GlitchToast), findsOneWidget);
  });

  testWidgets('a swipe as the countdown expires removes the toast once', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(duration: const Duration(milliseconds: 300)),
      tickersEnabled: true,
    );
    await _tapTrigger(tester);
    await tester.pump(const Duration(milliseconds: 250));

    await _swipe(tester, 240);

    expect(find.byType(GlitchToast), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);

    await _tapTrigger(tester);
    expect(find.byType(GlitchToast), findsOneWidget);
  });

  testWidgets('the action runs once and takes the toast with it', (
    tester,
  ) async {
    var undone = 0;
    await pumpScreen(
      tester,
      _trigger(
        title: 'Server removed',
        actionLabel: 'Undo',
        onAction: () => undone++,
        duration: const Duration(milliseconds: 300),
      ),
      tickersEnabled: true,
    );
    await _tapTrigger(tester);

    await tester.tap(find.text('Undo'));
    await tester.pump();

    expect(undone, 1);
    expect(find.byType(GlitchToast), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    expect(undone, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the action is an F1 secondary compact after the text', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(title: 'Rule removed', message: null, actionLabel: 'Undo'),
    );
    await _tapTrigger(tester);

    final button = tester.widget<GlitchButton>(find.byType(GlitchButton));
    expect(button.type, GlitchButtonType.secondary);
    expect(button.size, GlitchButtonSize.compact);
    expect(
      tester.getTopLeft(find.byType(GlitchButton)).dx,
      greaterThan(tester.getBottomRight(find.text('Rule removed')).dx),
    );
    expect(
      tester.getCenter(find.byType(GlitchButton)).dy,
      tester.getCenter(find.text('Rule removed')).dy,
    );
    expect(
      tester.getTopLeft(find.byType(DenseRemoveButton)).dx,
      greaterThan(tester.getBottomRight(find.byType(GlitchButton)).dx),
    );
  });

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets('a toast stays above a container opened after it on '
        '${mode.name}', (tester) async {
      var undone = 0;
      await pumpPanelHost(tester, mode: mode);
      final host = tester.element(find.byType(GlitchShell).first);
      GlitchToastMessenger.maybeOf(host)!.show(
        type: GlitchToastType.warning,
        title: 'Applies on next connection',
        actionLabel: 'Reconnect',
        onAction: () => undone++,
      );
      await tester.pump();

      // Pumped by hand: settling would run the toast's own countdown out.
      unawaited(
        showGlitchPanel<void>(
          host,
          mode: mode,
          builder:
              (_) => const GlitchPanelContent(
                title: 'Panel',
                body: SizedBox(height: 600),
              ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Panel'), findsOneWidget);

      await tester.tap(find.text('Reconnect'));
      await tester.pump();

      expect(undone, 1);
    });
  }

  testWidgets('a swiped toast leaves its action unrun', (tester) async {
    var undone = 0;
    await pumpScreen(
      tester,
      _trigger(actionLabel: 'Undo', onAction: () => undone++),
      tickersEnabled: true,
    );
    await _tapTrigger(tester);

    await _swipe(tester, 240);

    expect(find.byType(GlitchToast), findsNothing);
    expect(undone, 0);
  });

  testWidgets('a timed out toast leaves its action unrun', (tester) async {
    var undone = 0;
    await pumpScreen(
      tester,
      _trigger(
        actionLabel: 'Undo',
        onAction: () => undone++,
        duration: const Duration(milliseconds: 300),
      ),
      tickersEnabled: true,
    );
    await _tapTrigger(tester);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.byType(GlitchToast), findsNothing);
    expect(undone, 0);
  });

  testWidgets('a toast carrying an action outlives a plain one', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(actionLabel: 'Undo', onAction: () {}),
      tickersEnabled: true,
    );
    await _tapTrigger(tester);

    await tester.pump(GlitchToast.duration + const Duration(seconds: 1));
    expect(find.byType(GlitchToast), findsOneWidget);

    await tester.pump(GlitchToast.actionDuration);
    await tester.pump();
    expect(find.byType(GlitchToast), findsNothing);
  });

  testWidgets('the countdown message follows the seconds left', (tester) async {
    await pumpScreen(
      tester,
      _trigger(
        title: 'Deleting server',
        countdown: (seconds) => 'gone in $seconds',
        actionLabel: 'Undo',
        onAction: () {},
      ),
      tickersEnabled: true,
    );
    await _tapTrigger(tester);
    // The ticker takes the frame after the toast is built to fix its start
    // time, so the countdown only begins on the one after that.
    await tester.pump();

    expect(find.text('gone in 5'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('gone in 4'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('gone in 1'), findsOneWidget);
  });

  testWidgets('the countdown message is resolved once a second, not a frame', (
    tester,
  ) async {
    var resolved = 0;
    await pumpScreen(
      tester,
      _trigger(
        title: 'Deleting server',
        countdown: (seconds) {
          resolved++;
          return 'gone in $seconds';
        },
        actionLabel: 'Undo',
        onAction: () {},
      ),
      tickersEnabled: true,
    );
    await _tapTrigger(tester);
    await tester.pump();
    resolved = 0;

    for (var frame = 0; frame < 75; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(find.text('gone in 4'), findsOneWidget);
    expect(resolved, 1);
  });

  // The stripe is the only thing separating one type from another, and the
  // accents it uses coincide with the brand colours in dark. Light is where a
  // `brand-*` slipped in by mistake would show.
  for (final variant in goldenVariants.entries) {
    final colors = GlitchColors.of(variant.value);
    final accents = <GlitchToastType, Color>{
      GlitchToastType.success: colors.accentGreen,
      GlitchToastType.warning: colors.accentYellow,
      GlitchToastType.error: colors.danger,
    };

    for (final entry in accents.entries) {
      testWidgets('${entry.key.name} carries its accent in ${variant.key}', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          _trigger(type: entry.key),
          variant: variant.value,
        );
        await _tapTrigger(tester);

        expect(
          find.descendant(
            of: find.byType(GlitchToast),
            matching: find.byWidgetPredicate(
              (widget) => widget is ColoredBox && widget.color == entry.value,
            ),
          ),
          findsOneWidget,
        );
      });
    }
  }
}
