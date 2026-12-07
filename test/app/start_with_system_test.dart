// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/start_with_system.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';

import '../support/provider_container.dart';

void main() {
  test(
    'applies the stored switch at start and again when it changes',
    () async {
      final db = AppDatabase.inMemory();
      final applied = <bool>[];
      final container = makeContainer(
        db,
        overrides: [
          startWithSystemApplyProvider.overrideWith(
            (ref) => (bool enabled) async => applied.add(enabled),
          ),
        ],
      );

      await container.read(startWithSystemSyncProvider.future);
      expect(applied, [false]);

      await container.read(settingsRepositoryProvider).setStartWithSystem(true);
      await pumpEventQueue();

      expect(applied, [false, true]);
    },
  );
}
