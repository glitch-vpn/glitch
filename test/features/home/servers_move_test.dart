// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/row_order_hold.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';

import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/painted_top.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';

// How the servers of Home's List go to their places when a ping of all ends.

const _countries = ['nl', 'de', 'fi'];

ProviderWithServers _provider(List<int> ids) => ProviderWithServers(
  provider: subscriptionProvider(
    2,
    'Example VPN',
    lastUsedAt: DateTime(2026, 7, 19),
  ),
  servers: [
    for (final (rank, server) in ids.indexed)
      savedServer(
        server,
        'Node $server',
        providerId: 2,
        countryCode: _countries[(server - 1) ~/ 8],
      ).copyWith(
        rawLink: xrayCarriedLink('vless', 'node-$server'),
        lastPingMs: Value(40 + rank),
      ),
  ],
);

final _ranked = [for (var id = 1; id <= 24; id++) id];

/// The second country takes the first place, and its last server the first in it.
final _pinged = [
  ..._ranked.sublist(8, 16).reversed,
  ..._ranked.take(8),
  ..._ranked.skip(16),
];

Future<Future<void> Function(List<int>)> _pump(
  WidgetTester tester,
  ShellMode mode, {
  bool reduceMotion = false,
}) async {
  final groups = StreamController<List<ProviderWithServers>>();
  addTearDown(groups.close);
  final initial = [_provider(_ranked)];
  groups.add(initial);
  await pumpPlayHome(
    tester,
    mode: mode,
    reduceMotion: reduceMotion,
    groups: initial,
    db: await storeForServerPicks(initial),
    groupsStream: groups.stream,
    selection: const SelectedBalancer(ProviderGroupKey(2)),
  );
  return (ids) async {
    groups.add([_provider(ids)]);
    await tester.pump();
    await tester.pump();
  };
}

Finder _row(int server) => find.byWidgetPredicate(
  (row) => row is ServerChoiceRow && row.name == 'Node $server',
  // One on its way out of the view is laid out elsewhere.
  skipOffstage: false,
);

double _paintedTop(WidgetTester tester, int server) =>
    paintedTop(tester, _row(server));

HomeController _home(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(HomeShell)),
).read(homeControllerProvider.notifier);

void _set(WidgetTester tester, HomeState Function(HomeState home) change) {
  final home = _home(tester);
  // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
  home.state = change(home.state);
}

void main() {
  for (final mode in [
    ShellMode.mobile,
    ShellMode.tablet,
    ShellMode.desktopSimple,
  ]) {
    for (final key in serverActivationKeys) {
      testWidgets(
        '${key.debugName} picks only the moving focused server, $mode',
        (tester) async {
          final change = await _pump(tester, mode);
          await focusInside(tester, find.text('Node 1'), deepest: true);
          await pumpFrames(tester);
          await change([2, 3, 1, ..._ranked.skip(3)]);
          await expectMovingServerPick(tester, key, 1);
        },
      );
    }

    testWidgets('the servers go to their places with their countries, $mode', (
      tester,
    ) async {
      final change = await _pump(tester, mode);
      final before = _paintedTop(tester, 1);
      final laidBefore = tester.getTopLeft(_row(1)).dy;

      await change(_pinged);
      expect(tester.getTopLeft(_row(16)).dy, closeTo(laidBefore, 0.5));
      expect(_paintedTop(tester, 1), closeTo(before, 0.5));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_paintedTop(tester, 16), greaterThan(before + 5));
      await tester.pump(const Duration(milliseconds: 201));
      expect(_paintedTop(tester, 16), closeTo(before, 0.5));
    });

    testWidgets('a finger that is down keeps the server it is on, $mode', (
      tester,
    ) async {
      final change = await _pump(tester, mode);
      final top = tester.getTopLeft(_row(1)).dy;
      final finger = await tester.startGesture(tester.getCenter(_row(1)));

      await change(_pinged);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getTopLeft(_row(1)).dy, closeTo(top, 0.5));

      await finger.cancel();
      await tester.pump();
      await tester.pump();
      expect(tester.getTopLeft(_row(16)).dy, closeTo(top, 0.5));
      await pumpFrames(tester);
    });

    testWidgets("a server's open menu keeps the order until it closes, $mode", (
      tester,
    ) async {
      final change = await _pump(tester, mode);
      final top = tester.getTopLeft(_row(1)).dy;
      if (mode == ShellMode.desktopSimple) {
        await tester.tapAt(
          tester.getCenter(_row(1)),
          buttons: kSecondaryMouseButton,
        );
      } else {
        await tester.longPress(_row(1));
      }
      await pumpFrames(tester);
      expect(RowOrderHold.instance.isHeld, isTrue);

      await change(_pinged);
      await pumpFrames(tester);
      expect(tester.getTopLeft(_row(1)).dy, closeTo(top, 0.5));

      await tester.tapAt(const Offset(2, 2));
      await pumpFrames(tester);
      expect(tester.getTopLeft(_row(16)).dy, closeTo(top, 0.5));
    });

    testWidgets('the order that a finger held moves as it is let go, and a '
        'press right after chooses none, $mode', (tester) async {
      final change = await _pump(tester, mode);
      final place = tester.getCenter(_row(1));
      final painted = _paintedTop(tester, 1);
      final finger = await tester.startGesture(place);
      await change(_pinged);
      await tester.pump(const Duration(milliseconds: 50));

      await finger.cancel();
      await tester.pump();
      await tester.pump();
      final chosen = _home(tester).state.selection;
      expect(_paintedTop(tester, 1), closeTo(painted, 0.5));
      expect(_paintedTop(tester, 16), greaterThan(painted + 5));

      await tester.tapAt(place);
      await pumpFrames(tester);
      expect(_home(tester).state.selection, chosen);
      await tester.tapAt(place);
      await pumpFrames(tester);
      expect(
        _home(tester).state.selection,
        isA<SelectedServer>().having((it) => it.serverId, 'server', 16),
      );
    });

    testWidgets('a server checked alone during a ping of all does not hold the '
        'order that comes at its end, $mode', (tester) async {
      final change = await _pump(tester, mode);
      final top = tester.getTopLeft(_row(1)).dy;
      const group = ProviderGroupKey(2);
      _set(tester, (home) => home.copyWith(pinging: {group}));
      await tester.pump();
      _set(tester, (home) => home.copyWith(pingingServers: {1}));
      await tester.pump();
      _set(tester, (home) => home.copyWith(pinging: {}));
      await change(_pinged);
      expect(tester.getTopLeft(_row(16)).dy, closeTo(top, 0.5));
      await pumpFrames(tester);
    });

    testWidgets("with the app's Reduce motion they change at once, $mode", (
      tester,
    ) async {
      final change = await _pump(tester, mode, reduceMotion: true);
      final top = _paintedTop(tester, 1);
      await change(_pinged);
      expect(_paintedTop(tester, 16), closeTo(top, 0.5));
    });
  }

  testWidgets('the list stands where it was scrolled as countries of another '
      'size change places', (tester) async {
    CountryListLayout layout(List<int> sizes) {
      var id = 0;
      return CountryListLayout(
        countries: [
          for (final size in sizes)
            CountryServers(
              code: size == 10 ? 'nl' : 'de',
              name: '$size',
              servers: [
                for (var row = 0; row < size; row++)
                  savedServer(size * 100 + row, 'Node ${id++}'),
              ],
            ),
        ],
        scale: 1,
        rowHeight: 56,
        headHeight: 32,
      );
    }

    expect(
      layout([
        2,
        10,
      ]).offsetFrom(layout([10, 2]), 250, viewport: 400, headsHold: true),
      250,
    );
  });
}
