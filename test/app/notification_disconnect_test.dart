// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/notification_disconnect.dart';
import 'package:glitch/app/ui_launch.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:hand_disconnect/hand_disconnect.dart';
import 'package:process_end/process_end.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/provider_container.dart';
import '../support/seed_servers.dart';

class _DisconnectThrows extends FakeVpnService {
  @override
  Future<void> disconnect() async {
    throw StateError('the core refused the disconnect');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var stored = false;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    stored = false;
    messenger.setMockMethodCallHandler(handDisconnectChannel, (call) async {
      switch (call.method) {
        case 'read':
          return stored;
        case 'write':
          stored = call.arguments == true;
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() async {
    adoptUiContainer(null);
    headlessContainerForTesting = null;
    GlitchVpnCore.debugPersistDisconnectHandler = false;
    GlitchVpnCore.debugBackgroundDisconnectInitialize = null;
    GlitchVpnCore.debugBackgroundDisconnect = null;
    await GlitchVpnCore.registerDisconnectPressedHandler(null);
    messenger.setMockMethodCallHandler(handDisconnectChannel, null);
    messenger.setMockMethodCallHandler(processEndChannel, null);
    messenger.setMockMethodCallHandler(
      const MethodChannel('glitch_vpn_core'),
      null,
    );
  });

  test(
    'the notification Disconnect is by hand, and the next isolate does not connect',
    () async {
      final firstDb = AppDatabase.inMemory();
      final first = makeContainer(
        firstDb,
        overrides: [vpnServiceProvider.overrideWithValue(FakeVpnService())],
      );
      final active = first.read(activeConnectionProvider);
      await active.started(const [1]);

      adoptUiContainer(first);
      await GlitchVpnCore.registerDisconnectPressedHandler(
        onNotificationDisconnect,
      );
      await GlitchVpnCore.debugOnNativeCall(
        const MethodCall('onDisconnectPressed'),
      );

      expect(stored, isTrue);
      expect(active.disconnectedByHand, isTrue);

      final secondDb = AppDatabase.inMemory();
      final second = makeContainer(
        secondDb,
        overrides: [vpnServiceProvider.overrideWithValue(FakeVpnService())],
      );
      final added = await second
          .read(configRepositoryProvider)
          .addConfigs(oneServerLink);
      expect(added.added, isNotEmpty);
      await second.read(settingsRepositoryProvider).setConnectOnLaunch(true);
      var calls = 0;
      await onUiLaunch(
        second,
        gate: UiLaunchGate(),
        connect: (_) async {
          calls++;
          return const Ok(null);
        },
      );

      expect(calls, 0);
      expect(second.read(activeConnectionProvider).disconnectedByHand, isTrue);
    },
  );

  test('another VPN taking the tunnel is not a disconnect by hand', () async {
    var takenNoted = false;
    messenger.setMockMethodCallHandler(processEndChannel, (call) async {
      if (call.method == 'noteTaken') takenNoted = true;
      return null;
    });
    final db = AppDatabase.inMemory();
    final first = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(FakeVpnService())],
    );
    final active = first.read(activeConnectionProvider);
    await active.started(const [1]);

    adoptUiContainer(first);
    await GlitchVpnCore.registerDisconnectPressedHandler(
      onNotificationDisconnect,
    );
    await GlitchVpnCore.debugOnNativeCall(
      const MethodCall('onDisconnectPressed', 'takenOver'),
    );

    expect(stored, isFalse);
    expect(active.disconnectedByHand, isFalse);
    expect(active.handedOver, isNull);
    expect(takenNoted, isTrue);
  });

  test('a takeover is noted before a disconnect that throws', () async {
    var takenNoted = false;
    messenger.setMockMethodCallHandler(processEndChannel, (call) async {
      if (call.method == 'noteTaken') takenNoted = true;
      return null;
    });
    GlitchVpnCore.debugBackgroundDisconnect = () async {};
    final db = AppDatabase.inMemory();
    final first = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(_DisconnectThrows())],
    );
    adoptUiContainer(first);
    await GlitchVpnCore.registerDisconnectPressedHandler(
      onNotificationDisconnect,
    );

    await GlitchVpnCore.debugOnNativeCall(
      const MethodCall('onDisconnectPressed', 'takenOver'),
    );

    expect(takenNoted, isTrue);
  });

  test('a revoke is a disconnect by hand and shows no takeover', () async {
    var takenNoted = false;
    messenger.setMockMethodCallHandler(processEndChannel, (call) async {
      if (call.method == 'noteTaken') takenNoted = true;
      return null;
    });
    final db = AppDatabase.inMemory();
    final first = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(FakeVpnService())],
    );
    final active = first.read(activeConnectionProvider);
    await active.started(const [1]);

    adoptUiContainer(first);
    await GlitchVpnCore.registerDisconnectPressedHandler(
      onNotificationDisconnect,
    );
    await GlitchVpnCore.debugOnNativeCall(
      const MethodCall('onDisconnectPressed', 'revoked'),
    );

    expect(stored, isTrue);
    expect(active.disconnectedByHand, isTrue);
    expect(takenNoted, isFalse);
  });

  test('a headless disconnect is a disconnect by hand', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    headlessContainerForTesting =
        () async => ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appVersionProvider.overrideWithValue('0.0.0-test'),
            vpnServiceProvider.overrideWithValue(FakeVpnService()),
          ],
        );
    final handles = <Object?>[];
    messenger.setMockMethodCallHandler(const MethodChannel('glitch_vpn_core'), (
      call,
    ) async {
      switch (call.method) {
        case 'registerDisconnectPressedHandler':
          handles.add((call.arguments as Map)['handle']);
          return null;
        case 'disconnectPressedHandler':
          return handles.isEmpty ? null : handles.last;
        default:
          return null;
      }
    });
    GlitchVpnCore.debugPersistDisconnectHandler = true;
    GlitchVpnCore.debugBackgroundDisconnectInitialize = () async {};
    GlitchVpnCore.debugBackgroundDisconnect = () async {};

    await GlitchVpnCore.registerDisconnectPressedHandler(
      onNotificationDisconnect,
    );
    await GlitchVpnCore.debugRunBackgroundDisconnect();

    expect(handles.single, isNotNull);
    expect(stored, isTrue);
  });

  testWidgets('a delete with no disconnect channel still deletes', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(handDisconnectChannel, null);
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final repository = ConfigRepository(
      db,
      ActiveConnection(FakeVpnService(), SettingsRepository(db)),
    );
    final added = await seedServers(db, 1, const [('Office', null)]);

    final deleting = repository.deleteServer(added.single.id);
    // This binding never answers the channel. The delete waits for the
    // launch's read (2 s) and then the write (200 ms); 3 s is past both.
    await tester.pump(const Duration(seconds: 3));

    expect(await deleting, isA<Ok<SavedServer, RepositoryFailure>>());
    expect(await db.select(db.servers).get(), isEmpty);
  });

  test('a read that finishes after the write keeps the write', () async {
    final gate = Completer<bool>();
    messenger.setMockMethodCallHandler(handDisconnectChannel, (call) async {
      switch (call.method) {
        case 'read':
          return gate.future;
        case 'write':
          return null;
        default:
          return null;
      }
    });
    final memory = HandDisconnectMemory();
    final loading = memory.load();
    memory.value = true;
    await memory.write(true);
    gate.complete(false);
    await loading;

    expect(memory.value, isTrue);
  });

  test('a new isolate connects when the user has not disconnected', () async {
    final db = AppDatabase.inMemory();
    final container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(FakeVpnService())],
    );
    final added = await container
        .read(configRepositoryProvider)
        .addConfigs(oneServerLink);
    expect(added.added, isNotEmpty);
    await container.read(settingsRepositoryProvider).setConnectOnLaunch(true);
    var calls = 0;

    await onUiLaunch(
      container,
      gate: UiLaunchGate(),
      connect: (_) async {
        calls++;
        return const Ok(null);
      },
    );

    expect(calls, 1);
    expect(
      container.read(activeConnectionProvider).disconnectedByHand,
      isFalse,
    );
  });
}
