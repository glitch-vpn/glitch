// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/provider_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeVpnService vpn;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService()..reportsSteps = true;
    container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    container.read(homeControllerProvider);
    final active = container.read(activeConnectionProvider);
    await active.started(const [1]);
    active.settled();
    vpn.emit(VpnStatus.connected);
  });

  Future<bool> leftUp() async =>
      (await container.read(settingsRepositoryProvider).read()).tunnelLeftUp;

  test('a drop leaves the fact', () async {
    vpn.emit(VpnStatus.disconnected);
    await pumpEventQueue();

    expect(await leftUp(), isTrue);
    expect(
      container.read(activeConnectionProvider).disconnectedByHand,
      isFalse,
    );
  });

  test('quitting clears the fact', () async {
    await vpn.stopForQuit(Future.value(const Ok(null)));
    await pumpEventQueue();

    expect(await leftUp(), isFalse);
  });

  test('Windows ending the session leaves the fact', () async {
    await vpn.stopForEndSession(Future.value(const Ok(null)));
    await pumpEventQueue();

    expect(await leftUp(), isTrue);
    expect(vpn.stoppingForQuit, isFalse);
  });
}
