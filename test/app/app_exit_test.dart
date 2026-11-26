// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/app_exit.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_recording.dart';

import '../support/fake_vpn_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('leaving stops a running recording, then closes the app', () async {
    final vpn = FakeVpnService();
    final container = ProviderContainer(
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    addTearDown(container.dispose);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final order = <String>[];
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') {
        order.add('pop ${vpn.inspectorSwitches}');
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await container.read(inspectorRecordingProvider.notifier).start();

    await container.read(appExitProvider)();

    expect(
      container.read(inspectorRecordingProvider).phase,
      RecordingPhase.stopped,
    );
    expect(order, ['pop [true, false]']);
  });
}
