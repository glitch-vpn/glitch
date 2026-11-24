// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/layout/tv_layout.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/tv_focus.dart';
import 'package:glitch_vpn/core/ui/tv_lazy_list.dart';
import 'package:glitch_vpn/core/ui/tv_settings_rows.dart' show TvFocusBox;
import 'package:glitch_vpn/core/ui/tv_screen.dart';

import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';
import '../../support/tv_held_arrow.dart';

// The one walk every lazy TV list takes: a held arrow moves a row per press
// however many presses come before a frame, over rows of two heights, and
// leaves the list only from its first row.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _select = LogicalKeyboardKey.select;

String _name(int item) => 'item $item';

/// An item of three is tall.
double _height(int item) => item % 3 == 0 ? 92 : 40;

class _Host extends StatefulWidget {
  const _Host({
    required this.items,
    required this.picked,
    this.headerHeight = 0,
  });

  /// What stands above the first row inside the scroll view, as a note and a
  /// heading do.
  final double headerHeight;

  final ValueListenable<List<int>> items;
  final List<int> picked;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final _walk = TvLazyWalk();
  final _scroll = ScrollController();
  final _beside = FocusNode(debugLabel: 'beside');

  @override
  void dispose() {
    _walk.dispose();
    _scroll.dispose();
    _beside.dispose();
    super.dispose();
  }

  /// → leaves the list for the column beside it and ← enters it again, as split
  /// tunnelling's lead does.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final focus = FocusManager.instance.primaryFocus;
    switch (tvDirectionOf(event)) {
      case TvDirection.right when focus is TvLazyRowNode:
        _beside.requestFocus();
      case TvDirection.left when focus == _beside:
        _walk.enter();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => TvScreen(
    backLabel: 'Back',
    title: 'List',
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: Column(
        children: [
          TvFocusBox(
            label: 'above',
            radius: 8,
            builder:
                (context, focused) => const SizedBox(width: 80, height: 30),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _list()),
                TvFocusBox(
                  label: 'beside',
                  focusNode: _beside,
                  radius: 8,
                  builder:
                      (context, focused) =>
                          const SizedBox(width: 60, height: 60),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _list() => TvLazyAnchor(
    walk: _walk,
    child: ValueListenableBuilder<List<int>>(
      valueListenable: widget.items,
      builder: (context, items, _) {
        _walk.update(items);
        final scale = context.tokens.metrics.scale;
        final room = TvLayout.focusRoom * scale;
        return TvFocusRoom.fading(
          scroll: _scroll,
          child: CustomScrollView(
            controller: _scroll,
            slivers: [
              if (widget.headerHeight > 0)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: widget.headerHeight,
                    child: const Text('header'),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.all(
                  room,
                ).copyWith(bottom: room + TvLayout.moreBelowFade * scale),
                sliver: SliverList.builder(
                  itemCount: items.length,
                  itemBuilder:
                      (context, index) => TvLazyRow(
                        walk: _walk,
                        clearBelow: TvLayout.moreBelowFade * scale + room,
                        itemKey: items[index],
                        label: _name(items[index]),
                        radius: 8,
                        onSelect: () => widget.picked.add(items[index]),
                        builder:
                            (context, focused) => SizedBox(
                              height: _height(items[index]),
                              child: Text(
                                _name(items[index]),
                                style: TextStyle(
                                  color:
                                      focused ? Colors.white : Colors.white70,
                                ),
                              ),
                            ),
                      ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// The label of the row drawn with the ring: the one whose builder was told it
/// holds the focus.
String? _ringed(WidgetTester tester) =>
    [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        if (text.style?.color == Colors.white) text.data,
    ].singleOrNull;

bool _onItem(String? spot) =>
    spot != null && (spot.startsWith('item ') || spot == tvLazyAnchorLabel);

Future<ValueNotifier<List<int>>> _open(
  WidgetTester tester,
  List<int> picked, {
  int count = 200,
  double headerHeight = 0,
}) async {
  final items = ValueNotifier([for (var i = 0; i < count; i++) i]);
  addTearDown(items.dispose);
  await pumpScreen(
    tester,
    _Host(items: items, picked: picked, headerHeight: headerHeight),
    mode: ShellMode.television,
    // The scroll to a row is an animation.
    tickersEnabled: true,
  );
  await settleTv(tester);
  expect(focusedSpot(), 'above');
  await pressKeys(tester, [_down]);
  return items;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('↓ from the stop above enters the first row', (tester) async {
    await _open(tester, []);

    expect(focusedSpot(), _name(0));
  });

  for (final perFrame in <int?>[null, 1, 2, 5, 17, 40]) {
    testWidgets('a held ↓ then ↑ stays on the rows and ends in view '
        '(${perFrame ?? 'no'} repeats per frame)', (tester) async {
      await _open(tester, []);

      final down = await holdArrow(
        tester,
        _down,
        120,
        spot: focusedSpot,
        perFrame: perFrame,
      );
      expect(down.where((spot) => !_onItem(spot)), isEmpty, reason: '$down');
      expect(focusedSpot(), _name(121));
      expectFocusInView(tester);

      final up = await holdArrow(
        tester,
        _up,
        90,
        spot: focusedSpot,
        perFrame: perFrame,
      );
      expect(up.where((spot) => !_onItem(spot)), isEmpty, reason: '$up');
      expect(focusedSpot(), _name(30));
      expectFocusInView(tester);
    });
  }

  testWidgets('↓ stops on the last row and ↑ leaves only from the first', (
    tester,
  ) async {
    await _open(tester, [], count: 60);

    await holdArrow(tester, _down, 200, spot: focusedSpot, perFrame: 9);
    expect(focusedSpot(), _name(59));
    expectFocusInView(tester);

    await holdArrow(tester, _up, 58, spot: focusedSpot, perFrame: 9);
    expect(focusedSpot(), _name(0));
    await pressKeys(tester, [_up]);
    expect(focusedSpot(), 'above');

    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _name(0), reason: 'the first row in view');
  });

  group('entering the list from the column beside it', () {
    testWidgets('lands on the row last stood on while it is in view', (
      tester,
    ) async {
      await _open(tester, []);
      await holdArrow(tester, _down, 29, spot: focusedSpot, perFrame: 4);
      expect(focusedSpot(), _name(30));

      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
      expect(focusedSpot(), 'beside');
      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);

      expect(focusedSpot(), _name(30));
      expectFocusInView(tester);
    });

    testWidgets('lands on the first row in view when that row is out of it', (
      tester,
    ) async {
      await _open(tester, []);
      await holdArrow(tester, _down, 29, spot: focusedSpot, perFrame: 4);
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);

      tester
          .state<ScrollableState>(find.byType(Scrollable).last)
          .position
          .jumpTo(0);
      await settleTv(tester);
      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);

      expect(focusedSpot(), _name(0));
      expectFocusInView(tester);
    });
  });

  testWidgets('OK during a burst acts on the row drawn with the ring', (
    tester,
  ) async {
    final picked = <int>[];
    await _open(tester, picked);
    await holdArrow(tester, _down, 9, spot: focusedSpot, perFrame: 3);
    expect(_ringed(tester), _name(10));

    await tester.sendKeyDownEvent(_down);
    for (var repeat = 0; repeat < 6; repeat++) {
      await tester.sendKeyRepeatEvent(_down);
    }
    expect(_ringed(tester), _name(10), reason: 'the ring is not drawn yet');
    await tester.sendKeyUpEvent(_down);
    await tester.sendKeyEvent(_select);
    await settleTv(tester);

    expect(picked, anyOf(isEmpty, [10]));
    expect(focusedSpot(), _name(17));

    await tester.sendKeyEvent(_select);
    await settleTv(tester);
    expect(picked.last, 17, reason: 'once the ring is drawn OK picks the row');
  });

  group('a listing that changes under the focus', () {
    Future<ValueNotifier<List<int>>> standOn(
      WidgetTester tester,
      int item,
    ) async {
      final items = await _open(tester, []);
      await holdArrow(tester, _down, item - 1, spot: focusedSpot, perFrame: 4);
      expect(focusedSpot(), _name(item));
      return items;
    }

    testWidgets('keeps the focus on the same item when rows arrive above it', (
      tester,
    ) async {
      final items = await standOn(tester, 40);

      items.value = [for (var i = 1000; i < 1015; i++) i, ...items.value];
      await settleTv(tester);

      expect(focusedSpot(), _name(40));
      expect(_ringed(tester), _name(40));
      expectFocusInView(tester);
    });

    testWidgets('keeps the focus on the same item when the order reverses', (
      tester,
    ) async {
      final items = await standOn(tester, 40);

      items.value = items.value.reversed.toList();
      await settleTv(tester);

      expect(focusedSpot(), _name(40));
      expect(_ringed(tester), _name(40));
      expectFocusInView(tester);
    });

    testWidgets('moves to the neighbour in place when the item goes', (
      tester,
    ) async {
      final items = await standOn(tester, 40);

      items.value = [
        for (final item in items.value)
          if (item != 40) item,
      ];
      await settleTv(tester);

      expect(focusedSpot(), _name(41));
      expectFocusInView(tester);
    });

    testWidgets('and the walk goes on from that item', (tester) async {
      final items = await standOn(tester, 40);

      items.value = [for (var i = 1000; i < 1015; i++) i, ...items.value];
      await settleTv(tester);
      await pressKeys(tester, [_down, _down]);

      expect(focusedSpot(), _name(42));
    });
  });

  group(
    'a held ↑ to the top of a long list with a header above its first row',
    () {
      testWidgets('a ↑ that comes before the first row is scrolled to waits '
          'for it', (tester) async {
        await _open(tester, [], count: 160, headerHeight: 140);
        await holdArrow(tester, _down, 120, spot: focusedSpot, perFrame: 5);
        await holdArrow(tester, _up, 119, spot: focusedSpot, perFrame: 5);
        expect(focusedSpot(), _name(1));

        // Two presses with no frame between them: the second one finds the
        // first row focused and not yet scrolled to.
        await tester.sendKeyDownEvent(_up);
        await tester.sendKeyRepeatEvent(_up);
        await tester.sendKeyUpEvent(_up);
        await settleTv(tester);

        expect(focusedSpot(), _name(0));
        final scroll = tester.state<ScrollableState>(
          find.byType(Scrollable).last,
        );
        expect(scroll.position.pixels, 0, reason: 'the header is in view');
        await pressKeys(tester, [_up]);
        expect(focusedSpot(), 'above');
      });

      for (final perFrame in <int>[1, 2, 3, 5]) {
        testWidgets('leaves the list only from the first row, in view with the '
            'header ($perFrame repeats per frame)', (tester) async {
          await _open(tester, [], count: 160, headerHeight: 140);
          await holdArrow(tester, _down, 120, spot: focusedSpot, perFrame: 5);
          expect(focusedSpot(), _name(121));

          final up = await holdArrow(
            tester,
            _up,
            120,
            spot: focusedSpot,
            perFrame: perFrame,
          );

          expect(up.where((spot) => !_onItem(spot)), isEmpty, reason: '$up');
          expect(focusedSpot(), _name(0));
          final scroll = tester.state<ScrollableState>(
            find.byType(Scrollable).last,
          );
          expect(scroll.position.pixels, 0, reason: 'the header is in view');

          await pressKeys(tester, [_up]);
          expect(focusedSpot(), 'above');
        });
      }
    },
  );
}
