// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/updates/app_update.dart';
import 'package:glitch/data/updates/app_update_checker.dart';
import 'package:glitch/data/updates/release_manifest.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';

import '../../support/results.dart';

class _FakeChecker implements AppUpdateChecker {
  UpdateCheckResult daily = const UpdateCheckSkipped();
  UpdateCheckResult now = const UpdateCheckCurrent();

  Object? nowThrows;
  int dailyChecks = 0;
  int manualChecks = 0;

  @override
  Future<UpdateCheckResult> checkDaily({bool windowFollows = false}) async {
    dailyChecks++;
    return daily;
  }

  @override
  Future<UpdateCheckResult> checkNow({bool windowFollows = false}) async {
    manualChecks++;
    if (nowThrows case final error?) throw error;
    return now;
  }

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
        noticeRepositoryProvider.overrideWithValue(NoticeRepository(db)),
        appVersionProvider.overrideWithValue('1.0.0'),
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

  for (final platform in [TargetPlatform.windows, TargetPlatform.android]) {
    test(
      'the release checker follows tunnel and traffic changes on ${platform.name}',
      () async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        var connected = false;
        var allowed = true;
        final scope = ProviderContainer.test(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SettingsRepository(db),
            ),
            noticeRepositoryProvider.overrideWithValue(NoticeRepository(db)),
            appVersionProvider.overrideWithValue('1.0.0'),
            connectedTunnelProvider.overrideWith((_) => connected),
            windowsAutomaticTrafficAllowedProvider.overrideWith((_) => allowed),
          ],
        );
        final updates = scope.read(appUpdateCheckerProvider);
        var attempts = 0;
        await HttpOverrides.runZoned(
          () async {
            expect(await updates.checkDaily(), isA<UpdateCheckFailed>());
            connected = true;
            allowed = false;
            scope.invalidate(connectedTunnelProvider);
            scope.invalidate(windowsAutomaticTrafficAllowedProvider);
            expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
            allowed = true;
            scope.invalidate(windowsAutomaticTrafficAllowedProvider);
            await updates.checkDaily();
            expect(attempts, platform == TargetPlatform.windows ? 2 : 1);
            expect(await updates.checkDaily(), isA<UpdateCheckSkipped>());
          },
          createHttpClient: (_) {
            attempts++;
            throw const SocketException('offline');
          },
        );
      },
    );
  }

  test(
    'the Windows kill switch leaves both update checks unattempted',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final blocked = ProviderContainer.test(
        overrides: [
          windowsKillSwitchProvider.overrideWithValue(
            const WindowsKillSwitchState(on: true, reported: true),
          ),
          settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
          noticeRepositoryProvider.overrideWithValue(NoticeRepository(db)),
          appUpdateCheckerProvider.overrideWithValue(checker),
        ],
      );
      final update = blocked.read(appUpdateProvider.notifier);
      await update.checkDaily();
      expect(failureOf(await update.checkNow()), isA<KillSwitchHolding>());

      expect(checker.dailyChecks, 0);
      expect(checker.manualChecks, 0);
      expect(blocked.read(appUpdateProvider).manualCheckMade, isFalse);
      expect(blocked.read(appUpdateProvider).failed, isFalse);
    },
  );

  test(
    'What\'s new with no release known stays unattempted while the block holds',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final blocked = ProviderContainer.test(
        overrides: [
          windowsKillSwitchProvider.overrideWithValue(
            const WindowsKillSwitchState(on: true, reported: true),
          ),
          settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
          noticeRepositoryProvider.overrideWithValue(NoticeRepository(db)),
          appUpdateCheckerProvider.overrideWithValue(checker),
        ],
      );
      addTearDown(blocked.dispose);
      final update = blocked.read(appUpdateProvider.notifier);

      expect(failureOf(await update.showWindow()), isA<KillSwitchHolding>());

      expect(checker.manualChecks, 0);
      expect(blocked.read(appUpdateProvider).manualCheckMade, isFalse);
      expect(blocked.read(appUpdateProvider).failed, isFalse);
      expect(blocked.read(appUpdateProvider).checking, isFalse);
    },
  );

  test('the daily check offers a version\'s window once', () async {
    final notices = NoticeRepository(db);
    await notices.recordNewVersion('1.4.0', at: DateTime(2026, 12, 4));
    checker.daily = UpdateCheckFound(_release('1.4.0'));
    await notifier().checkDaily();
    expect(state().offer?.version, '1.4.0');

    await notifier().windowShown('1.4.0');
    expect(state().offer, isNull);

    await notifier().checkDaily();
    expect(state().offer, isNull);
    expect(state().release?.version, '1.4.0');

    await notices.recordNewVersion('1.4.1', at: DateTime(2026, 12, 5));
    checker.daily = UpdateCheckFound(_release('1.4.1'));
    await notifier().checkDaily();
    expect(state().offer?.version, '1.4.1');
  });

  test('a version the background job found is offered although the daily '
      'check is skipped', () async {
    await NoticeRepository(db).recordNewVersion(
      '1.4.0',
      security: true,
      storedNotes:
          const ReleaseManifest(
            version: '1.4.0',
            security: true,
            play: true,
            notes: {'en': 'Fewer drops.'},
          ).storedNotes,
      at: DateTime(2026, 12, 4),
    );
    checker.daily = const UpdateCheckSkipped();

    await notifier().checkDaily();

    expect(state().offer?.version, '1.4.0');
    expect(state().offer?.security, isTrue);
    expect(state().offer?.paragraphsIn('en'), ['Fewer drops.']);

    await notifier().windowShown('1.4.0');
    await notifier().checkDaily();
    expect(state().offer, isNull);
  });

  test('a version no newer than the running one is not offered', () async {
    await NoticeRepository(
      db,
    ).recordNewVersion('1.0.0', at: DateTime(2026, 12, 4));

    await notifier().checkDaily();

    expect(state().offer, isNull);
  });

  test(
    'a check that throws leaves Check now usable and the row failed',
    () async {
      checker.nowThrows = StateError('no install source');

      await notifier().checkNow();

      expect(state().checking, isFalse);
      expect(state().failed, isTrue);
    },
  );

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

  group('the version waiting', () {
    Future<WaitingVersion?> waiting() async {
      final sub = container.listen(waitingVersionProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(newestVersionNoticeProvider.future);
      return container.read(waitingVersionProvider);
    }

    test('stays known after the centre dismissed its notice', () async {
      final notices = NoticeRepository(db);
      await notices.recordNewVersion(
        '1.4.0',
        security: true,
        at: DateTime(2026, 12, 4),
      );
      final id = (await db.select(db.notices).getSingle()).id;
      await notices.dismiss([id]);

      final version = await waiting();

      expect(version?.version, '1.4.0');
      expect(version?.security, isTrue);
    });

    test('is nothing once the running version is that one', () async {
      await NoticeRepository(
        db,
      ).recordNewVersion('1.0.0', at: DateTime(2026, 12, 4));

      expect(await waiting(), isNull);
    });

    test('marks the notice read when its window was shown', () async {
      await NoticeRepository(
        db,
      ).recordNewVersion('1.4.0', at: DateTime(2026, 12, 4));

      await notifier().windowShown('1.4.0');

      final notice = await db.select(db.notices).getSingle();
      expect(notice.readAt, isNotNull);
      expect(notice.kind, NoticeKind.newVersion);
    });
  });
}
