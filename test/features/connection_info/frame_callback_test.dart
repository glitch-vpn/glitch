// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/features/connection_info/application/inspector_recording.dart';
import 'package:glitch/features/connection_info/application/logs_controller.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/provider_container.dart';

/// A golden never closes the screen between a line and the next frame, so it
/// cannot see a frame callback left behind.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('closing without a frame leaves no callback', (tester) async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final vpn = FakeVpnService();
    final container = makeContainer(db, overrides: inspectorOverrides(vpn));
    container.listen(logsControllerProvider, (_, _) {});
    await container.read(inspectorRecordingProvider.notifier).start();
    container.listen(inspectorRecordingProvider, (_, _) {});

    vpn.emitLog(
      VpnLog(
        at: DateTime.utc(2026, 11, 11, 12, 47, 4),
        level: VpnLogLevel.info,
        component: 'proxy',
        message: 'one line',
      ),
    );
    vpn.emitConnection(connectionEvent(millisecond: 0, host: 'a.example'));
    // Elapses nothing, so the lines arrive and the frame callback stays pending.
    await tester.binding.delayed(Duration.zero);

    expect(SchedulerBinding.instance.transientCallbackCount, greaterThan(0));
    container.dispose();
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });
}
