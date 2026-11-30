// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/tv_focus.dart';

import '../../support/pump_screen.dart';

KeyEvent _down(LogicalKeyboardKey key) => KeyDownEvent(
  logicalKey: key,
  physicalKey: PhysicalKeyboardKey.abort,
  timeStamp: Duration.zero,
);

void main() {
  test('the four arrows are directions, a held one included', () {
    expect(tvDirectionOf(_down(LogicalKeyboardKey.arrowUp)), TvDirection.up);
    expect(
      tvDirectionOf(_down(LogicalKeyboardKey.arrowLeft)),
      TvDirection.left,
    );
    expect(
      tvDirectionOf(
        KeyRepeatEvent(
          logicalKey: LogicalKeyboardKey.arrowRight,
          physicalKey: PhysicalKeyboardKey.abort,
          timeStamp: Duration.zero,
        ),
      ),
      TvDirection.right,
    );
    expect(tvDirectionOf(_down(LogicalKeyboardKey.enter)), isNull);
    expect(
      tvDirectionOf(
        KeyUpEvent(
          logicalKey: LogicalKeyboardKey.arrowDown,
          physicalKey: PhysicalKeyboardKey.abort,
          timeStamp: Duration.zero,
        ),
      ),
      isNull,
    );
  });

  test('OK is the remote\'s select, enter and the pad\'s A, going down', () {
    expect(isTvSelect(_down(LogicalKeyboardKey.select)), isTrue);
    expect(isTvSelect(_down(LogicalKeyboardKey.enter)), isTrue);
    expect(isTvSelect(_down(LogicalKeyboardKey.gameButtonA)), isTrue);
    expect(isTvSelect(_down(LogicalKeyboardKey.arrowUp)), isFalse);
  });

  // The ring is a border, which a golden of a screen would also show, but the
  // number is what K32 fixes: 3 thick, 1.25 scaled, 2 clear.
  testWidgets('the ring is as thick as the stage\'s focus width', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpScreen(
      tester,
      Center(
        child: TvFocusFrame(
          node: node,
          ringed: true,
          radius: 12,
          child: const SizedBox(width: 100, height: 60),
        ),
      ),
      mode: ShellMode.television,
    );

    final border =
        tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.border)
            .whereType<Border>()
            .first;
    expect(border.top.width, 3.75);

    final ring = tester.getRect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).border != null,
      ),
    );
    // 100 wide inside, 2.5 clear and 3.75 of ring on each side.
    expect(ring.width, 100 + 2 * (2.5 + 3.75));
  });

  testWidgets('an element that is not ringed draws none', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpScreen(
      tester,
      Center(
        child: TvFocusFrame(
          node: node,
          child: const SizedBox(width: 100, height: 60),
        ),
      ),
      mode: ShellMode.television,
    );

    expect(
      tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .where(
            (box) =>
                box.decoration is BoxDecoration &&
                (box.decoration as BoxDecoration).border != null,
          ),
      isEmpty,
    );
  });

  group('a long OK', () {
    late TvLongPress press;
    var shorts = 0;
    var longs = 0;

    Future<void> pumpElement(WidgetTester tester) async {
      press = TvLongPress();
      shorts = 0;
      longs = 0;
      addTearDown(press.cancel);
      await tester.pumpWidget(
        Focus(
          autofocus: true,
          onKeyEvent:
              (_, event) => press.handle(
                event,
                onShort: () => shorts++,
                onLong: () => longs++,
              ),
          child: const SizedBox(),
        ),
      );
    }

    testWidgets('a release before the timeout is a short OK', (tester) async {
      await pumpElement(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      expect(shorts, 0, reason: 'a short OK acts on the release');
      await tester.pump(kLongPressTimeout ~/ 2);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);

      expect((shorts, longs), (1, 0));
    });

    testWidgets('held past the timeout it fires once, and its release does '
        'nothing', (tester) async {
      await pumpElement(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 1));
      expect((shorts, longs), (0, 1));
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
      await tester.pump(kLongPressTimeout * 2);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);

      expect((shorts, longs), (0, 1));
    });

    testWidgets('a release of an OK pressed before the focus came chooses '
        'nothing', (tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await pumpElement(tester);

      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

      expect((shorts, longs), (0, 0));
    });

    testWidgets('an element with no long action chooses on the release however '
        'long OK was held, and takes no Menu key', (tester) async {
      final press = TvLongPress();
      addTearDown(press.cancel);
      var shorts = 0;
      await tester.pumpWidget(
        Focus(
          autofocus: true,
          onKeyEvent:
              (_, event) => press.handle(event, onShort: () => shorts++),
          child: const SizedBox(),
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(kLongPressTimeout * 2);
      expect(shorts, 0);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      expect(shorts, 1);

      expect(
        press.handle(_down(tvMenuKey), onShort: () {}),
        KeyEventResult.ignored,
      );
    });

    testWidgets('the Menu key opens at once, and the next short OK still '
        'chooses', (tester) async {
      await pumpElement(tester);

      await tester.sendKeyEvent(tvMenuKey);
      expect((shorts, longs), (0, 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.select);

      expect((shorts, longs), (1, 1));
    });

    testWidgets('any other key is not taken', (tester) async {
      await pumpElement(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);

      expect((shorts, longs), (0, 0));
      expect(
        press.handle(
          _down(LogicalKeyboardKey.arrowDown),
          onShort: () {},
          onLong: () {},
        ),
        KeyEventResult.ignored,
      );
    });
  });

  group('tvScrollOnArrows', () {
    Future<ScrollController> pumpBlock(
      WidgetTester tester, {
      required bool disableAnimations,
    }) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder:
                  (context) => Focus(
                    autofocus: true,
                    onKeyEvent:
                        (_, event) => tvScrollOnArrows(context, scroll, event),
                    child: SingleChildScrollView(
                      controller: scroll,
                      child: const SizedBox(height: 3000, width: 100),
                    ),
                  ),
            ),
          ),
        ),
      );
      return scroll;
    }

    testWidgets('with animations off, down jumps to the next half viewport', (
      tester,
    ) async {
      final scroll = await pumpBlock(tester, disableAnimations: true);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);

      expect(tester.takeException(), isNull);
      expect(scroll.offset, scroll.position.viewportDimension / 2);
    });

    testWidgets('with animations on, down scrolls there over time', (
      tester,
    ) async {
      final scroll = await pumpBlock(tester, disableAnimations: false);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();

      expect(scroll.offset, scroll.position.viewportDimension / 2);
    });
  });
}
