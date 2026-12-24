// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/layout/tv_layout.dart';
import 'package:glitch/core/ui/tv_focus.dart';
import 'package:glitch/core/ui/tv_screen.dart';
import 'package:glitch/core/ui/tv_settings_rows.dart';

import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

// K32: a screen opened from a page keeps a band whose way back and actions the
// D-pad walks with ← and →, and ↓ from any of them enters the content.

const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;

Widget _stop(String label) => Focus(
  focusNode: FocusNode(debugLabel: label),
  child: const SizedBox(width: 40, height: 40),
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('right and left walk the way back and the actions', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      TvScreen(
        backLabel: 'Settings',
        title: 'Screen',
        actions: [_stop('action one'), _stop('action two')],
        child: _stop('content'),
      ),
      mode: ShellMode.television,
    );
    await tester.pump();
    await tester.pump();
    expect(focusedSpot(), 'content');

    await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
    expect(focusedSpot(), tvScreenBackLabel);

    await pressKeys(tester, [_right]);
    expect(focusedSpot(), 'action one');
    await pressKeys(tester, [_right]);
    expect(focusedSpot(), 'action two');
    await pressKeys(tester, [_right]);
    expect(focusedSpot(), 'action two', reason: 'the last stops the walk');

    await pressKeys(tester, [_left, _left]);
    expect(focusedSpot(), tvScreenBackLabel);
    await pressKeys(tester, [_left]);
    expect(focusedSpot(), tvScreenBackLabel);

    await pressKeys(tester, [_right, _down]);
    expect(focusedSpot(), 'content');
  });

  testWidgets('a pair side by side is one stop of the column', (tester) async {
    Widget stop(String label) => TvFocusBox(
      label: label,
      radius: 8,
      enabled: true,
      builder: (context, focused) => const SizedBox(width: 80, height: 40),
    );
    await pumpScreen(
      tester,
      TvScreen(
        backLabel: 'Settings',
        title: 'Example',
        child: Column(
          children: [
            stop('above'),
            TvSideways(
              child: Row(children: [stop('second answer'), stop('answer')]),
            ),
            stop('below'),
          ],
        ),
      ),
      mode: ShellMode.television,
    );
    await tester.pump();
    await tester.pump();
    expect(focusedSpot(), 'above');

    await pressKeys(tester, [_down]);
    expect(focusedSpot(), 'answer');
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), 'below');
    await pressKeys(tester, [LogicalKeyboardKey.arrowUp, _left]);
    expect(focusedSpot(), 'second answer');
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), 'below');
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowUp,
      _left,
      LogicalKeyboardKey.arrowUp,
    ]);
    expect(focusedSpot(), 'above');
  });

  // K32's band: a title too long for one line wraps to a second inside the
  // band, which keeps its height; only the second line ends in an ellipsis.
  testWidgets('a long title wraps to two lines and the band stays 56', (
    tester,
  ) async {
    Future<(Size, Offset, TextPainter)> measure(String title) async {
      await pumpScreen(
        tester,
        TvScreen(
          backLabel: 'Settings',
          title: title,
          child: Container(key: const Key('content'), height: 40),
        ),
        mode: ShellMode.television,
      );
      await tester.pump();
      final text = tester.widget<Text>(find.text(title));
      final size = tester.getSize(find.text(title));
      final painter = TextPainter(
        text: TextSpan(text: title, style: text.style),
        maxLines: 2,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);
      return (
        size,
        tester.getTopLeft(find.byKey(const Key('content'))),
        painter,
      );
    }

    final (shortSize, shortContent, _) = await measure('Routes');
    final (longSize, longContent, painter) = await measure(
      'A provider name long enough that it cannot stay on a single line of '
      'the band, nor on two of them once it runs on far enough',
    );

    final scale = shortSize.height / 28;
    expect(shortSize.height, 28 * scale, reason: 'display is 28 a line');
    expect(
      longSize.height,
      TvLayout.band * scale,
      reason: 'two lines of display fill the band exactly',
    );
    expect(longContent, shortContent, reason: 'the band does not grow');
    expect(painter.computeLineMetrics(), hasLength(2));
    expect(painter.didExceedMaxLines, isTrue);
  });
}
