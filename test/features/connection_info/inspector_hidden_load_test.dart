// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/vpn/vpn_service.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the app hidden while the core loads keeps the inspector off', () async {
    final initialization = Completer<void>();
    final switches = <bool>[];
    final service = VpnService(
      initializeCore: () => initialization.future,
      setConnectionInspector: (on) async => switches.add(on),
      setLogsVerbosity: (_) async {},
    );
    final container = ProviderContainer(
      overrides: [vpnServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);
    final binding = TestWidgetsFlutterBinding.instance;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    final subscription = container.listen(
      inspectorControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await Future<void>.delayed(Duration.zero);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    initialization.complete();
    for (var turn = 0; turn < 5; turn++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(switches.where((on) => on), isEmpty);

    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(switches.last, isTrue);
  });
}
