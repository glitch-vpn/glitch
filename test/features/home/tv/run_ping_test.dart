// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/badges/server_ping_badge.dart';
import 'package:glitch/core/ui/tv_focus.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/tv/tv_server_list.dart';

import '../../../support/fixtures.dart';
import '../../../support/pump_screen.dart';

TvListActions _actions() => TvListActions(
  onKeyEvent: (_, _) => KeyEventResult.ignored,
  onPickServer: (_) {},
  onToggleFavourite: (_) {},
  onPingServer: (_) {},
  onEnterCountry: (_) {},
  longOk: TvLongPress(),
  onRename: (_) {},
  onEditConfig: (_) {},
  onShare: (_) {},
  onDelete: (_) {},
  onMenuChanged: (_, _) {},
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a television server row shows the run\'s ping before the '
      'store is written', (tester) async {
    final hub = TvFocusHub();
    addTearDown(hub.dispose);
    final server = savedServer(8, 'Amsterdam');

    await pumpScreen(
      tester,
      Center(
        child: SizedBox(
          width: 600,
          height: 80,
          child: TvServerRow(
            server: server,
            hub: hub,
            actions: _actions(),
            selected: false,
            live: false,
            pinging: false,
            pendingPing: false,
            own: false,
            lifted: false,
            listHeld: false,
          ),
        ),
      ),
      mode: ShellMode.television,
      tickersEnabled: true,
    );

    ProviderScope.containerOf(tester.element(find.byType(ServerPingBadge)))
        .read(unstoredPingsProvider.notifier)
        .add([ServerPing(serverId: server.id, alive: true, delayMs: 64)]);
    await tester.pump();

    expect(find.text('64ms'), findsOneWidget);
  });
}
