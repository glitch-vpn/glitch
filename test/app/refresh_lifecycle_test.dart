// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/refresh_lifecycle.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';

import '../support/fake_transport.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';
import '../support/results.dart';

void main() {
  // AppLifecycleListener reaches for WidgetsBinding.instance; a plain test keeps
  // the real async clock, so the scheduler's fetch runs and pumpEventQueue drains
  // it — under testWidgets' fake async pumpEventQueue would never settle.
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the refresh lifecycle', () {
    test('fetches a due subscription once activated', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      // A fresh subscription has never been fetched, so it is due at once.
      valueOf(
        await SubscriptionRepository(
          db,
        ).createSubscription('https://panel.example.com/sub'),
      );

      final transport = FakeSubscriptionTransport([
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = makeContainer(
        db,
        overrides: [
          subscriptionTransportProvider.overrideWithValue(transport),
          vpnServiceProvider.overrideWithValue(FakeVpnService()),
        ],
      );

      container.read(refreshLifecycleProvider);
      await pumpEventQueue();

      expect(transport.calls, isNotEmpty);
    });
  });
}
