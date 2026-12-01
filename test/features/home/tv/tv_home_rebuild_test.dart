// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:collection';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/tv_focus.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_server_list.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import 'package:glitch_vpn/features/home/presentation/country_server_list.dart';

// A step of the D-pad inside a long list rebuilds the rows it moves between and
// nothing else of the list: the cost of a step does not follow the list's size.
// A country item is counted by its `TvFocusFrame`, which only the items draw
// there. Rows and items a step mounts are not counted.

const _right = LogicalKeyboardKey.arrowRight;
const _down = LogicalKeyboardKey.arrowDown;
const _up = LogicalKeyboardKey.arrowUp;

const _countries = ['nl', 'de', 'fi', 'gb', 'fr', 'se'];
const _perCountry = [4, 4, 3, 3, 3, 2];

Future<void> _open(WidgetTester tester) async {
  var id = 0;
  await pumpHomeOver(
    tester,
    groups: [
      ProviderWithServers(
        provider: homeGroups().first.provider,
        servers: [
          for (final (index, count) in _perCountry.indexed)
            for (var n = 0; n < count; n++)
              pingedServer(++id, _countries[index]),
        ],
      ),
    ],
    subscriptions: const {},
  );
  await pressKeys(tester, [_right, _down, _down]);
  await settleTv(tester);
  expect(focusedSpot(), TvSpot(TvZone.server, 1).toString());
}

/// What the frames after [step] build again, by widget type: the elements
/// that stood before it, not those it mounts.
Future<Map<Type, int>> _rebuiltBy(
  WidgetTester tester,
  Future<void> Function() step,
) async {
  final standing = HashSet<Element>.identity();
  void collect(Element element) {
    standing.add(element);
    element.visitChildren(collect);
  }

  tester.binding.rootElement!.visitChildren(collect);
  final built = <Type, int>{};
  debugOnRebuildDirtyWidget = (element, _) {
    if (standing.contains(element)) {
      built.update(element.widget.runtimeType, (n) => n + 1, ifAbsent: () => 1);
    }
  };
  try {
    await step();
    await pumpFrames(tester, frames: 3);
  } finally {
    debugOnRebuildDirtyWidget = null;
  }
  return built;
}

void _expectBuilt(
  Map<Type, int> built, {
  required int rows,
  required int items,
}) {
  expect(built[TvServerRow] ?? 0, rows, reason: '$built');
  expect(built[TvFocusFrame] ?? 0, items, reason: '$built');
  expect(built[CountryHead] ?? 0, 0, reason: '$built');
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a step between two rows of a country rebuilds those two rows', (
    tester,
  ) async {
    await _open(tester);

    final built = await _rebuiltBy(tester, () => tester.sendKeyEvent(_down));

    expect(focusedSpot(), TvSpot(TvZone.server, 2).toString());
    _expectBuilt(built, rows: 2, items: 0);
  });

  testWidgets(
    'a step across a country boundary rebuilds the two rows and the two '
    'country items',
    (tester) async {
      await _open(tester);
      await pressKeys(tester, [_down, _down, _down]);
      await settleTv(tester);
      expect(focusedSpot(), TvSpot(TvZone.server, 4).toString());

      final built = await _rebuiltBy(tester, () => tester.sendKeyEvent(_down));

      expect(focusedSpot(), TvSpot(TvZone.server, 5).toString());
      _expectBuilt(built, rows: 2, items: 2);

      final back = await _rebuiltBy(tester, () => tester.sendKeyEvent(_up));
      _expectBuilt(back, rows: 2, items: 2);
    },
  );

  testWidgets('walking the list builds the rows in view and a few beside them, '
      'never the rest', (tester) async {
    await _open(tester);

    for (var step = 0; step < 18; step++) {
      expect(
        find.byType(TvServerRow).evaluate().length,
        lessThanOrEqualTo(6),
        reason: 'at ${focusedSpot()}',
      );
      await pressKeys(tester, [_down]);
      await settleTv(tester);
    }
    expect(focusedSpot(), TvSpot(TvZone.server, 19).toString());
  });
}
