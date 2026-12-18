// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/permission_screen.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/features/home/presentation/connect_press.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnSessionKind;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

class _SelectionRead extends SettingsRepository {
  _SelectionRead(super.db);

  final answer = Completer<void>();

  @override
  Future<ServerSelection?> readSelection() async {
    await answer.future;
    return super.readSelection();
  }
}

class _AndroidService extends FakeVpnService {
  _AndroidService() : super(platform: RoutingPlatform.android) {
    reportsSteps = true;
  }

  final kind = Completer<VpnSessionKind?>();

  @override
  Future<VpnSessionKind?> sessionKind() => kind.future;
}

void main() {
  setUpAll(loadAppFonts);

  late ProviderContainer container;
  late _SelectionRead settings;
  late _AndroidService service;
  late FakeSystemConsents consents;

  Future<void> pressFromQuickAction(
    WidgetTester tester, {
    bool hasServer = true,
    bool consent = true,
    bool live = false,
  }) async {
    final db = inMemoryStore();
    settings = _SelectionRead(db);
    service = _AndroidService();
    consents = FakeSystemConsents()..vpnPermissionGranted = consent;
    if (hasServer) {
      await tester.runAsync(() async {
        final seed = ProviderContainer(
          overrides: homeOverrides(vpn: FakeVpnService(), db: db),
        );
        await seed
            .read(configRepositoryProvider)
            .addConfigs('vless://uuid@a.example.com:443#A');
        final server = await db.select(db.servers).getSingle();
        await SettingsRepository(db).setSelection(SelectedServer(server.id));
        await seed.read(activeConnectionProvider).restored;
        seed.dispose();
      });
    }
    if (live) service.emit(VpnStatus.connected);
    await pumpScreen(
      tester,
      Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return Column(
            children: [
              TextButton(
                onPressed: () => connectAsAskedByQuickAction(context, ref),
                child: const Text('asked'),
              ),
              TextButton(
                onPressed: () => endLiveSession(ref),
                child: const Text('Disconnect'),
              ),
            ],
          );
        },
      ),
      overrides: [
        ...homeOverrides(
          vpn: service,
          db: db,
          preferencesStream: const Stream.empty(),
        ),
        settingsRepositoryProvider.overrideWithValue(settings),
        systemConsentsProvider.overrideWithValue(consents),
        vpnConsentProvider.overrideWith(
          (_) async => consents.vpnPermissionGranted,
        ),
      ],
      settle: false,
      tickersEnabled: true,
    );
    container.listen(connectionPhaseProvider, (_, _) {});
    await tester.tap(find.text('asked'));
    await pumpFrames(tester);
  }

  testWidgets('waits for the stored selection and connects once', (
    tester,
  ) async {
    await pressFromQuickAction(tester);
    expect(service.connected, isNull);

    settings.answer.complete();
    await pumpFrames(tester);

    expect(service.connected?.single.name, 'A');
    expect(service.elevationAllowed, hasLength(1));
  });

  testWidgets('connects nothing when there is no saved server', (tester) async {
    await pressFromQuickAction(tester, hasServer: false);
    settings.answer.complete();
    await pumpFrames(tester);
    expect(service.connected, isNull);
  });

  testWidgets('leaves a tunnel that came up meanwhile alone', (tester) async {
    await pressFromQuickAction(tester);
    service.emit(VpnStatus.connected);
    service.kind.complete(VpnSessionKind.tunnel);
    settings.answer.complete();
    await pumpFrames(tester);

    expect(service.elevationAllowed, isEmpty);
  });

  // The order of Disconnect and the native reply cannot be seen in a golden.
  testWidgets('Disconnect ends a tile request waiting for the session kind', (
    tester,
  ) async {
    await pressFromQuickAction(tester, live: true);
    settings.answer.complete();
    await pumpFrames(tester);
    expect(container.read(connectionPhaseProvider), ConnectionPhase.connected);
    expect(service.elevationAllowed, isEmpty);

    await tester.tap(find.text('Disconnect'));
    await pumpFrames(tester);
    expect(service.disconnects, 1);
    expect(service.status.status, VpnStatus.disconnected);

    service.kind.complete(VpnSessionKind.proxy);
    await pumpFrames(tester);

    expect(service.elevationAllowed, isEmpty);
    expect(service.replacements, isEmpty);
    expect(service.status.status, VpnStatus.disconnected);
  });

  testWidgets('waits for a live proxy on relaunch and keeps it on refusal', (
    tester,
  ) async {
    await pressFromQuickAction(tester, consent: false, live: true);
    consents.vpnConsentAnswer = VpnConsentAnswer.refused;
    settings.answer.complete();
    await pumpFrames(tester);
    expect(container.read(connectionPhaseProvider), ConnectionPhase.connected);
    expect(container.read(connectedTunnelProvider), isFalse);
    expect(find.byType(PermissionScreen), findsNothing);

    service.kind.complete(VpnSessionKind.proxy);
    await pumpFrames(tester);
    expect(find.byType(PermissionScreen), findsOneWidget);
    await tester.tap(find.text(AppLocale.en.translations.common.kContinue));
    await pumpFrames(tester);

    expect(consents.vpnConsentsRequested, 1);
    expect(service.elevationAllowed, isEmpty);
    expect(service.replacements, isEmpty);
    expect(service.disconnects, 0);
    expect(service.status.status, VpnStatus.connected);
    expect(container.read(heldSessionKindProvider), HeldSession.proxy);
  });
}
