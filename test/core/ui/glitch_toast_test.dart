// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/window_seen.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/toast_in_front.dart';

import '../../support/panel_host.dart' show pumpPanelHost;
import '../../support/pump_screen.dart';

/// Nothing here sits under a `Scaffold`: the toast reaches its own layer rather
/// than a `ScaffoldMessenger`, so the harness deliberately withholds one.
Widget _trigger({
  GlitchToastType type = GlitchToastType.success,
  String? title,
  String? message = 'Server not selected',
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
                message: message == null ? null : '$message $index',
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

/// A control filling the desktop toast's row, including the part under the card.
Widget _controlInToastRow({required VoidCallback onTap}) => Builder(
  builder: (context) {
    final metrics = context.tokens.metrics;
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: metrics.windowHeader + metrics.spacingMd,
          height: metrics.toast,
          child: TextButton(
            key: const Key('toast-row'),
            // The theme's minimum tap target would reach outside the row.
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.zero,
            ),
            onPressed: onTap,
            child: const SizedBox.expand(),
          ),
        ),
        _trigger(),
      ],
    );
  },
);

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

final _action = find.byWidgetPredicate(
  (widget) => widget is GlitchButton && !widget.dismisses,
);

final _dismiss = find.byWidgetPredicate(
  (widget) => widget is GlitchButton && widget.dismisses,
);

const _longRussian =
    'Правило маршрутизации сохранено, подключение нужно перезапустить, чтобы '
    'оно вступило в силу';

const _longGerman =
    'Die Routing-Regel wurde gespeichert, die Verbindung muss neu aufgebaut '
    'werden, damit sie wirksam wird';

/// The lines a text was laid out in, as the toast counts them.
int _lines(WidgetTester tester, String text) => GlitchToast.laidOutLines(
  tester.renderObject<RenderParagraph>(
    find.textContaining(text.substring(0, 12)),
  ),
);

/// One line of the toast's text: its label role's size and leading.
double _lineHeight(WidgetTester tester, String text) {
  final style =
      tester.widget<Text>(find.textContaining(text.substring(0, 12))).style!;
  return style.fontSize! * style.height!;
}

/// What a wrapped toast adds to its text's height: the padding above and below
/// and the 2 px frame.
double _verticalChrome(WidgetTester tester) {
  final metrics = tester.element(find.byType(GlitchToast)).tokens.metrics;
  return 2 * metrics.spacingXs + 2 * metrics.scale;
}

final _longMessage =
    'A long message that has to be read in full, because it says which '
        'engine carries which protocols and why the group cannot be built, and it '
        'goes on for a good while longer than the six lines a toast may take, '
        'repeating itself so that nothing of it fits: ' *
    2;

const _threeLineMessage =
    'The engine you chose does not carry the protocols of this group, which '
    'engine would';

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
    testWidgets('a short toast with no action is ${height.toInt()} tall on '
        '${mode.name}', (tester) async {
      await pumpScreen(tester, _trigger(message: 'Server removed'), mode: mode);
      await _tapTrigger(tester);

      final size = tester.getSize(find.byType(GlitchToast));
      expect(size.height, height);
      expect(
        size.width,
        mode == ShellMode.mobile ? 390 - 32 : GlitchToast.minWidth,
      );
    });
  }

  testWidgets('a short English title on the desktop keeps one line of 40', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(message: 'Rule removed', actionLabel: 'Undo', onAction: () {}),
      mode: ShellMode.desktopSimple,
    );
    await _tapTrigger(tester);

    expect(tester.getSize(find.byType(GlitchToast)).height, 40);
    expect(_lines(tester, 'Rule removed 0'), 1);
  });

  for (final (language, title) in [
    ('Russian', _longRussian),
    ('German', _longGerman),
  ]) {
    for (final (mode, cap) in [
      (ShellMode.desktopSimple, GlitchToast.desktopMaxWidth),
      (ShellMode.television, GlitchToast.televisionMaxWidth),
    ]) {
      testWidgets('a long $language title wraps and is not cut on '
          '${mode.name}', (tester) async {
        await pumpScreen(
          tester,
          _trigger(message: null, title: title),
          mode: mode,
        );
        await _tapTrigger(tester);

        final paragraph = tester.renderObject<RenderParagraph>(
          find.textContaining(title.substring(0, 12)),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
        final scale = mode.scaleFor(1);
        final lines = _lines(tester, title);
        expect(lines, inInclusiveRange(2, GlitchToast.maxLines));

        final size = tester.getSize(find.byType(GlitchToast));
        expect(size.width, cap * scale);
        expect(
          size.height,
          closeTo(
            _lineHeight(tester, title) * lines + _verticalChrome(tester),
            0.01,
          ),
        );
      });
    }
  }

  testWidgets('a title past six lines ends in an ellipsis on the desktop', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(message: null, title: _longMessage * 3),
      mode: ShellMode.desktopSimple,
    );
    await _tapTrigger(tester);

    final paragraph = tester.renderObject<RenderParagraph>(
      find.textContaining('A long message'),
    );
    expect(paragraph.didExceedMaxLines, isTrue);
    expect(
      tester.getSize(find.byType(GlitchToast)).height,
      closeTo(
        _lineHeight(tester, 'A long message') * 6 + _verticalChrome(tester),
        0.01,
      ),
    );
  });

  testWidgets('the action and the × stand on the centre of a wrapped text', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(
        message: null,
        title: _longRussian,
        actionLabel: 'Отменить',
        onAction: () {},
      ),
      mode: ShellMode.desktopSimple,
    );
    await _tapTrigger(tester);

    final toast = tester.getRect(find.byType(GlitchToast));
    expect(tester.getCenter(_action).dy, closeTo(toast.center.dy, 1));
    expect(tester.getCenter(_dismiss).dy, closeTo(toast.center.dy, 1));
  });

  for (final (mode, wraps) in [
    (ShellMode.desktopSimple, true),
    (ShellMode.television, true),
    (ShellMode.mobile, false),
  ]) {
    testWidgets(
      'a wrapped toast stays ${wraps ? '2 s longer a line' : 'as long'} on '
      '${mode.name}',
      (tester) async {
        await pumpScreen(
          tester,
          _trigger(message: null, title: _longRussian),
          mode: mode,
          tickersEnabled: true,
        );
        await _tapTrigger(tester);
        // The countdown restarts after the first frame, which starts its clock.
        await tester.pump(const Duration(milliseconds: 16));
        final lines = _lines(tester, _longRussian);
        expect(lines, greaterThan(1));

        final shown =
            wraps
                ? GlitchToast.duration + GlitchToast.lineDuration * (lines - 1)
                : GlitchToast.duration;
        await tester.pump(shown - const Duration(milliseconds: 500));
        expect(find.byType(GlitchToast), findsOneWidget);

        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(find.byType(GlitchToast), findsNothing);
      },
    );
  }

  testWidgets('a wrapped toast with an action adds the lines to its 5 s', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(
        message: null,
        title: _longRussian,
        actionLabel: 'Отменить',
        onAction: () {},
      ),
      mode: ShellMode.desktopSimple,
      tickersEnabled: true,
    );
    await _tapTrigger(tester);
    await tester.pump(const Duration(milliseconds: 16));
    final lines = _lines(tester, _longRussian);

    final shown =
        GlitchToast.actionDuration + GlitchToast.lineDuration * (lines - 1);
    await tester.pump(shown - const Duration(milliseconds: 500));
    expect(find.byType(GlitchToast), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(GlitchToast), findsNothing);
  });

  testWidgets('on the phone an action puts the toast at 86 under a short '
      'text', (tester) async {
    await pumpScreen(
      tester,
      _trigger(message: 'Server removed', actionLabel: 'Undo', onAction: () {}),
    );
    await _tapTrigger(tester);

    expect(tester.getSize(find.byType(GlitchToast)).height, 86);
    final text = tester.getRect(find.text('Server removed 0'));
    final action = tester.getRect(_action);
    expect(action.top, greaterThanOrEqualTo(text.bottom));
    expect(action.left, tester.getRect(find.text('Server removed 0')).left);
  });

  testWidgets('on the phone the text wraps in full up to six lines, then ends '
      'in an ellipsis', (tester) async {
    await pumpScreen(tester, _trigger(message: _longMessage));
    await _tapTrigger(tester);

    // Six lines of 20 between the 12 paddings, and the ring.
    expect(tester.getSize(find.byType(GlitchToast)).height, 146);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.textContaining('A long message'),
    );
    expect(paragraph.didExceedMaxLines, isTrue);
  });

  testWidgets('on the phone a long message and an action take 186', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _trigger(message: _longMessage, actionLabel: 'Undo', onAction: () {}),
    );
    await _tapTrigger(tester);

    expect(tester.getSize(find.byType(GlitchToast)).height, 186);
  });

  testWidgets('a message of a few lines is not cut', (tester) async {
    await pumpScreen(tester, _trigger(message: _threeLineMessage));
    await _tapTrigger(tester);

    final paragraph = tester.renderObject<RenderParagraph>(
      find.textContaining('which engine'),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    // Three lines of 20 between the 12 paddings, and the ring.
    expect(tester.getSize(find.byType(GlitchToast)).height, 86);
  });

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

    expect(tester.getSize(_dismiss).width, 32);
    expect(
      tester.getSize(
        find.descendant(of: _dismiss, matching: find.byType(AnimatedContainer)),
      ),
      const Size.square(24),
    );
    final icon = tester.widget<Icon>(
      find.descendant(of: _dismiss, matching: find.byType(Icon)),
    );
    expect(icon.size, GlitchTokens.of(ThemeVariant.dark).metrics.iconXs);
  });

  testWidgets('dismissing removes the toast from the overlay', (tester) async {
    await pumpScreen(tester, _trigger());
    await _tapTrigger(tester);

    await tester.tap(_dismiss);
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

    expect(find.byType(GlitchToast), findsOneWidget);
    expect(
      find.byType(GlitchToastBehind),
      findsNWidgets(GlitchToast.stackDepth - 1),
    );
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

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets(
      'a toast keeps its full time with animations disabled on $mode',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await pumpScreen(
          tester,
          _trigger(message: 'Saved'),
          mode: mode,
          tickersEnabled: true,
        );
        await _tapTrigger(tester);
        // The countdown restarts after the first frame, which starts its clock.
        await tester.pump(const Duration(milliseconds: 16));

        await tester.pump(GlitchToast.duration - const Duration(seconds: 1));
        expect(find.byType(GlitchToast), findsOneWidget);

        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
        expect(find.byType(GlitchToast), findsNothing);
      },
    );
  }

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

    final newest = tester.getRect(find.byType(GlitchToast));
    final oldest = tester.getRect(find.byType(GlitchToastBehind).first);
    final middle = tester.getRect(find.byType(GlitchToastBehind).last);

    expect(newest.top, greaterThanOrEqualTo(0));
    expect(middle.bottom - newest.bottom, GlitchToast.stackPeek);
    expect(oldest.bottom - newest.bottom, 2 * GlitchToast.stackPeek);
    expect(oldest.bottom, lessThan(ShellMode.mobile.frame.height));
  });

  testWidgets('the toasts behind a tall one are cut to its height', (
    tester,
  ) async {
    await pumpScreen(tester, _trigger(message: _longMessage, count: 3));
    await _tapTrigger(tester);

    final front = tester.getSize(find.byType(GlitchToast));
    final behind = tester.getSize(find.byType(GlitchToastBehind).first);

    expect(behind.height, front.height);
    expect(find.textContaining('A long message'), findsOneWidget);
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

    final close = _dismiss;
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

  testWidgets('the action is an F1 secondary compact after the text on the '
      'desktop', (tester) async {
    await pumpScreen(
      tester,
      _trigger(title: 'Rule removed', message: null, actionLabel: 'Undo'),
      mode: ShellMode.desktopSimple,
    );
    await _tapTrigger(tester);

    final button = tester.widget<GlitchButton>(_action);
    expect(button.type, GlitchButtonType.secondary);
    expect(button.size, GlitchButtonSize.compact);
    expect(
      tester.getTopLeft(_action).dx,
      greaterThan(tester.getBottomRight(find.text('Rule removed')).dx),
    );
    expect(
      tester.getCenter(_action).dy,
      tester.getCenter(find.text('Rule removed')).dy,
    );
    expect(
      tester.getTopLeft(_dismiss).dx,
      greaterThan(tester.getBottomRight(_action).dx),
    );
  });

  testWidgets('the phone puts the × on the first line and the action under '
      'the text', (tester) async {
    await pumpScreen(
      tester,
      _trigger(message: 'Short', actionLabel: 'Undo', onAction: () {}),
    );
    await _tapTrigger(tester);

    final toast = tester.getRect(find.byType(GlitchToast));
    final dismiss = tester.getRect(_dismiss);
    final text = tester.getRect(find.text('Short 0'));
    // Only the end padding and the ring lie between the × and the edge.
    expect(toast.right - dismiss.right, lessThanOrEqualTo(8));
    expect(dismiss.center.dy, closeTo(text.center.dy, 1));
    expect(text.right, lessThan(dismiss.left));
    expect(tester.getRect(_action).top, greaterThanOrEqualTo(text.bottom));
  });

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    if (mode == ShellMode.desktopSimple) {
      testWidgets('the desktop puts the action and the × at the right edge', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          _trigger(message: 'Short', actionLabel: 'Undo', onAction: () {}),
          mode: mode,
        );
        await _tapTrigger(tester);

        final toast = tester.getRect(find.byType(GlitchToast));
        final dismiss = tester.getRect(_dismiss);
        expect(toast.right - dismiss.right, lessThanOrEqualTo(8));
        expect(tester.getRect(_action).right, lessThan(dismiss.left));
        expect(
          tester.getRect(find.text('Short 0')).right,
          lessThan(tester.getRect(_action).left),
        );
      });
    }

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

  // The stripe is the only thing separating one type from another, and the
  // accents it uses coincide with the brand colours in dark. Light is where a
  // `brand-*` slipped in by mistake would show.
  for (final variant in goldenVariants.entries) {
    final colors = GlitchColors.of(variant.value);
    final accents = <GlitchToastType, Color>{
      GlitchToastType.success: colors.accentGreenFg,
      GlitchToastType.info: colors.accentBlueFg,
      GlitchToastType.warning: colors.warningMark,
      GlitchToastType.error: colors.dangerFg,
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

  double progress(WidgetTester tester) =>
      tester.widget<GlitchToast>(find.byType(GlitchToast)).progress;

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(GlitchToast)));

  group('the timer runs only while the window is in front', () {
    void desktop(String name, Future<void> Function(WidgetTester) body) =>
        testWidgets(name, (tester) async {
          await body(tester);
          await tester.pumpWidget(const SizedBox());
        }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    desktop('a toast raised behind another window waits, then runs', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        _trigger(message: 'Waiting', duration: const Duration(seconds: 1)),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.text('show')),
      );
      container.read(windowInFrontProvider.notifier).onWindowEvent('blur');
      await tester.pump();

      await _tapTrigger(tester);
      await tester.pump(const Duration(seconds: 2));

      expect(find.byType(GlitchToast), findsOneWidget);
      expect(progress(tester), 1);

      container.read(windowInFrontProvider.notifier).onWindowEvent('focus');
      await tester.pump();
      expect(find.byType(GlitchToast), findsOneWidget);
      expect(progress(tester), closeTo(1, 0.05));

      await tester.pump(const Duration(milliseconds: 900));
      expect(find.byType(GlitchToast), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
      expect(find.byType(GlitchToast), findsNothing);
    });

    desktop('a toast in front pauses while the window is behind another '
        'and finishes after it returns', (tester) async {
      await pumpScreen(
        tester,
        _trigger(message: 'Waiting', duration: const Duration(seconds: 1)),
      );
      await _tapTrigger(tester);
      await tester.pump(const Duration(milliseconds: 400));
      final mid = progress(tester);
      expect(mid, lessThan(1));

      final container = containerOf(tester);
      container.read(windowInFrontProvider.notifier).onWindowEvent('blur');
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.byType(GlitchToast), findsOneWidget);
      expect(progress(tester), closeTo(mid, 0.02));

      container.read(windowInFrontProvider.notifier).onWindowEvent('focus');
      await tester.pump();
      expect(find.byType(GlitchToast), findsOneWidget);
      expect(progress(tester), closeTo(mid, 0.05));

      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      expect(find.byType(GlitchToast), findsNothing);
    });

    desktop('a minimised window holds the timer until the window is back', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        _trigger(message: 'Waiting', duration: const Duration(seconds: 1)),
      );
      await _tapTrigger(tester);
      await tester.pump(const Duration(milliseconds: 400));
      final mid = progress(tester);

      final container = containerOf(tester);
      container.read(windowSeenProvider.notifier).onWindowEvent('minimize');
      expect(container.read(windowInFrontProvider), isFalse);
      expect(progress(tester), closeTo(mid, 0.02));

      await tester.pump(const Duration(seconds: 2));

      expect(find.byType(GlitchToast), findsOneWidget);
      expect(progress(tester), closeTo(mid, 0.02));

      container.read(windowSeenProvider.notifier).onWindowEvent('restore');
      await tester.pump();
      expect(find.byType(GlitchToast), findsOneWidget);
      expect(progress(tester), closeTo(mid, 0.05));

      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      expect(find.byType(GlitchToast), findsNothing);
    });

    desktop('a hidden window holds the timer until the window is back', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        _trigger(message: 'Waiting', duration: const Duration(seconds: 1)),
      );
      await _tapTrigger(tester);
      await tester.pump(const Duration(milliseconds: 400));
      final mid = progress(tester);

      final container = containerOf(tester);
      container.read(windowSeenProvider.notifier).onWindowEvent('hide');
      expect(container.read(windowInFrontProvider), isFalse);
      expect(progress(tester), closeTo(mid, 0.02));

      await tester.pump(const Duration(seconds: 2));

      expect(find.byType(GlitchToast), findsOneWidget);
      expect(progress(tester), closeTo(mid, 0.02));

      container.read(windowSeenProvider.notifier).onWindowEvent('show');
      await tester.pump();
      expect(find.byType(GlitchToast), findsOneWidget);
      expect(progress(tester), closeTo(mid, 0.05));

      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      expect(find.byType(GlitchToast), findsNothing);
    });

    desktop(
      'a wrapped toast brought back in front keeps the time its lines have left',
      (tester) async {
        await pumpScreen(
          tester,
          _trigger(message: null, title: _longRussian),
          mode: ShellMode.desktopSimple,
        );
        await _tapTrigger(tester);
        await tester.pump();
        final lines = _lines(tester, _longRussian);
        expect(lines, greaterThan(1));
        final full = GlitchToast.timeout(staysLonger: false, lines: lines);
        final oneLine = GlitchToast.timeout(staysLonger: false, lines: 1);

        await tester.pump(const Duration(milliseconds: 1500));
        final mid = progress(tester);
        expect(mid, closeTo(1 - 1500 / full.inMilliseconds, 0.05));

        GlitchToastMessenger.maybeOf(
          tester.element(find.byType(GlitchToast)),
        )!.show(
          type: GlitchToastType.warning,
          message: 'Newer',
          duration: const Duration(seconds: 30),
        );
        await tester.pump();
        await tester.tap(_dismiss);
        await tester.pump();
        await tester.pump();

        expect(
          find.textContaining(_longRussian.substring(0, 12)),
          findsOneWidget,
        );
        final resumed = progress(tester);
        expect(resumed, closeTo(mid, 0.08));

        final oneLineLeft = Duration(
          microseconds: (oneLine.inMicroseconds * resumed).round(),
        );
        await tester.pump(oneLineLeft);
        expect(
          find.textContaining(_longRussian.substring(0, 12)),
          findsOneWidget,
        );
        expect(
          progress(tester),
          closeTo(
            resumed - oneLineLeft.inMicroseconds / full.inMicroseconds,
            0.08,
          ),
        );
      },
    );

    testWidgets('on a phone the timer waits until the app is resumed', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await pumpScreen(
          tester,
          _trigger(message: 'Waiting', duration: const Duration(seconds: 1)),
          mode: ShellMode.mobile,
        );
        await _tapTrigger(tester);
        await tester.pump(const Duration(milliseconds: 400));
        final mid = progress(tester);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));

        expect(find.byType(GlitchToast), findsOneWidget);
        expect(progress(tester), closeTo(mid, 0.02));

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        expect(find.byType(GlitchToast), findsOneWidget);
        expect(progress(tester), closeTo(mid, 0.05));

        await tester.pump(const Duration(milliseconds: 800));
        await tester.pump();
        expect(find.byType(GlitchToast), findsNothing);
        await tester.pumpWidget(const SizedBox());
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('on a phone a gap with no frame does not spend the toast', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await pumpScreen(
          tester,
          _trigger(message: 'Waiting', duration: const Duration(seconds: 1)),
          mode: ShellMode.mobile,
        );
        await _tapTrigger(tester);
        await tester.pump(const Duration(milliseconds: 400));
        final mid = progress(tester);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.binding.delayed(const Duration(seconds: 2));
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();

        expect(find.byType(GlitchToast), findsOneWidget);
        expect(progress(tester), closeTo(mid, 0.05));
        await tester.pumpWidget(const SizedBox());
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    desktop('a toast behind a newer one keeps the time it already spent', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        _trigger(message: 'Waiting', duration: const Duration(seconds: 1)),
      );
      await _tapTrigger(tester);
      await tester.pump(const Duration(milliseconds: 400));
      final mid = progress(tester);
      expect(mid, lessThan(0.9));

      final container = containerOf(tester);
      container.read(windowInFrontProvider.notifier).onWindowEvent('blur');
      GlitchToastMessenger.maybeOf(
        tester.element(find.byType(GlitchToast)),
      )!.show(
        type: GlitchToastType.warning,
        message: 'Newer',
        duration: const Duration(seconds: 1),
      );
      await tester.binding.delayed(const Duration(seconds: 2));
      await tester.pump();

      await tester.tap(_dismiss);
      await tester.pump();

      expect(find.text('Waiting 0'), findsOneWidget);
      expect(progress(tester), closeTo(mid, 0.05));
    });
  });

  testWidgets('a listener sees a replaced in-front listenable', (tester) async {
    final first = ValueNotifier<bool>(true);
    final second = ValueNotifier<bool>(false);
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final seen = <ValueListenable<bool>>[];

    await tester.pumpWidget(
      ToastInFront(inFront: first, child: _FrontProbe(onFront: seen.add)),
    );
    expect(seen, [first]);

    await tester.pumpWidget(
      ToastInFront(inFront: second, child: _FrontProbe(onFront: seen.add)),
    );
    expect(seen, [first, second]);
  });

  testWidgets('on the desktop a toast stands under the window header', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await pumpScreen(tester, _trigger(), mode: ShellMode.desktopSimple);
      await _tapTrigger(tester);

      final metrics = tester.element(find.byType(GlitchToast)).tokens.metrics;
      expect(
        tester.getTopLeft(find.byType(GlitchToast)).dy,
        metrics.windowHeader + metrics.spacingMd,
      );
      await tester.pumpWidget(const SizedBox());
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  // A golden shows the card over its row and cannot tell which widget a tap
  // beside the card reaches.
  testWidgets(
    'a tap beside the desktop toast reaches the control under it and a tap '
    'on the card does not',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      var taps = 0;
      try {
        await pumpScreen(
          tester,
          _controlInToastRow(onTap: () => taps++),
          mode: ShellMode.desktopSimple,
        );
        await _tapTrigger(tester);

        final card = tester.getRect(find.byType(GlitchToast));
        final row = tester.getRect(find.byKey(const Key('toast-row')));
        final beside = Offset(card.left / 2, card.center.dy);
        expect(row.contains(beside), isTrue);
        expect(card.contains(beside), isFalse);
        expect(row.contains(card.center), isTrue);

        await tester.tapAt(beside);
        await tester.pump();
        expect(taps, 1);

        await tester.tapAt(card.center);
        await tester.pump();
        expect(taps, 1);

        await tester.pumpWidget(const SizedBox());
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}

class _FrontProbe extends StatefulWidget {
  const _FrontProbe({required this.onFront});

  final void Function(ValueListenable<bool> front) onFront;

  @override
  State<_FrontProbe> createState() => _FrontProbeState();
}

class _FrontProbeState extends State<_FrontProbe> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.onFront(ToastInFront.listenableOf(context));
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
