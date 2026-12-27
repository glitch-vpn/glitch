// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/held_sliver.dart';

const _line = BorderSide(color: Color(0xFF123456));

void main() {
  late ScrollController scroll;

  setUp(() => scroll = ScrollController());
  tearDown(() => scroll.dispose());

  Future<void> pumpList(
    WidgetTester tester, {
    required bool held,
    double height = 100,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Material(
        child: CustomScrollView(
          controller: scroll,
          slivers: [
            HeldSliver(
              held: held,
              edge: _line,
              child: SizedBox(height: height, child: const TextField()),
            ),
            SliverFixedExtentList.builder(
              itemExtent: 50,
              itemCount: 100,
              itemBuilder: (_, index) => Text('Row $index'),
            ),
          ],
        ),
      ),
    ),
  );

  double topOf(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dy;

  testWidgets('a change of what is held moves no row and keeps the caret', (
    tester,
  ) async {
    await pumpList(tester, held: true);
    await tester.enterText(find.byType(TextField), 'Amst');
    scroll.jumpTo(400);
    await tester.pump();
    final row = topOf(tester, find.text('Row 9'));
    expect(topOf(tester, find.byType(TextField)), 0);

    await pumpList(tester, held: false);

    expect(topOf(tester, find.text('Row 9')), row);
    expect(
      tester
          .state<EditableTextState>(
            find.byType(EditableText, skipOffstage: false),
          )
          .widget
          .focusNode
          .hasFocus,
      isTrue,
    );
    await pumpList(tester, held: true);
    expect(find.text('Amst'), findsOneWidget);
    expect(topOf(tester, find.byType(TextField)), 0);
  });

  testWidgets('what has gone up grows without moving the rows', (tester) async {
    await pumpList(tester, held: false);
    scroll.jumpTo(400);
    await tester.pump();
    final row = topOf(tester, find.text('Row 9'));

    await pumpList(tester, held: false, height: 130);

    expect(topOf(tester, find.text('Row 9')), row);
  });

  testWidgets('the edge stands only over what has run under the box', (
    tester,
  ) async {
    await pumpList(tester, held: true);
    final page = find.byType(CustomScrollView);
    final edge = paints..rect(color: _line.color);
    expect(page, isNot(edge));

    scroll.jumpTo(10);
    await tester.pump();
    expect(page, edge);

    scroll.jumpTo(0);
    await tester.pump();
    expect(page, isNot(edge));
  });
}
