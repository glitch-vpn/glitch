// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_focus_group.dart';

/// Two columns of two controls, side by side. Flutter's reading order reads a
/// row of the screen at a time, so without a group Tab goes across to the other
/// column after each control.
void main() {
  Widget stop(String label, List<String> visited) => Focus(
    onFocusChange: (focused) {
      if (focused) visited.add(label);
    },
    child: SizedBox(width: 80, height: 40, child: Text(label)),
  );

  Future<List<String>> tabAll(
    WidgetTester tester,
    Widget Function(Widget column) wrap,
  ) async {
    final visited = <String>[];
    Widget column(String first, String second) =>
        wrap(Column(children: [stop(first, visited), stop(second, visited)]));

    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [column('a1', 'a2'), column('b1', 'b2')],
        ),
      ),
    );

    for (var press = 0; press < 4; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    return visited;
  }

  testWidgets('without a group Tab crosses to the next column', (tester) async {
    expect(await tabAll(tester, (column) => column), ['a1', 'b1', 'a2', 'b2']);
  });

  testWidgets('a group is finished before the next one', (tester) async {
    expect(await tabAll(tester, (column) => GlitchFocusGroup(child: column)), [
      'a1',
      'a2',
      'b1',
      'b2',
    ]);
  });

  testWidgets('Shift+Tab walks the group back the same way', (tester) async {
    final visited = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (first, second) in [('a1', 'a2'), ('b1', 'b2')])
              GlitchFocusGroup(
                child: Column(
                  children: [stop(first, visited), stop(second, visited)],
                ),
              ),
          ],
        ),
      ),
    );

    for (var press = 0; press < 4; press++) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pump();
    }

    expect(visited, ['b2', 'b1', 'a2', 'a1']);
  });
}
