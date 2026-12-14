// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/features/connection_info/application/logs_controller.dart';
import 'package:glitch/features/connection_info/presentation/logs_view.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';

/// A golden shows the rows, so it cannot see a paused search rebuilt when
/// another line arrives.
void main() {
  setUpAll(loadAppFonts);

  VpnLog line(String message) => VpnLog(
    at: DateTime.utc(2026, 11, 11, 12, 47, 4),
    level: VpnLogLevel.info,
    component: 'proxy',
    message: message,
  );

  testWidgets('a paused search keeps its rows when another line arrives', (
    tester,
  ) async {
    final vpn = FakeVpnService()..loggedLines.add(line('kept line'));
    await pumpScreen(
      tester,
      const LogsView(),
      mode: ShellMode.desktopAdvanced,
      overrides: inspectorOverrides(vpn),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LogsView)),
    );
    final logs = container.read(logsControllerProvider.notifier);
    logs.setQuery('kept');
    logs.togglePause();
    await tester.pump();

    Padding tablePadding() =>
        tester
            .widgetList<Padding>(
              find.ancestor(
                of: find.byType(LogsTableHead),
                matching: find.byType(Padding),
              ),
            )
            .first;
    final padding = tablePadding();
    vpn.emitLog(line('later line'));
    await tester.pump(Duration.zero);

    expect(identical(tablePadding(), padding), isTrue);
  });
}
