// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/vpn/record_redaction.dart' show inspectorCapacity;
import 'package:glitch/features/connection_info/application/inspector_recording.dart';
import 'package:glitch/features/connection_info/application/logs_controller.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/provider_container.dart';
import '../../support/settle_recorded_frame.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeVpnService vpn;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
  });
  tearDown(() => db.close());

  test(
    'Logs and the inspector keep to their caps while their listeners are paused',
    () async {
      final container = makeContainer(db, overrides: inspectorOverrides(vpn));
      final logs = container.listen(logsControllerProvider, (_, _) {});
      final inspector = container.listen(inspectorRecordingProvider, (_, _) {});
      await container.read(inspectorRecordingProvider.notifier).start();
      await settleRecordedFrame();

      logs.pause();
      inspector.pause();
      for (var index = 0; index < 5 * LogsController.capacity; index++) {
        vpn.emitLog(
          VpnLog(
            at: DateTime.utc(2026, 11, 14),
            level: VpnLogLevel.info,
            component: 'proxy',
            message: 'line $index',
          ),
        );
      }
      for (var index = 0; index < 3 * inspectorCapacity; index++) {
        vpn.emitConnection(
          VpnConnEvent(
            engine: 'xray',
            src: '10.0.0.2:5000',
            status: 'accepted',
            network: 'tcp',
            host: 'host$index.example',
            port: '443',
            inbound: 'tun',
            outbound: 'proxy',
            rule: '',
            at: DateTime.utc(2026, 11, 14),
          ),
        );
      }
      await settleRecordedFrame();
      logs.resume();
      inspector.resume();
      await settleRecordedFrame();

      expect(
        container.read(logsControllerProvider).buffer,
        hasLength(LogsController.capacity),
      );
      expect(
        container.read(inspectorRecordingProvider).records,
        hasLength(inspectorCapacity),
      );
    },
  );
}
