// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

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
}
