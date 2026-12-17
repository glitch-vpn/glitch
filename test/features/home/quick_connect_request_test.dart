// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/connect_press.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_system_kill_switch.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

/// A home controller whose stored selection arrives when `arrive` is called,
/// and that records the connects asked of it.
class _SlowRestoreHome extends HomeController {
  static int connects = 0;
  static Completer<void> restore = Completer<void>();
  static ServerSelection? stored;

  @override
  HomeState build() {
    restore = Completer<void>();
    return const HomeState();
  }

  @override
  bool get restoringSelection => !restore.isCompleted;

  @override
  Future<void> get selectionRestored => restore.future;

  void arrive() {
    state = HomeState(selection: stored);
    restore.complete();
  }

  @override
  Future<Result<void, ConnectFailure>> connect() async {
    connects++;
    return const Ok(null);
  }
}

void main() {
  setUpAll(loadAppFonts);

  late ProviderContainer container;

  Future<void> pressFromQuickAction(
    WidgetTester tester, {
    ConnectionPhase phase = ConnectionPhase.disconnected,
  }) async {
    _SlowRestoreHome.connects = 0;
    _SlowRestoreHome.stored = const SelectedAllProviders();
    await pumpScreen(
      tester,
      Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return TextButton(
            onPressed: () => connectAsAskedByQuickAction(context, ref),
            child: const Text('asked'),
          );
        },
      ),
      overrides: [
        appDatabaseProvider.overrideWithValue(inMemoryStore()),
        systemConsentsProvider.overrideWithValue(
          FakeSystemConsents()..vpnPermissionGranted = true,
        ),
        systemKillSwitchProvider.overrideWithValue(FakeSystemKillSwitch(null)),
        vpnConsentProvider.overrideWith((ref) async => true),
        connectionPhaseProvider.overrideWithValue(phase),
        homeControllerProvider.overrideWith(_SlowRestoreHome.new),
      ],
      settle: false,
    );
    await tester.tap(find.text('asked'));
    await tester.pump();
  }

  testWidgets('waits for the stored selection and connects once', (
    tester,
  ) async {
    await pressFromQuickAction(tester);
    expect(_SlowRestoreHome.connects, 0);

    (container.read(homeControllerProvider.notifier) as _SlowRestoreHome)
        .arrive();
    await pumpFrames(tester);

    expect(_SlowRestoreHome.connects, 1);
  });

  testWidgets('connects nothing when no selection was stored', (tester) async {
    await pressFromQuickAction(tester);
    _SlowRestoreHome.stored = null;

    (container.read(homeControllerProvider.notifier) as _SlowRestoreHome)
        .arrive();
    await pumpFrames(tester);

    expect(_SlowRestoreHome.connects, 0);
  });

  testWidgets('leaves a tunnel that came up meanwhile alone', (tester) async {
    await pressFromQuickAction(tester, phase: ConnectionPhase.connected);

    (container.read(homeControllerProvider.notifier) as _SlowRestoreHome)
        .arrive();
    await pumpFrames(tester);

    expect(_SlowRestoreHome.connects, 0);
  });
}
