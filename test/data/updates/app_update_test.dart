// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/updates/app_update.dart';
import 'package:glitch_vpn/data/updates/app_update_checker.dart';
import 'package:glitch_vpn/data/updates/release_manifest.dart';

class _FakeChecker implements AppUpdateChecker {
  UpdateCheckResult daily = const UpdateCheckSkipped();
  UpdateCheckResult now = const UpdateCheckCurrent();

  @override
  Future<UpdateCheckResult> checkDaily() async => daily;

  @override
  Future<UpdateCheckResult> checkNow() async => now;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ReleaseManifest _release(String version) => ReleaseManifest(
  version: version,
  security: false,
  play: true,
  notes: const {},
);

void main() {
  late AppDatabase db;
  late _FakeChecker checker;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.inMemory();
    checker = _FakeChecker();
    container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
        appUpdateCheckerProvider.overrideWithValue(checker),
      ],
    );
    container.listen(appUpdateProvider, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  AppUpdateState state() => container.read(appUpdateProvider);
  AppUpdate notifier() => container.read(appUpdateProvider.notifier);

  test('the daily check offers a version\'s window once', () async {
    checker.daily = UpdateCheckFound(_release('1.4.0'));
    await notifier().checkDaily();
    expect(state().offer?.version, '1.4.0');

    await notifier().windowShown('1.4.0');
    expect(state().offer, isNull);

    await notifier().checkDaily();
    expect(state().offer, isNull);
    expect(state().release?.version, '1.4.0');

    checker.daily = UpdateCheckFound(_release('1.4.1'));
    await notifier().checkDaily();
    expect(state().offer?.version, '1.4.1');
  });

  test('Check now opens the window even for a version already shown', () async {
    await notifier().windowShown('1.4.0');
    checker.now = UpdateCheckFound(_release('1.4.0'));

    await notifier().checkNow();

    expect(state().offer?.version, '1.4.0');
    expect(state().checking, isFalse);
    expect(state().manualCheckMade, isTrue);
  });

  test('a failed check is remembered and a current one clears it', () async {
    checker.now = const UpdateCheckFailed();
    await notifier().checkNow();
    expect(state().failed, isTrue);

    checker.now = const UpdateCheckCurrent();
    await notifier().checkNow();
    expect(state().failed, isFalse);
    expect(state().offer, isNull);
  });

  test('What\'s new opens the waiting release without asking again', () async {
    checker.now = UpdateCheckFound(_release('1.4.0'));
    await notifier().checkNow();
    await notifier().windowShown('1.4.0');

    checker.now = const UpdateCheckFailed();
    await notifier().showWindow();

    expect(state().offer?.version, '1.4.0');
    expect(state().failed, isFalse);
  });
}
