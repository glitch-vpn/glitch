// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/connection_info/presentation/following_list.dart';

import '../../support/pump_screen.dart';

class _Row {
  const _Row(this.name);
  final String name;
}

const _rowText = (lines: 1, style: TextStyle(fontSize: 12, height: 16 / 12));

void main() {
  setUpAll(loadAppFonts);

  const rowHeight = 48.0;
  final rows = [for (var index = 0; index < 40; index++) _Row('row $index')];

  // A fling runs on a ticker, which a screen test mutes unless asked, and a
  // settle would run it to its end.
  Future<void> pump(
    WidgetTester tester,
    List<_Row> items, {
    bool flings = false,
  }) async {
    await pumpScreen(
      tester,
      Material(
        child: FollowingList<_Row>(
          items: items,
          rowHeight: rowHeight,
          rowText: _rowText,
          rowBuilder: (context, _, row) => Text(row.name),
        ),
      ),
      settle: !flings,
      tickersEnabled: flings,
    );
  }

  ScrollPosition position(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable)).position;

  testWidgets('opens at the end', (tester) async {
    await pump(tester, rows);

    expect(position(tester).pixels, position(tester).maxScrollExtent);
    expect(find.text('row 39'), findsOneWidget);
  });

  testWidgets('follows rows that arrive while the view is at the end', (
    tester,
  ) async {
    await pump(tester, rows);
    await pump(tester, [...rows, const _Row('row 40')]);

    expect(position(tester).pixels, position(tester).maxScrollExtent);
    expect(find.text('row 40'), findsOneWidget);
  });

  testWidgets('holds a view scrolled up when rows arrive', (tester) async {
    await pump(tester, rows);
    position(tester).jumpTo(240);
    await tester.pump();
    await pump(tester, [...rows, const _Row('row 40')]);

    expect(position(tester).pixels, 240);
  });

  List<_Row> dropOne(List<_Row> items, int arriving) => [
    ...items.skip(1),
    _Row('row $arriving'),
  ];

  testWidgets('holds the rows it shows when the oldest drop off the top', (
    tester,
  ) async {
    await pump(tester, rows);
    position(tester).jumpTo(480);
    await tester.pump();
    final shown = tester.getTopLeft(find.text('row 12')).dy;

    await pump(tester, [...rows.skip(2), const _Row('row 40')]);

    expect(tester.getTopLeft(find.text('row 12')).dy, shown);
  });

  testWidgets('a drop does not end a drag that is under way', (tester) async {
    await pump(tester, rows);
    position(tester).jumpTo(480);
    await tester.pump();
    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();
    final held = position(tester).pixels;
    final shown = tester.getTopLeft(find.text('row 12')).dy;

    await pump(tester, dropOne(rows, 40));

    expect(position(tester).activity, isA<DragScrollActivity>());
    expect(position(tester).pixels, held - rowHeight);
    expect(tester.getTopLeft(find.text('row 12')).dy, shown);

    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();
    expect(position(tester).pixels, held - rowHeight - 40);
    await gesture.up();
  });

  testWidgets('a drop does not end a fling that is under way', (tester) async {
    final long = [for (var index = 0; index < 200; index++) _Row('row $index')];
    await pump(tester, long, flings: true);
    position(tester).jumpTo(4000);
    await tester.pump();
    await tester.fling(find.byType(Scrollable), const Offset(0, 300), 3000);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(position(tester).activity, isA<BallisticScrollActivity>());

    await pump(tester, dropOne(long, 200), flings: true);
    final afterDrop = position(tester).pixels;
    expect(position(tester).activity, isA<BallisticScrollActivity>());

    await tester.pump(const Duration(milliseconds: 100));
    expect(position(tester).pixels, lessThan(afterDrop));
  });

  testWidgets('keeps the view in range when a filter narrows the list', (
    tester,
  ) async {
    final long = [for (var index = 0; index < 200; index++) _Row('row $index')];
    await pump(tester, long);
    position(tester).jumpTo(4800);
    await tester.pump();
    final narrowed = [
      for (var index = 50; index < 200; index += 2) long[index],
    ];

    await pump(tester, narrowed);

    expect(position(tester).pixels, position(tester).maxScrollExtent);
  });

  testWidgets('does not shift the view when a filter widens the list', (
    tester,
  ) async {
    final long = [for (var index = 0; index < 200; index++) _Row('row $index')];
    final narrowed = [
      for (var index = 50; index < 200; index += 2) long[index],
    ];
    await pump(tester, narrowed);
    position(tester).jumpTo(1000);
    await tester.pump();

    await pump(tester, long);

    expect(position(tester).pixels, 1000);
  });

  group('with the focus on a row', () {
    final node = FocusNode(debugLabel: 'row 39');
    tearDownAll(node.dispose);

    Future<void> pumpFocusable(WidgetTester tester, List<_Row> items) =>
        pumpScreen(
          tester,
          Material(
            child: FollowingList<_Row>(
              items: items,
              rowHeight: rowHeight,
              rowText: _rowText,
              rowBuilder:
                  (context, _, row) => Focus(
                    focusNode: row.name == 'row 39' ? node : null,
                    child: Text(row.name),
                  ),
            ),
          ),
        );

    testWidgets('holds at the end while rows arrive, and follows again once '
        'the focus leaves', (tester) async {
      await pumpFocusable(tester, rows);
      node.requestFocus();
      await tester.pump();
      final held = position(tester).pixels;
      final shown = tester.getTopLeft(find.text('row 39')).dy;

      await pumpFocusable(tester, [...rows, const _Row('row 40')]);
      expect(position(tester).pixels, held);
      expect(tester.getTopLeft(find.text('row 39')).dy, shown);
      expect(node.hasFocus, isTrue);

      node.unfocus();
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(position(tester).pixels, position(tester).maxScrollExtent);
      expect(find.text('row 40'), findsOneWidget);
    });
  });
}
