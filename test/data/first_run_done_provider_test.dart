// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.inMemory();
    container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
      ],
    );
    container.listen(preferencesProvider, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('is unknown until the preferences load', () {
    expect(container.read(firstRunDoneProvider), isNull);
  });

  test('is false on a fresh database and true once marked done', () async {
    await pumpEventQueue();
    expect(container.read(firstRunDoneProvider), isFalse);

    await container.read(settingsRepositoryProvider).markFirstRunDone();
    await pumpEventQueue();

    expect(container.read(firstRunDoneProvider), isTrue);
  });
}
