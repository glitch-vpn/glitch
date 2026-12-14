// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_lazy_row_reveal.dart';

const _count = 3000;

/// A list whose first rows are tall and the rest short: an estimate taken
/// from the rows near the top overshoots the target.
double _heightOf(int index) => index < 40 ? 120 : 12;

class _Fixture {
  final slots = <int, BuildContext>{};
  final controller = ScrollController();
  final reveal = GlitchLazyRowReveal();
  final outside = FocusNode(debugLabel: 'outside');
  final inRow = FocusNode(debugLabel: 'in row');

  bool built(int index) => slots[index]?.mounted ?? false;

  LazyRowMeasure? nearest(int target) {
    int? best;
    for (final entry in slots.entries) {
      if (!entry.value.mounted) continue;
      if (best == null || (entry.key - target).abs() < (best - target).abs()) {
        best = entry.key;
      }
    }
    if (best == null) return null;
    final render = slots[best]!.findRenderObject()! as RenderBox;
    final viewport = RenderAbstractViewport.of(render);
    return (
      index: best,
      offset: viewport.getOffsetToReveal(render, 0).offset,
      extent: render.size.height,
    );
  }

  void start({
    required int index,
    required FocusNode origin,
    required List<int> reached,
  }) {
    reveal.start(
      index: index,
      origin: origin,
      mounted: () => true,
      itemCount: () => _count,
      position: () => controller.position,
      isBuilt: built,
      nearest: nearest,
      onBuilt: () => reached.add(index),
      acceptFocus: (_) => true,
    );
  }
}

class _Row extends StatefulWidget {
  const _Row({required this.index, required this.fixture});

  final int index;
  final _Fixture fixture;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.fixture.slots[widget.index] = context;
  }

  @override
  void dispose() {
    if (widget.fixture.slots[widget.index] == context) {
      widget.fixture.slots.remove(widget.index);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = SizedBox(height: _heightOf(widget.index));
    if (widget.index != 0) return box;
    return Focus(focusNode: widget.fixture.inRow, child: box);
  }
}

Future<_Fixture> _pump(WidgetTester tester) async {
  final fixture = _Fixture();
  addTearDown(fixture.controller.dispose);
  addTearDown(fixture.outside.dispose);
  addTearDown(fixture.inRow.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Material(
        child: Column(
          children: [
            Focus(focusNode: fixture.outside, child: const SizedBox(height: 8)),
            Expanded(
              child: CustomScrollView(
                controller: fixture.controller,
                slivers: [
                  SliverList.builder(
                    itemCount: _count,
                    itemBuilder:
                        (_, index) => _Row(index: index, fixture: fixture),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  return fixture;
}

/// Frames as an idle screen runs them: one only when something asked for it.
Future<void> _runScheduledFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 80 && tester.binding.hasScheduledFrame; frame++) {
    await tester.pump();
  }
}

void main() {
  testWidgets('an idle screen still runs the frame that starts the reveal', (
    tester,
  ) async {
    final fixture = await _pump(tester);
    fixture.outside.requestFocus();
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);

    final reached = <int>[];
    fixture.start(index: 1500, origin: fixture.outside, reached: reached);
    expect(tester.binding.hasScheduledFrame, isTrue);

    await _runScheduledFrames(tester);
    expect(reached, [1500]);
    expect(fixture.built(1500), isTrue);
  });

  testWidgets('the reveal goes on when its origin row scrolls out', (
    tester,
  ) async {
    final fixture = await _pump(tester);
    fixture.inRow.requestFocus();
    await tester.pump();
    expect(fixture.inRow.hasPrimaryFocus, isTrue);

    final reached = <int>[];
    fixture.start(index: 1500, origin: fixture.inRow, reached: reached);
    // The first frame is asked for here, so this test holds the origin alone.
    tester.binding.scheduleFrame();
    await _runScheduledFrames(tester);

    expect(fixture.built(0), isFalse);
    expect(reached, [1500]);
    expect(fixture.built(1500), isTrue);
  });

  testWidgets('an overshoot reads its direction from where it landed', (
    tester,
  ) async {
    final fixture = await _pump(tester);
    fixture.outside.requestFocus();
    await tester.pump();

    final reached = <int>[];
    fixture.start(index: 1500, origin: fixture.outside, reached: reached);
    // The first frame is asked for here, so this test holds the direction alone.
    tester.binding.scheduleFrame();
    await _runScheduledFrames(tester);

    expect(reached, [1500]);
    expect(fixture.built(1500), isTrue);
  });

  testWidgets('a scroll clamped on a layout that does not grow gives up', (
    tester,
  ) async {
    final fixture = await _pump(tester);
    fixture.outside.requestFocus();
    await tester.pump();

    var steps = 0;
    fixture.reveal.start(
      index: _count - 1,
      origin: fixture.outside,
      mounted: () => true,
      itemCount: () => _count,
      position: () => fixture.controller.position,
      // The row never counts as built, so the scroll ends clamped at the end.
      isBuilt: (_) => false,
      nearest: (index) {
        steps++;
        return fixture.nearest(index);
      },
      onBuilt: () => fail('the row was never built'),
      acceptFocus: (_) => true,
    );
    await _runScheduledFrames(tester);

    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(steps, lessThan(12));
  });
}
