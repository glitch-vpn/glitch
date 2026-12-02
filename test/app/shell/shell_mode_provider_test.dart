// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_mode_provider.dart';
import 'package:glitch_vpn/app/television.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';

import '../../support/provider_container.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
    addTearDown(db.close);
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
  });

  /// The mode is derived from the preferences stream, which stays in its
  /// loading state until something listens to it — the app has the tree, a test
  /// has to say so.
  ProviderContainer subscribedContainer() {
    final container = makeContainer(db);
    addTearDown(container.listen(shellModeProvider, (_, _) {}).close);
    return container;
  }

  test('a phone gets the mobile shell whatever the Home style says', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final container = subscribedContainer();
    await container
        .read(settingsRepositoryProvider)
        .setHomeStyle(HomeStyle.table);
    await pumpEventQueue();

    expect(container.read(shellModeProvider), ShellMode.mobile);
  });

  test(
    'a desktop follows the stored Home style, Table the Advanced shell',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      final container = subscribedContainer();
      await pumpEventQueue();

      expect(container.read(shellModeProvider), ShellMode.desktopSimple);

      await container
          .read(settingsRepositoryProvider)
          .setHomeStyle(HomeStyle.table);
      await pumpEventQueue();

      expect(container.read(shellModeProvider), ShellMode.desktopAdvanced);
    },
  );

  test('the usage mode chooses no desktop shell', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final container = subscribedContainer();
    await container.read(settingsRepositoryProvider).setDesktopAdvanced(true);
    await pumpEventQueue();

    expect(container.read(shellModeProvider), ShellMode.desktopSimple);

    await container
        .read(settingsRepositoryProvider)
        .setHomeStyle(HomeStyle.list);
    await pumpEventQueue();

    expect(container.read(shellModeProvider), ShellMode.desktopSimple);
  });

  test('a television gets its own shell', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final container = makeContainer(
      db,
      overrides: [isTelevisionProvider.overrideWith((ref) async => true)],
    );
    addTearDown(container.listen(shellModeProvider, (_, _) {}).close);
    await container.read(isTelevisionProvider.future);

    expect(container.read(shellModeProvider), ShellMode.television);
  });

  test('a desktop draws the simple shell before the setting arrives', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;

    expect(makeContainer(db).read(shellModeProvider), ShellMode.desktopSimple);
  });
}
