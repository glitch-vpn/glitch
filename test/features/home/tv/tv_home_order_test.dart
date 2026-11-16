// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tv_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_home.dart';

import '../../../support/fake_vpn_service.dart';
import '../../../support/home_harness.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// K33: the list is by ping, and it holds still while the D-pad is in it.

const _down = LogicalKeyboardKey.arrowDown;
const _right = LogicalKeyboardKey.arrowRight;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a ping that lands does not move the row the D-pad is on', (
    tester,
  ) async {
    final updates = StreamController<List<ProviderWithServers>>.broadcast();
    addTearDown(updates.close);
    final groups = tvGroups();
    await pumpHome(
      tester,
      root: TvShell(
        destinations: ShellDestination.of(ShellMode.television),
        selected: ShellDestination.home,
        onSelected: (_) {},
        home: TvHome(
          destinations: ShellDestination.of(ShellMode.television),
          selected: ShellDestination.home,
          onSelected: (_) {},
          onAddConfig: () {},
          animateMascot: false,
          mascotSeed: 11,
        ),
        body: const SizedBox.shrink(),
      ),
      mode: ShellMode.television,
      overrides: [
        ...homeOverrides(
          db: inMemoryStore(),
          vpn: FakeVpnService(),
          groupsStream: updates.stream,
          subscriptions: tvSubscriptions(),
        ),
        homeControllerProvider.overrideWith(
          () => SelectedHomeController(const SelectedBalancer(2)),
        ),
      ],
    );
    updates.add(groups);
    await pumpFrames(tester);
    await pressKeys(tester, [_right, _down, _down, _down, _down]);
    await settleTv(tester);
    final focused = focusedSpot();
    expect(focused, TvSpot(TvZone.server, 13).toString());
    final before = tester.getTopLeft(find.text('Amsterdam 3'));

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
    await settleTv(tester);

    expect(focusedSpot(), focused);
    expect(tester.getTopLeft(find.text('Amsterdam 3')), before);
  });
}
