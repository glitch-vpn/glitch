// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/television.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/home/presentation/connect_press.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:television/television.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Glitch',
      packageName: 'io.github.glitchvpn.glitch',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
  });
  tearDown(() => adoptUiContainer(null));

  for (final television in [true, false]) {
    test('a stored proxy is read by what the plugin of every engine says, '
        'television: $television', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        deviceKindChannel,
        (call) async => television,
      );
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        messenger.setMockMethodCallHandler(deviceKindChannel, null);
      });
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      await SettingsRepository(db).setConnectionMode(ConnectionMode.proxy);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          settingsRepositoryProvider.overrideWith(settingsOnThisDevice),
        ],
      );
      addTearDown(container.dispose);

      await container.read(isTelevisionProvider.future);
      final preferences =
          await container.read(settingsRepositoryProvider).read();
      expect(
        preferences.connectionMode,
        television ? ConnectionMode.vpn : ConnectionMode.proxy,
      );
    });
  }

  group('the system start container', () {
    test('is the running UI container, left alive afterwards', () async {
      final ui = ProviderContainer(
        overrides: [appVersionProvider.overrideWithValue('ui')],
      );
      addTearDown(ui.dispose);
      adoptUiContainer(ui);

      final used = await withSystemStartContainer((c) async => c);

      expect(identical(used, ui), isTrue);
      expect(ui.read(appVersionProvider), 'ui');
    });

    test('is a container of its own, disposed afterwards, with none', () async {
      late String version;
      final used = await withSystemStartContainer((c) async {
        version = c.read(appVersionProvider);
        return c;
      });

      expect(version, '1.2.3');
      expect(() => used.read(appVersionProvider), throwsStateError);
    });

    test('hands settings the home\'s own pick of a server', () async {
      final pick = await withSystemStartContainer(
        (c) async => c.read(serverPickProvider),
      );

      expect(pick, pickThroughDisclosure);
    });

    test('is shared by bodies that overlap, until the last returns', () async {
      final firstEnds = Completer<void>();
      final secondEnds = Completer<void>();
      final first = withSystemStartContainer((c) async {
        await firstEnds.future;
        return c;
      });
      final second = withSystemStartContainer((c) async {
        await secondEnds.future;
        return c;
      });

      firstEnds.complete();
      final used = await first;
      expect(used.read(appVersionProvider), '1.2.3');
      secondEnds.complete();
      expect(await second, same(used));
      expect(() => used.read(appVersionProvider), throwsStateError);

      final next = await withSystemStartContainer((c) async => c);
      expect(next, isNot(same(used)));
    });

    test('that could not be built is built again for the next', () async {
      addTearDown(() => headlessContainerForTesting = null);
      headlessContainerForTesting = () async => throw StateError('no platform');
      await expectLater(
        withSystemStartContainer((c) async => c),
        throwsStateError,
      );
      headlessContainerForTesting = null;

      final version = await withSystemStartContainer(
        (c) async => c.read(appVersionProvider),
      );
      expect(version, '1.2.3');
    });
  });
}
