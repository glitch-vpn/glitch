// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_country_column.dart';

import '../../support/fixtures.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';

// Where the servers of Home's List stand on the desktop and on the tablet when
// they change under somebody who has scrolled to one. The phone's are in
// play_home_held_head_test.dart, the Table's in servers_table_place_test.dart.

const _countries = ['nl', 'de', 'fi', 'pl', 'se', 'fr'];
final _sixty = [for (var id = 1; id <= 60; id++) id];

/// Sixty servers, ten to a country, in the order the ping gives [ids].
ProviderWithServers _provider(
  List<int> ids, {
  int id = 2,
  String name = 'Example VPN',
  bool oneCountry = false,
}) => ProviderWithServers(
  provider: subscriptionProvider(id, name, lastUsedAt: DateTime(2026, 7, 19)),
  servers: [
    for (final (rank, server) in ids.indexed)
      savedServer(
        id * 1000 + server,
        '$name $server',
        providerId: id,
        countryCode: _countries[oneCountry ? 0 : (server - 1) ~/ 10],
      ).copyWith(
        rawLink: xrayCarriedLink('vless', 'node-$id-$server'),
        lastPingMs: Value(40 + rank),
      ),
  ],
);

typedef _Change = Future<void> Function(List<int> ids);

Future<_Change> _pump(
  WidgetTester tester,
  ShellMode mode, {
  Size? size,
  bool oneCountry = false,
}) async {
  final groups = StreamController<List<ProviderWithServers>>();
  addTearDown(groups.close);
  List<ProviderWithServers> stored(List<int> ids) => [
    _provider(ids, oneCountry: oneCountry),
    _provider(_sixty, id: 3, name: 'Second VPN'),
  ];
  groups.add(stored(_sixty));
  await pumpPlayHome(
    tester,
    mode: mode,
    size: size,
    groups: stored(_sixty),
    groupsStream: groups.stream,
    selection: const SelectedBalancer(ProviderGroupKey(2)),
  );
  return (ids) async {
    groups.add(stored(ids));
    // The stream's event, then the one frame that draws it.
    await tester.pump();
    await tester.pump();
  };
}

ScrollPosition _list(WidgetTester tester) =>
    Scrollable.of(tester.element(find.byType(ServerChoiceRow).first)).position;

double _viewTop(WidgetTester tester) =>
    tester
        .getTopLeft(
          find
              .ancestor(
                of: find.byType(ServerChoiceRow).first,
                matching: find.byType(CustomScrollView),
              )
              .first,
        )
        .dy;

Future<void> _scrollTo(WidgetTester tester, double offset) async {
  _list(tester).jumpTo(offset);
  await pumpFrames(tester);
}

/// The servers on screen, from the first with anything of its row under the
/// head of its country, and where they stand.
List<({String name, double top})> _inSight(WidgetTester tester) {
  final heads = find.byType(CountryHead).hitTestable().evaluate();
  final covered =
      heads.isEmpty
          ? _viewTop(tester)
          : heads
              .map((head) => tester.getRect(find.byWidget(head.widget)))
              .where((head) => head.top <= _viewTop(tester) + 0.01)
              .fold(_viewTop(tester), (foot, head) => head.bottom);
  return [
    for (final element in find.byType(ServerChoiceRow).evaluate())
      if (tester.getRect(find.byWidget(element.widget)) case final box
          when box.bottom > covered + 0.01)
        (name: (element.widget as ServerChoiceRow).name, top: box.top),
  ]..sort((a, b) => a.top.compareTo(b.top));
}

Finder _row(String server) => find.byWidgetPredicate(
  (row) => row is ServerChoiceRow && row.name == server,
);

double _topOf(WidgetTester tester, String server) =>
    tester.getTopLeft(_row(server)).dy;

/// The server whose row holds the focus.
String? _focused() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<ServerChoiceRow>()
        ?.name;

/// The sixty with two of them in each other's place.
List<int> _swapped(int one, int other) => [
  for (final id in _sixty)
    if (id == one) other else if (id == other) one else id,
];

/// The sixty with the last twenty standing after the first [at].
List<int> _lastTwentyAt(int at) => [
  ..._sixty.take(at),
  ..._sixty.skip(40),
  ..._sixty.take(40).skip(at),
];

int _numberOf(String server) => int.parse(server.split(' ').last);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(_countries);
  });

  for (final (name, mode, size, query) in [
    ('the desktop', ShellMode.desktopSimple, null, null),
    ("the desktop's search", ShellMode.desktopSimple, null, 'Example'),
    ('the tablet', ShellMode.tablet, null, null),
    ("the tablet's search", ShellMode.tablet, null, 'Example'),
    ('the tablet held upright', ShellMode.tablet, const Size(800, 1280), null),
  ]) {
    group('$name:', () {
      Future<_Change> pump(WidgetTester tester) async {
        final change = await _pump(tester, mode, size: size);
        if (query != null) {
          await tester.enterText(find.byType(EditableText).first, query);
          await pumpFrames(tester);
        }
        return change;
      }

      for (final offset in [1500.0, 1537.0, 1580.0]) {
        testWidgets('the first server in sight stays at $offset', (
          tester,
        ) async {
          final change = await pump(tester);
          await _scrollTo(tester, offset);
          final (name: first, :top) = _inSight(tester).first;

          Future<void> holds(String what, List<int> ids) async {
            await change(ids);
            expect(_topOf(tester, first), closeTo(top, 0.01), reason: what);
          }

          await holds('two removed above', _sixty.sublist(2));
          await holds('and added again', _sixty);

          await change(_sixty.reversed.toList());
          expect(
            _topOf(tester, 'Example VPN ${61 - _numberOf(first)}'),
            closeTo(top, 0.01),
            reason: 'a new order is seen in place',
          );
          await holds('and the old one', _sixty);
        });

        testWidgets('it goes and the ones after it stay at $offset', (
          tester,
        ) async {
          final change = await pump(tester);
          await _scrollTo(tester, offset);
          final [first, ...after] = _inSight(tester);

          await change([
            for (final id in _sixty)
              if (id != _numberOf(first.name)) id,
          ]);

          expect(
            _topOf(tester, after.first.name),
            closeTo(after.first.top, 0.01),
          );
          expect(_topOf(tester, after[1].name), closeTo(after[1].top, 0.01));
        });
      }

      testWidgets('at the top the new order shows from its first', (
        tester,
      ) async {
        final change = await pump(tester);
        await change(_sixty.reversed.toList());
        expect(_list(tester).pixels, 0);
        expect(_inSight(tester).first.name, 'Example VPN 60');
      });

      testWidgets('at the end the list stays at its end', (tester) async {
        final change = await pump(tester);
        await _scrollTo(tester, _list(tester).maxScrollExtent);
        await change(_sixty.sublist(0, 30));
        final list = _list(tester);
        expect(list.pixels, closeTo(list.maxScrollExtent, 0.01));
      });

      // What a search finds has no heads.
      if (mode == ShellMode.tablet && query == null) {
        testWidgets("a country's head holds as the list is pulled past its "
            'end', (tester) async {
          await pump(tester);
          await _scrollTo(tester, _list(tester).maxScrollExtent);
          double headTop() =>
              tester.getTopLeft(find.byType(CountryHead).first).dy;
          expect(headTop(), closeTo(_viewTop(tester), 0.01));
          await expectHeldWhilePulledUp(
            tester,
            at: tester.getCenter(
              find.byType(ServerChoiceRow).hitTestable().last,
            ),
            held: headTop,
          );
        });

        testWidgets('and as it is flung from its very end', (tester) async {
          await pump(tester);
          await _scrollTo(tester, _list(tester).maxScrollExtent);
          await expectHeldWhileFlung(
            tester,
            at: tester.getCenter(
              find.byType(ServerChoiceRow).hitTestable().last,
            ),
            offset: const Offset(0, -60),
            held: () => tester.getTopLeft(find.byType(CountryHead).first).dy,
          );
        });
      }

      testWidgets('the focus stays on its server', (tester) async {
        final change = await pump(tester);
        await _scrollTo(tester, 1500);
        final server = _inSight(tester)[2].name;
        await focusInside(tester, _row(server));
        expect(_focused(), server);
        for (final ids in [_sixty.sublist(2), _sixty.reversed.toList()]) {
          await change(ids);
          await pumpFrames(tester);
          expect(_focused(), server);
        }
      });
    });
  }

  for (final (name, mode, query) in [
    ('the desktop', ShellMode.desktopSimple, null),
    ("the desktop's search", ShellMode.desktopSimple, 'Example'),
    ('the tablet', ShellMode.tablet, null),
    ("the tablet's search", ShellMode.tablet, 'Example'),
  ]) {
    for (final (what, rowsAbove, order) in [
      // The first in sight and the fifth change ranks, the third keeps its.
      ('a ping of all', 10, _swapped(11, 15)),
      ('servers added after the first in sight', 10, _lastTwentyAt(11)),
      ('a ping of all at the top', 0, _lastTwentyAt(0)),
    ]) {
      testWidgets('$name: $what leaves the server the keyboard is on in the '
          'window', (tester) async {
        final change = await _pump(tester, mode, oneCountry: true);
        if (query != null) {
          await tester.enterText(find.byType(EditableText).first, query);
          await pumpFrames(tester);
        }
        final rowExtent =
            _topOf(tester, 'Example VPN 2') - _topOf(tester, 'Example VPN 1');
        await _scrollTo(tester, rowsAbove * rowExtent);
        final server = 'Example VPN ${rowsAbove + 3}';
        await focusInside(tester, _row(server));
        // The keyboard is what spoke last.
        for (final key in [
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.arrowUp,
        ]) {
          await tester.sendKeyEvent(key);
          await pumpFrames(tester);
        }
        expect(_focused(), server);
        final top = _topOf(tester, server);

        await change(order);

        final view = tester.getRect(
          find
              .ancestor(
                of: _row(server),
                matching: find.byType(CustomScrollView),
              )
              .first,
        );
        for (final move in [
          () async {},
          () => tabKey(tester),
          () => shiftTab(tester),
        ]) {
          await move();
          await pumpFrames(tester);
          expect(_focused(), server);
          final box = tester.getRect(_row(server));
          expect(box.bottom, lessThanOrEqualTo(view.bottom));
          if (order[rowsAbove + 2] == rowsAbove + 3) {
            expect(box.top, closeTo(top, 0.01));
          } else {
            // The list goes after it by as little as shows it whole.
            expect(view.bottom - box.bottom, lessThan(2 * rowExtent));
          }
        }
      });
    }
  }

  for (final mode in [ShellMode.desktopSimple, ShellMode.tablet]) {
    testWidgets('another query starts at its first result, $mode', (
      tester,
    ) async {
      await _pump(tester, mode);
      await tester.enterText(find.byType(EditableText).first, 'Exam');
      await pumpFrames(tester);
      await _scrollTo(tester, 900);
      await tester.enterText(find.byType(EditableText).first, 'Exampl');
      await pumpFrames(tester);
      expect(_list(tester).pixels, 0);
    });

    testWidgets('another provider opens at its top, $mode', (tester) async {
      await _pump(tester, mode);
      await _scrollTo(tester, 900);
      ProviderScope.containerOf(
        tester.element(find.byType(CountryServerList)),
      ).read(openProviderTileProvider.notifier).open(const ProviderGroupKey(3));
      await pumpFrames(tester);
      expect(_list(tester).pixels, 0);
      expect(_inSight(tester).first.name, 'Second VPN 1');
    });
  }

  testWidgets('the country lit is the one the list was left at', (
    tester,
  ) async {
    final change = await _pump(tester, ShellMode.tablet);
    await _scrollTo(tester, 1500);
    String? lit() =>
        tester
            .widget<TabletCountryColumn>(find.byType(TabletCountryColumn))
            .inView
            .value;
    final country = lit();
    await change([
      for (final id in _sixty)
        if (id > 10) id,
    ]);
    await pumpFrames(tester);
    expect(lit(), country);
  });

  testWidgets('a country that ranks last in a ping leaves the list where it '
      'stands, and the one there now is lit', (tester) async {
    final change = await _pump(tester, ShellMode.tablet);
    await _scrollTo(tester, 1500);
    final offset = _list(tester).pixels;
    final first = _numberOf(_inSight(tester).first.name);
    final country = (first - 1) ~/ 10;
    await change([
      for (final id in _sixty)
        if ((id - 1) ~/ 10 != country) id,
      for (final id in _sixty)
        if ((id - 1) ~/ 10 == country) id,
    ]);
    await pumpFrames(tester);
    expect(_list(tester).pixels, offset);
    expect(_numberOf(_inSight(tester).first.name), first + 10);
    expect(
      tester
          .widget<TabletCountryColumn>(find.byType(TabletCountryColumn))
          .inView
          .value,
      _countries[country + 1],
    );
  });

  testWidgets('another scale keeps the first server in sight first', (
    tester,
  ) async {
    await _pump(tester, ShellMode.desktopSimple);
    await _scrollTo(tester, 1500);
    final first = _inSight(tester).first.name;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pump();
    expect(_inSight(tester).first.name, first);
  });
}
