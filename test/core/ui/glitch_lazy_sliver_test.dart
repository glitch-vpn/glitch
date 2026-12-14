// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_lazy_sliver.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';

import '../../support/lazy_list_rows.dart';

const _rows = 4000;

void main() {
  testWidgets('an arrow key in one list moves only that list', (tester) async {
    final nodes = {
      for (final list in ['a', 'b'])
        for (var row = 0; row < 5; row++)
          '$list$row': FocusNode(debugLabel: '$list$row'),
    };
    addTearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    Widget list(String name) => GlitchLazySliver(
      itemCount: 5,
      gap: 0,
      itemBuilder:
          (_, row) => Focus(
            focusNode: nodes['$name$row'],
            child: const SizedBox(height: 40),
          ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: CustomScrollView(slivers: [list('a'), list('b')]),
        ),
      ),
    );

    nodes['a1']!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    expect(nodes['a2']!.hasPrimaryFocus, isTrue);
  });

  testWidgets('a jump to the last row lays out only the rows in view', (
    tester,
  ) async {
    var builds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: CustomScrollView(
          slivers: [
            GlitchLazySliver(
              itemCount: _rows,
              gap: 0,
              itemExtent: 40,
              itemBuilder: (_, index) {
                builds++;
                return SizedBox(height: 40, child: Text('$index'));
              },
            ),
          ],
        ),
      ),
    );
    builds = 0;
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    expect(find.text('${_rows - 1}'), findsOneWidget);
    expect(builds, lessThan(80));
  });

  testWidgets('rows of one height with a gap end where the last row does', (
    tester,
  ) async {
    var builds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: CustomScrollView(
          slivers: [
            GlitchLazySliver(
              itemCount: _rows,
              gap: 8,
              itemExtent: 40,
              itemBuilder: (_, index) {
                builds++;
                return SizedBox(height: 40, child: Text('$index'));
              },
            ),
          ],
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('1')).dy -
          tester.getTopLeft(find.text('0')).dy,
      48,
    );
    builds = 0;
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    await jumpUntilVisible(tester, position, '${_rows - 1}');
    expect(find.text('${_rows - 1}'), findsOneWidget);
    expect(builds, lessThan(160));
    final viewport = tester.getSize(find.byType(CustomScrollView)).height;
    expect(position.maxScrollExtent + viewport, _rows * 48 - 8);
  });

  testWidgets('a layout at the end of the list reads no row extents', (
    tester,
  ) async {
    var reads = 0;
    double extentOf(int index) {
      reads++;
      return index % 7 == 0 ? 30 : 40;
    }

    await tester.pumpWidget(
      MaterialApp(
        home: CustomScrollView(
          slivers: [
            GlitchLazySliver(
              itemCount: _rows,
              gap: 8,
              itemExtentAt: extentOf,
              itemBuilder:
                  (_, index) => SizedBox(
                    height: index % 7 == 0 ? 30 : 40,
                    child: Text('$index'),
                  ),
            ),
          ],
        ),
      ),
    );
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    reads = 0;
    await jumpUntilVisible(tester, position, '${_rows - 1}');
    position.jumpTo(position.pixels - 5);
    await tester.pump();
    expect(find.text('${_rows - 1}'), findsOneWidget);
    expect(reads, 0);
  });

  testWidgets('the first layout reports the exact end of rows that differ', (
    tester,
  ) async {
    // Ten tall rows lead 3,990 short ones: a mean of the rows in the cache
    // would put the end tens of thousands of pixels off.
    double extentOf(int index) => index < 10 ? 120 : 40;
    await tester.pumpWidget(
      MaterialApp(
        home: CustomScrollView(
          slivers: [
            GlitchLazySliver(
              itemCount: _rows,
              gap: 0,
              itemExtentAt: extentOf,
              itemBuilder:
                  (_, index) =>
                      SizedBox(height: extentOf(index), child: Text('$index')),
            ),
          ],
        ),
      ),
    );
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    final viewport = tester.getSize(find.byType(CustomScrollView)).height;
    expect(position.maxScrollExtent + viewport, 10 * 120 + (_rows - 10) * 40);
  });

  testWidgets('a rebuild looks each row key up once', (tester) async {
    var lookups = 0;
    final revision = ValueNotifier(0);
    addTearDown(revision.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<int>(
          valueListenable: revision,
          builder:
              (context, _, _) => CustomScrollView(
                slivers: [
                  GlitchLazySliver(
                    itemCount: _rows,
                    gap: 0,
                    itemExtent: 40,
                    itemKey: (index) {
                      lookups++;
                      return ValueKey(index);
                    },
                    itemBuilder:
                        (_, index) => SizedBox(
                          key: ValueKey(index),
                          height: 40,
                          child: Text('$index'),
                        ),
                  ),
                ],
              ),
        ),
      ),
    );
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    lookups = 0;
    revision.value++;
    await tester.pump();
    expect(lookups, lessThan(_rows * 3));
  });

  testWidgets('Shift+Tab onto a row below the viewport scrolls it into view', (
    tester,
  ) async {
    final details = FocusNode(debugLabel: 'details');
    addTearDown(details.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            SizedBox(
              height: 200,
              child: GlitchKeyboardFocus(
                builder:
                    (context, _) => GlitchRevealKeyboardFocus(
                      child: CustomScrollView(
                        slivers: [
                          GlitchLazySliver(
                            itemCount: 30,
                            gap: 0,
                            itemExtent: 40,
                            itemBuilder:
                                (_, index) => Focus(
                                  child: SizedBox(
                                    height: 40,
                                    child: Text('row $index'),
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
              ),
            ),
            Focus(
              focusNode: details,
              child: const SizedBox(height: 40, child: Text('details')),
            ),
          ],
        ),
      ),
    );
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    position.jumpTo(950);
    await tester.pump();
    details.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    final row = find.text('row 29');
    expect(row, findsOneWidget);
    final view = tester.getRect(find.byType(CustomScrollView));
    expect(view.overlaps(tester.getRect(row)), isTrue);
  });

  testWidgets(
    'Shift+Tab from the head onto a last row already built scrolls it in',
    (tester) async {
      final head = FocusNode(debugLabel: 'head');
      addTearDown(head.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              Focus(
                focusNode: head,
                child: const SizedBox(height: 40, child: Text('head')),
              ),
              SizedBox(
                height: 200,
                child: CustomScrollView(
                  slivers: [
                    GlitchLazySliver(
                      itemCount: 8,
                      gap: 0,
                      itemExtent: 40,
                      itemBuilder:
                          (_, index) => Focus(
                            child: SizedBox(
                              height: 40,
                              child: Text('row $index'),
                            ),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      final last = find.text('row 7', skipOffstage: false);
      expect(last, findsOneWidget);
      final view = tester.getRect(find.byType(CustomScrollView));
      expect(view.overlaps(tester.getRect(last)), isFalse);

      head.requestFocus();
      await tester.pump();
      await shiftTab(tester);
      await tester.pump();

      expect(view.overlaps(tester.getRect(last)), isTrue);
      expect(FocusManager.instance.primaryFocus, isNot(head));
    },
  );

  group('a block of rows that only display fills the cache', () {
    const displayRows = 100;
    late FocusNode toolbar;
    late FocusNode details;
    late List<FocusNode> rows;

    setUp(() {
      toolbar = FocusNode(debugLabel: 'toolbar');
      details = FocusNode(debugLabel: 'details');
      rows = [for (var index = 0; index < 40; index++) FocusNode()];
    });

    tearDown(() {
      toolbar.dispose();
      details.dispose();
      for (final node in rows) {
        node.dispose();
      }
    });

    Future<ScrollPosition> pumpTable(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Row(
            children: [
              Expanded(
                child: FocusTraversalGroup(
                  child: Column(
                    children: [
                      Focus(
                        focusNode: toolbar,
                        child: const SizedBox(height: 40, child: Text('bar')),
                      ),
                      SizedBox(
                        height: 160,
                        child: CustomScrollView(
                          slivers: [
                            GlitchLazySliver(
                              itemCount: displayRows + rows.length,
                              gap: 0,
                              itemExtent: 40,
                              itemFocusable: (index) => index >= displayRows,
                              itemBuilder:
                                  (_, index) =>
                                      index < displayRows
                                          ? SizedBox(
                                            height: 40,
                                            child: Text('row $index'),
                                          )
                                          : Focus(
                                            focusNode:
                                                rows[index - displayRows],
                                            child: SizedBox(
                                              height: 40,
                                              child: Text('row $index'),
                                            ),
                                          ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              FocusTraversalGroup(
                child: Focus(
                  focusNode: details,
                  child: const SizedBox(
                    width: 80,
                    height: 40,
                    child: Text('details'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      position.jumpTo(1500);
      await tester.pump();
      expect(find.text('row 40'), findsOneWidget);
      expect(find.text('row $displayRows'), findsNothing);
      return position;
    }

    testWidgets('Tab from the toolbar reaches the first row that can focus', (
      tester,
    ) async {
      await pumpTable(tester);
      toolbar.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump();
      }
      expect(rows.first.hasPrimaryFocus, isTrue);
    });

    testWidgets('Shift+Tab from the details reaches the last row', (
      tester,
    ) async {
      await pumpTable(tester);
      details.requestFocus();
      await tester.pump();
      await shiftTab(tester);
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump();
      }
      expect(rows.last.hasPrimaryFocus, isTrue);
    });
  });

  testWidgets(
    'Shift+Tab from a stop in a group above the list stays above it',
    (tester) async {
      final first = FocusNode(debugLabel: 'first');
      final scan = FocusNode(debugLabel: 'scan');
      final rows = [for (var index = 0; index < 40; index++) FocusNode()];
      addTearDown(() {
        first.dispose();
        scan.dispose();
        for (final node in rows) {
          node.dispose();
        }
      });
      const displayRows = 100;
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              FocusTraversalGroup(
                child: Row(
                  children: [
                    Focus(
                      focusNode: first,
                      child: const SizedBox(width: 80, height: 40),
                    ),
                    Focus(
                      focusNode: scan,
                      child: const SizedBox(width: 80, height: 40),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 160,
                child: FocusTraversalGroup(
                  child: CustomScrollView(
                    slivers: [
                      GlitchLazySliver(
                        itemCount: displayRows + rows.length,
                        gap: 0,
                        itemExtent: 40,
                        itemFocusable: (index) => index >= displayRows,
                        itemBuilder:
                            (_, index) =>
                                index < displayRows
                                    ? SizedBox(
                                      height: 40,
                                      child: Text('row $index'),
                                    )
                                    : Focus(
                                      focusNode: rows[index - displayRows],
                                      child: SizedBox(
                                        height: 40,
                                        child: Text('row $index'),
                                      ),
                                    ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(1500);
      await tester.pump();
      scan.requestFocus();
      await tester.pump();

      await shiftTab(tester);
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump();
      }

      expect(first.hasPrimaryFocus, isTrue);
    },
  );

  for (final layout in ['fixed extent', 'extent per row', 'no extent']) {
    testWidgets('a row holding the focus stays built when it scrolls far away '
        '($layout)', (tester) async {
      final rows = [for (var index = 0; index < 400; index++) FocusNode()];
      final star = FocusNode(debugLabel: 'star of row 3');
      addTearDown(() {
        for (final node in rows) {
          node.dispose();
        }
        star.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            height: 200,
            child: CustomScrollView(
              slivers: [
                GlitchLazySliver(
                  itemCount: rows.length,
                  gap: 0,
                  itemExtent: layout == 'fixed extent' ? 40 : null,
                  itemExtentAt: layout == 'extent per row' ? (_) => 40 : null,
                  itemBuilder:
                      (_, index) => Row(
                        children: [
                          Focus(
                            focusNode: rows[index],
                            child: SizedBox(
                              width: 80,
                              height: 40,
                              child: Text('row $index'),
                            ),
                          ),
                          if (index == 3)
                            Focus(
                              focusNode: star,
                              child: const SizedBox(width: 40, height: 40),
                            ),
                        ],
                      ),
                ),
              ],
            ),
          ),
        ),
      );
      rows[3].requestFocus();
      await tester.pump();
      expect(rows[3].hasPrimaryFocus, isTrue);

      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(12000);
      await tester.pump();
      await tester.pump();

      expect(find.text('row 3', skipOffstage: false), findsOneWidget);
      expect(rows[3].hasPrimaryFocus, isTrue);

      await tabKey(tester);
      expect(star.hasPrimaryFocus, isTrue);
    });
  }

  testWidgets('Tab goes on to the star of a focused row scrolled out of '
      'the cache', (tester) async {
    final rows = [for (var index = 0; index < 400; index++) FocusNode()];
    final stars = [for (var index = 0; index < 400; index++) FocusNode()];
    addTearDown(() {
      for (final node in [...rows, ...stars]) {
        node.dispose();
      }
    });
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          height: 200,
          child: CustomScrollView(
            slivers: [
              GlitchLazySliver(
                itemCount: rows.length,
                gap: 0,
                itemExtent: 40,
                itemBuilder:
                    (_, index) => Row(
                      children: [
                        Focus(
                          focusNode: rows[index],
                          child: SizedBox(
                            width: 80,
                            height: 40,
                            child: Text('row $index'),
                          ),
                        ),
                        Focus(
                          focusNode: stars[index],
                          child: const SizedBox(width: 40, height: 40),
                        ),
                      ],
                    ),
              ),
            ],
          ),
        ),
      ),
    );
    rows[3].requestFocus();
    await tester.pump();
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    for (var page = 0; page < 4; page++) {
      position.jumpTo(position.pixels + 200);
      await tester.pump();
    }

    await tabKey(tester);
    await tester.pump();

    expect(stars[3].hasPrimaryFocus, isTrue);
  });

  testWidgets('Shift+Tab from the second stop of a group beside the list '
      'reaches the first stop of that group', (tester) async {
    final connect = FocusNode(debugLabel: 'connect');
    final selector = FocusNode(debugLabel: 'selector');
    final rows = [for (var index = 0; index < 400; index++) FocusNode()];
    addTearDown(() {
      connect.dispose();
      selector.dispose();
      for (final node in rows) {
        node.dispose();
      }
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          children: [
            Expanded(
              child: FocusTraversalGroup(
                child: CustomScrollView(
                  slivers: [
                    GlitchLazySliver(
                      itemCount: rows.length,
                      gap: 0,
                      itemExtent: 40,
                      itemBuilder:
                          (_, index) => Focus(
                            focusNode: rows[index],
                            child: SizedBox(
                              height: 40,
                              child: Text('row $index'),
                            ),
                          ),
                    ),
                  ],
                ),
              ),
            ),
            FocusTraversalGroup(
              child: SizedBox(
                width: 120,
                child: Column(
                  children: [
                    Focus(
                      focusNode: connect,
                      child: const SizedBox(height: 40, child: Text('connect')),
                    ),
                    const SizedBox(height: 60),
                    Focus(
                      focusNode: selector,
                      child: const SizedBox(
                        height: 40,
                        child: Text('selector'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    selector.requestFocus();
    await tester.pump();

    await shiftTab(tester);
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump();
    }

    expect(connect.hasPrimaryFocus, isTrue);
  });

  testWidgets('Tab from a stop above a list that begins far down takes row 0', (
    tester,
  ) async {
    final line = FocusNode(debugLabel: 'line');
    final rows = [for (var index = 0; index < 20; index++) FocusNode()];
    addTearDown(() {
      line.dispose();
      for (final node in rows) {
        node.dispose();
      }
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 200,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Focus(
                    focusNode: line,
                    child: const SizedBox(height: 3000, child: Text('line')),
                  ),
                ),
                GlitchLazySliver(
                  itemCount: rows.length,
                  gap: 0,
                  itemExtent: 40,
                  itemBuilder:
                      (_, index) => Focus(
                        focusNode: rows[index],
                        child: SizedBox(height: 40, child: Text('row $index')),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    line.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump();
    }
    expect(rows.first.hasPrimaryFocus, isTrue);
    expect(
      tester
          .getRect(find.byType(CustomScrollView))
          .overlaps(tester.getRect(find.text('row 0'))),
      isTrue,
    );
  });

  testWidgets('a click before the first reveal frame keeps its focus', (
    tester,
  ) async {
    final rows = [for (var index = 0; index < 40; index++) FocusNode()];
    final button = FocusNode(debugLabel: 'button');
    addTearDown(() {
      button.dispose();
      for (final node in rows) {
        node.dispose();
      }
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            SizedBox(
              height: 120,
              child: GlitchKeyboardFocus(
                builder:
                    (context, _) => CustomScrollView(
                      scrollCacheExtent: ScrollCacheExtent.pixels(0),
                      slivers: [
                        GlitchLazySliver(
                          itemCount: rows.length,
                          gap: 0,
                          itemExtent: 40,
                          itemBuilder:
                              (_, index) => Focus(
                                focusNode: rows[index],
                                child: SizedBox(
                                  height: 40,
                                  child: Text('row $index'),
                                ),
                              ),
                        ),
                      ],
                    ),
              ),
            ),
            GestureDetector(
              onTap: button.requestFocus,
              child: Focus(
                focusNode: button,
                child: const SizedBox(height: 40, child: Text('other')),
              ),
            ),
          ],
        ),
      ),
    );
    rows[2].requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await tester.tap(find.text('other'));
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump();
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    expect(button.hasPrimaryFocus, isTrue);
    expect(find.text('row 3'), findsNothing);
  });

  group('a Tab inside a row after an arrow key', () {
    late List<FocusNode> mains;
    late List<FocusNode> stars;

    setUp(() {
      mains = [for (var index = 0; index < 40; index++) FocusNode()];
      stars = [for (var index = 0; index < 40; index++) FocusNode()];
    });

    tearDown(() {
      for (final node in [...mains, ...stars]) {
        node.dispose();
      }
    });

    Future<void> pumpRows(WidgetTester tester, {required double cache}) =>
        tester.pumpWidget(
          MaterialApp(
            home: Column(
              children: [
                SizedBox(
                  height: 120,
                  child: GlitchKeyboardFocus(
                    builder:
                        (context, _) => CustomScrollView(
                          scrollCacheExtent: ScrollCacheExtent.pixels(cache),
                          slivers: [
                            GlitchLazySliver(
                              itemCount: mains.length,
                              gap: 0,
                              itemExtent: 40,
                              itemBuilder:
                                  (_, index) => Row(
                                    children: [
                                      Focus(
                                        focusNode: mains[index],
                                        child: SizedBox(
                                          width: 120,
                                          height: 40,
                                          child: Text('row $index'),
                                        ),
                                      ),
                                      Focus(
                                        focusNode: stars[index],
                                        child: const SizedBox(
                                          width: 40,
                                          height: 40,
                                        ),
                                      ),
                                    ],
                                  ),
                            ),
                          ],
                        ),
                  ),
                ),
              ],
            ),
          ),
        );

    testWidgets('ends a reveal under way', (tester) async {
      await pumpRows(tester, cache: 0);
      mains[2].requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump();
      }
      expect(stars[2].hasPrimaryFocus, isTrue);
      expect(find.text('row 3'), findsNothing);
    });

    testWidgets('ends a reveal under way when Right moves the focus', (
      tester,
    ) async {
      await pumpRows(tester, cache: 0);
      mains[2].requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump();
      }
      expect(stars[2].hasPrimaryFocus, isTrue);
      expect(find.text('row 3'), findsNothing);
    });

    testWidgets('is not undone by the arrow key\'s own refocus', (
      tester,
    ) async {
      await pumpRows(tester, cache: 200);
      mains[2].requestFocus();
      await tester.pump();
      // The arrow's own traversal lands on row 4, and the list puts the focus
      // back on row 3 after the frame. The Tab comes first and moves on.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.idle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump();
      }
      expect(mains[3].hasPrimaryFocus, isFalse);
      expect(stars[4].hasPrimaryFocus, isTrue);
    });
  });

  testWidgets('Shift+Tab in one list does not reveal the list beside it', (
    tester,
  ) async {
    final nodes = {
      for (final side in ['left', 'right'])
        for (var row = 0; row < 40; row++)
          '$side$row': FocusNode(debugLabel: '$side$row'),
    };
    addTearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    Widget side(String name) => Expanded(
      child: CustomScrollView(
        slivers: [
          GlitchLazySliver(
            itemCount: 40,
            gap: 0,
            itemExtent: 40,
            itemBuilder:
                (_, row) => Focus(
                  focusNode: nodes['$name$row'],
                  child: const SizedBox(height: 40),
                ),
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          height: 160,
          child: Row(children: [side('left'), side('right')]),
        ),
      ),
    );
    nodes['right2']!.requestFocus();
    await tester.pump();
    final left =
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .pixels;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    await tester.pump();
    expect(nodes['right1']!.hasPrimaryFocus, isTrue);
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      left,
    );
  });
}
