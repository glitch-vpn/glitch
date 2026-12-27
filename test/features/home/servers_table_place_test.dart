// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/home/presentation/servers_table.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/painted_top.dart';
import '../../support/pump_screen.dart';

// Where the Table's lines stand when servers and whole providers come, go and
// change order under somebody who has scrolled to one.

const _headHeight = 40.0;
const _rowHeight = 32.0;
const _groupsGap = 8.0;
const _autoHeight = 40.0;
const _groupHeight = _headHeight + 30 * _rowHeight + _groupsGap;

final _thirty = [for (var id = 0; id < 30; id++) id];

/// Provider [id], its servers named by [prefix], in the order the ping gives
/// [servers].
ProviderWithServers _provider(
  int id, {
  List<int>? servers,
  bool folded = false,
}) => ProviderWithServers(
  provider: subscriptionProvider(id, 'Provider $id', folded: folded),
  servers: [
    for (final (rank, server) in (servers ?? _thirty).indexed)
      savedServer(
        id * 100 + server,
        _name(id, server),
        providerId: id,
      ).copyWith(lastPingMs: Value(40 + rank)),
  ],
);

String _name(int provider, int server) => 's$provider-$server';

typedef _Table =
    ({
      Future<void> Function(List<ProviderWithServers> groups) change,
      Future<void> Function(double scale) rescale,
    });

Future<_Table> _pump(
  WidgetTester tester,
  List<ProviderWithServers> groups,
) async {
  final changes = StreamController<List<ProviderWithServers>>();
  addTearDown(changes.close);
  changes.add(groups);
  final db = await storeForServerPicks(groups);
  final service = FakeVpnService();
  final store = ConfigRepository(
    db,
    ActiveConnection(service, SettingsRepository(db)),
  );
  Future<void> draw({double scale = 1}) async {
    await pumpAdvancedHome(
      tester,
      db: db,
      vpn: service,
      groups: const [],
      groupsStream: changes.stream,
      scale: scale,
      extra: [configRepositoryProvider.overrideWithValue(store)],
    );
    await pumpFrames(tester, frames: 30);
  }

  await draw();
  return (
    change: (groups) async {
      changes.add(groups);
      // The stream's event, then the one frame that draws it.
      await tester.pump();
      await tester.pump();
    },
    rescale: (scale) => draw(scale: scale),
  );
}

final _scrollView = find.descendant(
  of: find.byType(ServersTable),
  matching: find.byType(CustomScrollView),
);

ScrollPosition _position(WidgetTester tester) =>
    tester
        .state<ScrollableState>(
          find.descendant(of: _scrollView, matching: find.byType(Scrollable)),
        )
        .position;

Future<void> _scrollTo(WidgetTester tester, double offset) async {
  _position(tester).jumpTo(offset);
  await pumpFrames(tester);
  expect(_position(tester).pixels, offset);
}

double _viewTop(WidgetTester tester) => tester.getTopLeft(_scrollView).dy;

/// Where the middle of the line that says [text] stands in the view.
double _placeOf(WidgetTester tester, String text) =>
    tester.getCenter(find.text(text, skipOffstage: false)).dy -
    _viewTop(tester);

/// Where the middle of the control with the focus stands in the view.
double _focusedPlace(WidgetTester tester) =>
    FocusManager.instance.primaryFocus!.rect.center.dy - _viewTop(tester);

void main() {
  final short = [
    for (final id in [2, 3, 4]) _provider(id, servers: [0, 1, 2]),
  ];
  final reversed = [
    for (final id in [2, 3, 4]) _provider(id, servers: [2, 1, 0]),
  ];

  testWidgets('a search can remove two headings during a reorder', (
    tester,
  ) async {
    final table = await _pump(tester, short);
    await table.change(reversed);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(EditableText).first, 's2-');
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Provider 3'), findsNothing);
    expect(find.text('s2-2'), findsOneWidget);
  });

  for (final key in serverActivationKeys) {
    testWidgets(
      '${key.debugName} chooses the focused server as it moves to the end of a group',
      (tester) async {
        final table = await _pump(tester, short);
        await focusInside(tester, find.text('s3-0'), deepest: true);
        await table.change(reversed);
        await expectMovingServerPick(tester, key, 300);
      },
    );
  }

  testWidgets('the lines go to their places as a ping of all ends', (
    tester,
  ) async {
    final table = await _pump(tester, [_provider(1)]);
    final second = find.text(_name(1, 2), skipOffstage: false);
    final before = paintedTop(tester, second);

    await table.change([
      _provider(1, servers: [..._thirty.skip(1), _thirty.first]),
    ]);
    expect(paintedTop(tester, second), before);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(paintedTop(tester, second), lessThan(before));

    await pumpFrames(tester, frames: 30);
    expect(paintedTop(tester, second), lessThan(before - 10));
  });

  setUpAll(loadAppFonts);

  final three = [_provider(2), _provider(3), _provider(4)];

  // Into the second provider, its first server in sight whole under the held
  // row, and cut by it.
  for (final into in [10 * _rowHeight, 10 * _rowHeight + 13]) {
    const second = _autoHeight + _groupHeight;

    testWidgets('$into into a provider, its server in sight stays', (
      tester,
    ) async {
      final (:change, rescale: _) = await _pump(tester, three);
      await _scrollTo(tester, second + into);
      final first = _name(3, 10);
      final place = _placeOf(tester, first);
      expect(place, _headHeight + _rowHeight / 2 - into % _rowHeight);

      Future<void> holds(String what, List<ProviderWithServers> groups) async {
        await change(groups);
        expect(_placeOf(tester, first), closeTo(place, 0.01), reason: what);
        expect(
          _placeOf(tester, 'Provider 3'),
          _headHeight / 2,
          reason: '$what: the row of its provider holds',
        );
      }

      await holds('servers removed from the one above', [
        _provider(2, servers: _thirty.sublist(7)),
        ...three.skip(1),
      ]);
      await holds('and added again', three);
      await holds('the one above emptied', [
        _provider(2, servers: const []),
        ...three.skip(1),
      ]);
      await holds('a provider added above', [
        three.first,
        _provider(5),
        ...three.skip(1),
      ]);
      await holds('the one above gone', three.sublist(1));
      await holds('another order of providers', [three[2], three[0], three[1]]);
      await holds('back', three);
      await holds('a server added above in its own', [
        three[0],
        _provider(3, servers: [30, ..._thirty]),
        three[2],
      ]);
    });

    testWidgets('$into into a provider, the server in sight that did not '
        'answer goes to the end alone', (tester) async {
      final (:change, rescale: _) = await _pump(tester, three);
      final lastFirst = [
        for (final id in _thirty)
          if (id != 10) id,
        10,
      ];
      await _scrollTo(tester, second + into);
      final place = _placeOf(tester, _name(3, 10));

      Future<void> stands(String what, int inPlace, List<int> servers) async {
        await change([three[0], _provider(3, servers: servers), three[2]]);
        expect(
          _placeOf(tester, _name(3, inPlace)),
          closeTo(place, 0.01),
          reason: what,
        );
        expect(_position(tester).pixels, second + into, reason: what);
        expect(_placeOf(tester, 'Provider 3'), _headHeight / 2, reason: what);
      }

      await stands('a ping of all', 11, lastFirst);
      await stands('and back', 10, _thirty);
      await stands('with servers added', 5, [
        for (var id = 40; id < 45; id++) id,
        ...lastFirst,
      ]);
    });

    testWidgets('$into into a provider that a refresh and a ping leave short, '
        'its last server stands there', (tester) async {
      final (:change, rescale: _) = await _pump(tester, three);
      await _scrollTo(tester, second + into);
      final place = _placeOf(tester, _name(3, 10));
      await change([
        three[0],
        _provider(3, servers: const [12, 11, 10]),
        three[2],
      ]);
      expect(_placeOf(tester, _name(3, 10)), closeTo(place, 0.01));
      expect(_placeOf(tester, 'Provider 3'), _headHeight / 2);
    });

    testWidgets('$into into a provider, its server goes and the next stays', (
      tester,
    ) async {
      final (:change, rescale: _) = await _pump(tester, three);
      await _scrollTo(tester, second + into);
      final place = _placeOf(tester, _name(3, 11));
      await change([
        three[0],
        _provider(
          3,
          servers: [
            for (final id in _thirty)
              if (id != 10) id,
          ],
        ),
        three[2],
      ]);
      expect(find.text(_name(3, 10)), findsNothing);
      expect(_placeOf(tester, _name(3, 11)), closeTo(place, 0.01));
    });
  }

  testWidgets('the provider in sight goes and the next one stays', (
    tester,
  ) async {
    final (:change, rescale: _) = await _pump(tester, three);
    await _scrollTo(tester, _autoHeight + 2 * _groupHeight - 150);
    final place = _placeOf(tester, _name(4, 2));
    await change([three[0], three[2]]);
    expect(_placeOf(tester, _name(4, 2)), closeTo(place, 0.01));
  });

  testWidgets("a ping's order leaves a provider in its own place there", (
    tester,
  ) async {
    final (:change, rescale: _) = await _pump(tester, three);
    await _scrollTo(tester, _autoHeight + _groupHeight - 20);
    final place = _placeOf(tester, 'Provider 3');
    await change([
      three[0],
      _provider(3, servers: [5, 6, 0, ..._thirty.where((id) => id > 6)]),
      three[2],
    ]);
    expect(_placeOf(tester, 'Provider 3'), closeTo(place, 0.01));
  });

  testWidgets('a provider folded or opened in its own place stays', (
    tester,
  ) async {
    final groups = [_provider(2), _provider(3, folded: true), _provider(4)];
    final (:change, rescale: _) = await _pump(tester, groups);
    for (final above in [0.0, 100.0]) {
      await change(groups);
      await _scrollTo(tester, _autoHeight + _groupHeight - above);
      await change(three);
      expect(_placeOf(tester, 'Provider 3'), above + _headHeight / 2);
      expect(
        _placeOf(tester, _name(3, 0)),
        above + _headHeight + _rowHeight / 2,
      );
      await change(groups);
      expect(_placeOf(tester, 'Provider 3'), above + _headHeight / 2);
    }
  });

  testWidgets('folded providers in sight stay whatever comes above them', (
    tester,
  ) async {
    final folded = [
      for (var id = 10; id < 40; id++) _provider(id, folded: true),
    ];
    final (:change, rescale: _) = await _pump(tester, [
      ...folded,
      _provider(50),
    ]);
    await _scrollTo(tester, 300);
    final place = _placeOf(tester, 'Provider 20');
    await change([
      _provider(5, folded: true),
      ...folded,
      _provider(51, folded: true),
      _provider(50),
    ]);
    expect(_placeOf(tester, 'Provider 20'), closeTo(place, 0.01));
  });

  testWidgets('at the top the table shows what comes first', (tester) async {
    final (:change, rescale: _) = await _pump(tester, three);
    await change([_provider(5), ...three]);
    expect(_position(tester).pixels, 0);
    expect(find.text(_name(5, 0)).hitTestable(), findsOneWidget);
  });

  testWidgets('servers that go while the table is at its end leave it there', (
    tester,
  ) async {
    final (:change, rescale: _) = await _pump(tester, three);
    await _scrollTo(tester, _position(tester).maxScrollExtent);
    await change([
      three[0],
      three[1],
      _provider(4, servers: const [0, 1]),
    ]);
    final position = _position(tester);
    expect(position.pixels, closeTo(position.maxScrollExtent, 0.01));
  });

  testWidgets('the focus stays on its server', (tester) async {
    final (:change, rescale: _) = await _pump(tester, three);
    await _scrollTo(tester, _autoHeight + _groupHeight + 10 * _rowHeight);
    await focusInside(tester, find.text(_name(3, 12)), deepest: true);
    final focused = FocusManager.instance.primaryFocus;
    final place = _placeOf(tester, _name(3, 12));

    await change([_provider(5), ...three]);
    await pumpFrames(tester);
    expect(FocusManager.instance.primaryFocus, focused);
    expect(focused!.context!.mounted, isTrue);
    expect(_placeOf(tester, _name(3, 12)), closeTo(place, 0.01));
  });

  for (final (what, order) in [
    // The first in sight and the fifth change ranks, the third keeps its.
    (
      'a ping of all',
      [..._thirty.take(10), 14, 11, 12, 13, 10, ..._thirty.skip(15)],
    ),
    (
      'servers added after the first in sight',
      [
        ..._thirty.take(11),
        for (var id = 40; id < 70; id++) id,
        ..._thirty.skip(11),
      ],
    ),
  ]) {
    testWidgets('$what leaves the server the keyboard is on in the window', (
      tester,
    ) async {
      final (:change, rescale: _) = await _pump(tester, three);
      await _scrollTo(tester, _autoHeight + _groupHeight + 10 * _rowHeight);
      final server = _name(3, 12);
      await focusInside(tester, find.text(server), deepest: true);
      // The keyboard is what spoke last.
      for (final key in [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowUp,
      ]) {
        await tester.sendKeyEvent(key);
        await pumpFrames(tester);
      }
      final place = _placeOf(tester, server);
      expect(_focusedPlace(tester), closeTo(place, 1));

      await change([three[0], _provider(3, servers: order), three[2]]);

      for (final move in [
        () async {},
        () => tabKey(tester),
        () => shiftTab(tester),
      ]) {
        await move();
        await pumpFrames(tester);
        expect(_placeOf(tester, server), closeTo(place, 0.01));
        expect(_focusedPlace(tester), closeTo(place, 1));
      }
    });
  }

  testWidgets('another scale keeps the first server in sight first', (
    tester,
  ) async {
    final table = await _pump(tester, three);
    await _scrollTo(tester, _autoHeight + _groupHeight + 10 * _rowHeight);
    await table.rescale(1.25);
    expect(
      _placeOf(tester, _name(3, 10)),
      closeTo((_headHeight + _rowHeight / 2) * 1.25, 0.5),
    );
  });
}
