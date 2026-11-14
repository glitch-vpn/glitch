// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/side_rail.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/presentation/servers_table.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tab_order.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the advanced home finishes its table before its details', (
    tester,
  ) async {
    await pumpHome(
      tester,
      mode: ShellMode.desktopAdvanced,
      overrides: homeOverrides(
        db: inMemoryStore(),
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A'), savedServer(2, 'B')],
          ),
        ],
      ),
    );

    final stops =
        (await tabRound(
          tester,
        )).where((stop) => stop.elementOf<GlitchSideRail>() == null).toList();

    final owners = [
      for (final stop in stops)
        stop.elementOf<ServersTable>() != null
            ? 'table'
            : stop.elementOf<ConnectButton>() != null
            ? 'details'
            : 'other',
    ];
    expect(owners.toSet(), containsAll(['table', 'details']));
    expectEachOwnerFinished(owners);

    expectContainedStopsFollow([
      for (final stop in stops)
        if (stop.elementOf<ServersTable>() != null) stop,
    ]);
  });
  testWidgets("the table's search field is its first stop, both ways, "
      'wherever the table is scrolled', (tester) async {
    await pumpHome(
      tester,
      mode: ShellMode.desktopAdvanced,
      overrides: homeOverrides(
        db: inMemoryStore(),
        vpn: FakeVpnService(),
        groups: [
          for (var group = 0; group < 12; group++)
            ProviderWithServers(
              provider: subscriptionProvider(group + 2, 'P$group'),
              servers: [
                for (var index = 1; index <= 2; index++)
                  savedServer(
                    group * 2 + index,
                    'S${group * 2 + index}',
                    providerId: group + 2,
                  ),
              ],
            ),
        ],
      ),
    );

    final round = await tabRound(tester, limit: 300);
    final stops = [
      for (final stop in round)
        if (stop.elementOf<GlitchSideRail>() == null &&
            stop.elementOf<ServersTable>() != null)
          stop,
    ];
    bool isSearch(TabStop stop) =>
        stop.node.context?.widget is Focus &&
        stop.node.context!.findAncestorWidgetOfExactType<GlitchField>() != null;

    expect(
      isSearch(stops.first),
      isTrue,
      reason: 'the first stop of the table',
    );
    final search = stops.first.node;
    final lastRailStop = round.lastWhere(
      (stop) => stop.elementOf<GlitchSideRail>() != null,
    );

    Future<void> press({required bool backward}) async {
      if (backward) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (backward) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await pumpFrames(tester, frames: 3);
    }

    final body = find.descendant(
      of: find.byType(ServersTable),
      matching: find.byType(SingleChildScrollView),
    );
    for (final offset in [0.0, 400.0, 100000.0]) {
      final position =
          tester
              .state<ScrollableState>(
                find.descendant(of: body, matching: find.byType(Scrollable)),
              )
              .position;
      position.jumpTo(offset.clamp(0, position.maxScrollExtent));
      await pumpFrames(tester, frames: 3);

      lastRailStop.node.requestFocus();
      await pumpFrames(tester, frames: 3);
      await press(backward: false);
      expect(
        FocusManager.instance.primaryFocus,
        search,
        reason: 'Tab from the rail, scrolled by $offset',
      );

      await press(backward: false);
      await press(backward: true);
      expect(
        FocusManager.instance.primaryFocus,
        search,
        reason: 'Shift+Tab from the row after the search, scrolled by $offset',
      );
    }
  });

  for (final backward in [false, true]) {
    testWidgets(
      '${backward ? 'Shift+Tab' : 'Tab'} reaches every row of a table of many groups',
      (tester) async {
        const groupCount = 30;
        const count = groupCount * 2;
        await pumpHome(
          tester,
          mode: ShellMode.desktopAdvanced,
          overrides: homeOverrides(
            db: inMemoryStore(),
            vpn: FakeVpnService(),
            groups: [
              for (var group = 0; group < groupCount; group++)
                ProviderWithServers(
                  provider: subscriptionProvider(group + 2, 'P$group'),
                  servers: [
                    for (var index = 1; index <= 2; index++)
                      savedServer(
                        group * 2 + index,
                        'S${group * 2 + index}',
                        providerId: group + 2,
                      ),
                  ],
                ),
            ],
          ),
        );

        final reached = <String>{};
        for (var press = 0; press < groupCount * 12; press++) {
          if (backward) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          if (backward) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
          await pumpFrames(tester, frames: 3);
          final focused = FocusManager.instance.primaryFocus?.rect;
          if (focused == null) continue;
          for (final text
              in find.textContaining(RegExp(r'^S\d+$')).evaluate()) {
            final name = (text.widget as Text).data!;
            if (focused.contains(tester.getCenter(find.text(name)))) {
              reached.add(name);
            }
          }
        }

        expect(reached, containsAll(['S1', 'S$count']));
        expect(reached, hasLength(count));
      },
    );
  }
}
