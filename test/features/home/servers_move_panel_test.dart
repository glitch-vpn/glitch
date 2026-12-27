// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/presentation/provider_pick_sheet.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/painted_top.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

// How the servers of the sheet, the drawer and their searches change places.

/// The bodies that list servers over a shell.
enum _List {
  servers,
  search,
  providerPick;

  bool get isSearched => this != servers;

  Widget body(ValueChanged<SavedServer?> onPicked) => switch (this) {
    servers => ServerChoiceBody(
      group: const ProviderGroupKey(2),
      onShare: (_) {},
      onSendToTv: (_) {},
      onPicked: () => onPicked(null),
    ),
    search => ProviderChoiceBody(
      onOpen: (_) {},
      onDetails: (_) {},
      onShare: (_) {},
      onSendToTv: (_) {},
      onPicked: () => onPicked(null),
    ),
    providerPick => ProviderPickBody(onPicked: () => onPicked(null)),
  };
}

ProviderWithServers _provider(int id, Map<int, int> pings) =>
    ProviderWithServers(
      provider: subscriptionProvider(
        id,
        'Provider $id',
        lastUsedAt: DateTime(2026, 7, 20 - id),
      ),
      servers: [
        for (final MapEntry(key: server, value: ping) in pings.entries)
          savedServer(
            server,
            'Node $server',
            providerId: id,
            countryCode: 'nl',
          ).copyWith(
            rawLink: xrayCarriedLink('vless', 'node-$server'),
            lastPingMs: Value(ping),
          ),
      ],
    );

typedef _Panel =
    ({
      Future<void> Function(List<ProviderWithServers> groups) change,
      int Function() picked,
    });

Future<_Panel> _pump(
  WidgetTester tester,
  _List list,
  List<ProviderWithServers> groups, {
  ShellMode mode = ShellMode.mobile,
  bool reduceMotion = false,
}) async {
  final updates = StreamController<List<ProviderWithServers>>();
  addTearDown(updates.close);
  updates.add(groups);
  await pumpPanelHost(
    tester,
    mode: mode,
    reduceMotion: reduceMotion,
    overrides: homeOverrides(
      vpn: FakeVpnService(),
      groupsStream: updates.stream,
    ),
  );
  var picked = 0;
  await showPanelOverHost(
    tester,
    settle: false,
    builder:
        (_) => GlitchPanelContent.slivers(
          title: 'Servers',
          focusesField: false,
          slivers: [list.body((_) => picked++)],
        ),
  );
  await pumpFrames(tester);
  if (list.isSearched) {
    await tester.enterText(find.byType(EditableText), 'node');
    await pumpFrames(tester);
  }
  return (
    change: (List<ProviderWithServers> groups) async {
      updates.add(groups);
      await tester.pump();
      await tester.pump();
    },
    picked: () => picked,
  );
}

Finder _row(int server) => find.byWidgetPredicate(
  (row) => row is ServerChoiceRow && row.name == 'Node $server',
  skipOffstage: false,
);

double _laidTop(WidgetTester tester, int server) =>
    tester.getTopLeft(_row(server)).dy;

/// Servers 1 to [count] as they stand, then the first of them last.
Map<int, int> _ranked(int count) => {
  for (var server = 1; server <= count; server++) server: 40 + server,
};
Map<int, int> _firstLast(int count) => {..._ranked(count), 1: 900};

void main() {
  setUpAll(loadAppFonts);

  for (final list in _List.values) {
    testWidgets('the servers go to their places, and a press meanwhile chooses '
        'none, ${list.name}', (tester) async {
      final panel = await _pump(tester, list, [_provider(2, _ranked(4))]);
      final first = tester.getCenter(_row(1));
      final painted = paintedTop(tester, _row(2));

      await panel.change([_provider(2, _firstLast(4))]);
      expect(_laidTop(tester, 2), lessThan(_laidTop(tester, 1)));
      expect(paintedTop(tester, _row(2)), closeTo(painted, 0.5));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(paintedTop(tester, _row(2)), lessThan(painted - 5));

      await tester.tapAt(first);
      await pumpFrames(tester);
      expect(panel.picked(), 0);

      await tester.tapAt(first);
      await pumpFrames(tester);
      expect(panel.picked(), 1);
    });

    testWidgets("with the app's Reduce motion they change at once, and a press "
        'chooses none, ${list.name}', (tester) async {
      final panel = await _pump(tester, list, [
        _provider(2, _ranked(4)),
      ], reduceMotion: true);
      final first = tester.getCenter(_row(1));
      final painted = paintedTop(tester, _row(2));

      await panel.change([_provider(2, _firstLast(4))]);
      expect(paintedTop(tester, _row(2)), lessThan(painted - 5));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(first);
      await pumpFrames(tester);
      expect(panel.picked(), 0);
    });
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    for (final list in _List.values) {
      if (list == _List.providerPick && mode != ShellMode.mobile) continue;
      testWidgets(
        'the server with the keyboard stays in sight as it goes last, '
        '${list.name}, $mode',
        (tester) async {
          final panel = await _pump(tester, list, [
            _provider(2, _ranked(40)),
          ], mode: mode);
          Focus.of(
            tester.element(
              find.descendant(of: _row(1), matching: find.text('Node 1')),
            ),
          ).requestFocus();
          await pumpFrames(tester);
          GlitchFocusVisibility.instance.showAlways();
          final focused = FocusManager.instance.primaryFocus;

          await panel.change([_provider(2, _firstLast(40))]);
          await pumpFrames(tester);
          expect(FocusManager.instance.primaryFocus, focused);
          expect(_row(1).hitTestable(), findsOneWidget);
        },
      );
    }
  }

  testWidgets('a search over two providers ranks what it lists as one', (
    tester,
  ) async {
    final panel = await _pump(tester, _List.search, [
      _provider(2, const {1: 50, 2: 60}),
      _provider(3, const {3: 70, 4: 80}),
    ]);

    await panel.change([
      _provider(2, const {1: 900, 2: 60}),
      _provider(3, const {3: 20, 4: 80}),
    ]);
    await pumpFrames(tester);
    final order = [1, 2, 3, 4]..sort(
      (one, other) => _laidTop(tester, one).compareTo(_laidTop(tester, other)),
    );
    expect(order, [3, 2, 4, 1]);
  });
}
