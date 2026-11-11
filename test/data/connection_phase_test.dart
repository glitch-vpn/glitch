// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/provider_container.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  test(
    'a session the core replayed before the home looked still reads connected',
    () async {
      final vpn =
          FakeVpnService()
            ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);
      final container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      container.listen(connectionPhaseProvider, (_, _) {});
      await pumpEventQueue();

      expect(
        container.read(connectionPhaseProvider),
        ConnectionPhase.connected,
      );
    },
  );
}
