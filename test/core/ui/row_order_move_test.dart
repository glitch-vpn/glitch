// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_lazy_sliver.dart';
import 'package:glitch/core/ui/glitch_prefix_extent_list.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/core/ui/row_order_move.dart';

const _extent = 50.0;
const _view = 400.0;

/// A page over one list, which has a new order where [turn] is another one.
class _Page extends StatefulWidget {
  const _Page({required this.turn, required this.moves, required this.child});

  final int turn;
  final bool moves;
  final Widget child;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> implements RowOrderOwner {
  @override
  final rowOrderClock = RowOrderClock();

  @override
  void didUpdateWidget(_Page oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.turn != widget.turn) rowOrderClock.begin(moves: widget.moves);
  }

  @override
  void dispose() {
    rowOrderClock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A list of rows named by number.
Widget _list(
  List<int> ids, {
  int turn = 0,
  ValueChanged<int>? onTap,
  bool reduced = false,
  int? chosen,

  /// The first row heads the others.
  bool headed = false,
}) => _Page(
  turn: turn,
  moves: !reduced,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        height: _view,
        width: 200,
        child: CustomScrollView(
          slivers: [
            GlitchLazySliver(
              itemCount: ids.length,
              gap: 0,
              itemExtentAt: (_) => _extent,
              itemKey: (index) => ValueKey(ids[index]),
              ground: const Color(0xFF000000),
              heads: [if (headed) (index: 0, end: ids.length)],
              isChosen: (index) => ids[index] == chosen,
              itemBuilder:
                  (context, index) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap?.call(ids[index]),
                    child: Focus(child: Text('${ids[index]}')),
                  ),
            ),
          ],
        ),
      ),
    ),
  ),
);

/// Where each row is painted, in the order they are painted in.
Map<int, double> _painted(WidgetTester tester) {
  final sliver = tester.renderObject<RenderPrefixExtentList>(
    find.byType(SliverPrefixExtentList),
  );
  final recorded = _Recorded();
  sliver.paint(recorded, Offset.zero);
  return {
    for (final (box, top) in recorded.painted)
      if (top > -_extent && top < _view)
        int.parse(
          (tester
              .widgetList<Text>(find.byType(Text, skipOffstage: false))
              .firstWhere(
                (text) => _isIn(
                  tester.renderObject(find.byWidget(text, skipOffstage: false)),
                  box,
                ),
              )).data!,
        ): top,
  };
}

bool _isIn(RenderObject inner, RenderObject outer) {
  for (RenderObject? node = inner; node != null; node = node.parent) {
    if (node == outer) return true;
  }
  return false;
}

class _Recorded extends PaintingContext {
  _Recorded() : super(ContainerLayer(), Rect.largest);

  final painted = <(RenderObject, double)>[];

  @override
  void paintChild(RenderObject child, Offset offset) =>
      painted.add((child, offset.dy));
}

final _twenty = [for (var id = 1; id <= 20; id++) id];
final _firstLast = [..._twenty.skip(1), 1];

void main() {
  testWidgets('when three cross, the fastest passes over both others', (
    tester,
  ) async {
    await tester.pumpWidget(_list([1, 2, 3]));
    await tester.pumpWidget(_list([3, 2, 1], turn: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 88));
    expect(_painted(tester).keys, [1, 2, 3]);
  });

  testWidgets('a head in its own place is painted as its rows move', (
    tester,
  ) async {
    await tester.pumpWidget(_list([1, 2, 3], headed: true));
    await tester.pumpWidget(_list([1, 3, 2], headed: true, turn: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_painted(tester)[1], 0);
  });

  testWidgets('the rows go to their places in 300 ms, and nothing stays '
      'behind', (tester) async {
    await tester.pumpWidget(_list(_twenty));
    await tester.pumpWidget(_list(_firstLast, turn: 1));

    // As they stood, with the new order laid out under them.
    expect(_painted(tester)[1], 0);
    expect(_painted(tester)[2], 50);
    expect(tester.getTopLeft(find.text('2')).dy, 0);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final share = Curves.ease.transform(1 / 3);
    expect(_painted(tester)[2], closeTo(50 - 50 * share, 0.5));
    // One that leaves the view stands under the others until they cover it.
    expect(_painted(tester)[1], 0);
    expect(_painted(tester).keys.first, 1);

    await tester.pump(const Duration(milliseconds: 201));
    expect(_painted(tester)[2], 0);
    expect(_painted(tester).containsKey(1), isFalse);
    expect(find.text('1', skipOffstage: false), findsNothing);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('30 rows move and 31 change at once', (tester) async {
    for (final count in [30, 31]) {
      final ids = [for (var id = 1; id <= count; id++) id];
      await tester.pumpWidget(_list(ids));
      await tester.pumpWidget(_list([...ids.skip(1), 1], turn: 1));
      expect(_painted(tester)[2], count == 30 ? 50 : 0, reason: '$count');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('with Reduce motion the order changes at once', (tester) async {
    await tester.pumpWidget(_list(_twenty, reduced: true));
    await tester.pumpWidget(_list(_firstLast, turn: 1, reduced: true));
    expect(_painted(tester)[2], 0);
  });

  for (final reduced in [false, true]) {
    testWidgets('a press as the order changes chooses nothing and puts the '
        'rows in place, ${reduced ? 'at once' : 'moving'}', (tester) async {
      final chosen = <int>[];
      Widget list(List<int> ids, int turn) =>
          _list(ids, turn: turn, onTap: chosen.add, reduced: reduced);
      await tester.pumpWidget(list(_twenty, 0));
      await tester.pumpWidget(list(_firstLast, 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tapAt(const Offset(20, 75));
      await tester.pump();
      expect(chosen, isEmpty);
      expect(_painted(tester)[3], 50);

      await tester.tapAt(const Offset(20, 75));
      expect(chosen, [3]);
    });
  }

  testWidgets('a scroll puts the rows in place first', (tester) async {
    await tester.pumpWidget(_list(_twenty));
    await tester.pumpWidget(_list(_firstLast, turn: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -100));
    await tester.pump();
    expect(_painted(tester)[4], closeTo(0, 0.01));
  });

  testWidgets('the row in focus goes over all, and the chosen one over the '
      'rest', (tester) async {
    await tester.pumpWidget(_list(_twenty, chosen: 5));
    Focus.of(tester.element(find.text('3'))).requestFocus();
    await tester.pump();
    await tester.pumpWidget(_list(_firstLast, turn: 1, chosen: 5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_painted(tester).keys.toList().sublist(7), [5, 3]);
    expect(Focus.of(tester.element(find.text('3'))).hasFocus, isTrue);
  });

  for (final (what, after, turn) in [
    ('an order that is not a new one', _firstLast, 0),
    ('a row that went', _firstLast.sublist(1), 1),
  ]) {
    testWidgets('$what changes at once', (tester) async {
      await tester.pumpWidget(_list(_twenty));
      await tester.pumpWidget(_list(after, turn: turn));
      expect(_painted(tester)[after.first], 0);
    });
  }

  for (final headed in [false, true]) {
    testWidgets('every frame of the way is painted, '
        '${headed ? 'under a head' : 'with no head'}', (tester) async {
      final other = [1, ..._twenty.skip(1).toList().reversed];
      await tester.pumpWidget(_list(_twenty, headed: headed));
      final sliver = tester.renderObject(find.byType(SliverPrefixExtentList));
      await tester.pumpWidget(_list(other, turn: 1, headed: headed));
      await tester.pump();
      for (var frame = 0; frame < 3; frame++) {
        expect(sliver.debugNeedsPaint, isFalse);
        await tester.pump(const Duration(milliseconds: 50));
      }
    });
  }

  for (final count in [20, 31]) {
    testWidgets('the row with the keyboard stays in sight and keeps the focus '
        'as it goes last of $count', (tester) async {
      GlitchFocusVisibility.instance.showAlways();
      final ids = [for (var id = 1; id <= count; id++) id];
      await tester.pumpWidget(_list(ids));
      final focus = Focus.of(tester.element(find.text('1')))..requestFocus();
      await tester.pump();

      await tester.pumpWidget(_list([...ids.skip(1), 1], turn: 1));
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(tester.getBottomLeft(find.text('1')).dy, lessThanOrEqualTo(_view));
      expect(tester.getTopLeft(find.text('1')).dy, _view - _extent);
    });
  }
}
