// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';

import '../../../support/fake_vpn_service.dart';
import '../../../support/fixtures.dart';
import '../../../support/home_harness.dart';
import '../../../support/painted_top.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// K33: the list is by ping, and it holds still while the D-pad is in it.

const _down = LogicalKeyboardKey.arrowDown;
const _right = LogicalKeyboardKey.arrowRight;

void main() {
  setUpAll(loadAppFonts);

  Future<String?> moveFocusedServer(WidgetTester tester) async {
    final updates = StreamController<List<ProviderWithServers>>.broadcast();
    addTearDown(updates.close);
    final groups = homeGroups();
    await pumpHome(
      tester,
      root: tvShell(),
      mode: ShellMode.television,
      overrides: [
        ...homeOverrides(
          db: await storeForServerPicks(groups),
          vpn: FakeVpnService(),
          groupsStream: updates.stream,
          subscriptions: homeSubscriptions(),
        ),
        homeControllerProvider.overrideWith(
          () => SelectedHomeController(SelectedBalancer.ofProvider(2)),
        ),
      ],
    );
    updates.add(groups);
    await pumpFrames(tester);
    await pressKeys(tester, [_right, _down, _down, _down, _down]);
    await settleTv(tester);
    final focused = focusedSpot();
    expect(focused, TvSpot(TvZone.server, 13).toString());
    final before = paintedTop(tester, find.text('Amsterdam 2'));
    updates.add([
      ProviderWithServers(
        provider: groups.first.provider,
        servers: [
          for (final server in groups.first.servers)
            server.id == 13
                ? server.copyWith(lastPingMs: const Value(900))
                : server,
        ],
      ),
      ...groups.skip(1),
    ]);
    await tester.pump();
    await tester.pump();
    expect(
      paintedTop(tester, find.text('Amsterdam 2', skipOffstage: false)),
      closeTo(before, 0.5),
    );
    return focused;
  }

  for (final key in serverActivationKeys) {
    testWidgets('${key.debugName} picks only the moving focused server', (
      tester,
    ) async {
      await moveFocusedServer(tester);
      await expectMovingServerPick(tester, key, 13);
    });
  }

  testWidgets('the ring goes with its server to a new order', (tester) async {
    final focused = await moveFocusedServer(tester);
    await settleTv(tester);
    expect(focusedSpot(), focused);
    expect(find.text('Amsterdam 3').hitTestable(), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Amsterdam 3')).dy,
      greaterThan(tester.getTopLeft(find.text('Amsterdam 2')).dy),
    );
  });

  const countries = ['nl', 'de', 'fi'];

  /// 33 servers of three countries, of which nl goes from first to last where
  /// [nlFirst] is false, as Node 1 does in it.
  ProviderWithServers many({required bool nlFirst}) => ProviderWithServers(
    provider: homeGroups().first.provider,
    servers: [
      for (final (place, code) in countries.indexed)
        for (var row = 1; row <= 11; row++)
          savedServer(
            place * 11 + row,
            'Node ${place * 11 + row}',
            providerId: 2,
            countryCode: code,
          ).copyWith(
            lastPingMs: Value(
              nlFirst || place > 0
                  ? 100 + place * 20 + row
                  : row == 1
                  ? 900
                  : 500 + row,
            ),
          ),
    ],
  );

  Future<void Function(ProviderWithServers)> pumpMany(
    WidgetTester tester,
  ) async {
    final updates = StreamController<List<ProviderWithServers>>.broadcast();
    addTearDown(updates.close);
    await pumpHomeOver(
      tester,
      groups: [many(nlFirst: true)],
      groupsStream: updates.stream,
    );
    void show(ProviderWithServers provider) => updates.add([provider]);
    show(many(nlFirst: true));
    await pumpFrames(tester);
    return show;
  }

  testWidgets('the ring stays on a server that goes from first to last of 33', (
    tester,
  ) async {
    final show = await pumpMany(tester);
    await downTo(tester, TvSpot(TvZone.server, 1).toString());
    await settleTv(tester);

    show(many(nlFirst: false));
    await settleTv(tester);
    expect(focusedSpot(), TvSpot(TvZone.server, 1).toString());
    expectFocusOnScreen();
    expect(find.text('Node 1').hitTestable(), findsOneWidget);
  });

  testWidgets('the list goes with the marked country to its new place', (
    tester,
  ) async {
    final show = await pumpMany(tester);
    await downTo(tester, TvSpot(TvZone.server, 1).toString());
    await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
    await settleTv(tester);
    final focused = TvSpot(TvZone.country, 'nl').toString();
    expect(focusedSpot(), focused);

    show(many(nlFirst: false));
    await settleTv(tester);
    expect(focusedSpot(), focused);
    expectFocusOnScreen();
    expect(find.text('Node 2').hitTestable(), findsOneWidget);
    expect(find.text('Node 12').hitTestable(), findsNothing);
  });
}
