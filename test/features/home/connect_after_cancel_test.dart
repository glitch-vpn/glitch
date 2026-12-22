// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/quick_actions.dart';
import 'package:glitch/app/windows_tray.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

const _android = TargetPlatformVariant({TargetPlatform.android});
const _windows = TargetPlatformVariant({TargetPlatform.windows});

/// A press on Connect that follows the cancel of a start the core has already
/// taken: the start call has returned, and the status is still connecting.
void main() {
  setUpAll(loadAppFonts);

  late FakeVpnService vpn;
  late ProviderContainer container;

  Future<void> pumpApp(
    WidgetTester tester, {
    ShellMode mode = ShellMode.mobile,
  }) async {
    vpn = FakeVpnService(
      platform:
          mode == ShellMode.mobile
              ? RoutingPlatform.android
              : RoutingPlatform.desktop,
    );
    final db = inMemoryStore();
    var groups = const <ProviderWithServers>[];
    await tester.runAsync(() async {
      final seed = ProviderContainer(
        overrides: homeOverrides(vpn: FakeVpnService(), db: db),
      );
      await seed
          .read(configRepositoryProvider)
          .addConfigs('vless://uuid@a.example.com:443#A');
      groups = await seed.read(configRepositoryProvider).loadProviders();
      final server = groups.expand((group) => group.servers).single;
      await SettingsRepository(db).setSelection(SelectedServer(server.id));
      await seed.read(activeConnectionProvider).restored;
      seed.dispose();
    });
    await pumpHome(
      tester,
      mode: mode,
      root: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return const HomeShell(animate: false);
        },
      ),
      overrides: [
        ...homeOverrides(vpn: vpn, db: db, groups: groups),
        systemConsentsProvider.overrideWithValue(
          FakeSystemConsents(permissionIsAsked: false),
        ),
        systemPermissionReadsProvider.overrideWithValue(
          SystemPermissionReads(vpnConsent: () async => true),
        ),
      ],
    );
  }

  /// The core takes the start and goes on connecting. From here on it reports
  /// a stop's end only when the test does.
  Future<void> coreTakesTheStart(WidgetTester tester) async {
    expect(vpn.elevationAllowed, hasLength(1));
    vpn
      ..emit(VpnStatus.connecting)
      ..reportsSteps = true
      ..stopReportsLater = true;
    await pumpFrames(tester);
    expect(container.read(sessionStartProvider), PendingStart.none);
    expect(container.read(statusPhaseProvider), ConnectionPhase.connecting);
  }

  Future<void> expectOneConnectAfterTheStop(WidgetTester tester) async {
    expect(vpn.disconnects, 1);
    expect(vpn.elevationAllowed, hasLength(1));
    expect(container.read(statusPhaseProvider), ConnectionPhase.connecting);

    vpn.emit(VpnStatus.disconnected);
    await pumpFrames(tester);

    expect(vpn.disconnects, 1);
    expect(vpn.elevationAllowed, hasLength(2));
    expect(vpn.connected?.single.name, 'A');
    expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
  }

  Future<void> tapHomeButton(WidgetTester tester) async {
    await tester.tap(find.byType(ConnectButton));
    await pumpFrames(tester);
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets(
      "Home's button connects once the stop is done, ${mode.name}",
      (tester) async {
        await pumpApp(tester, mode: mode);
        await tapHomeButton(tester);
        await coreTakesTheStart(tester);

        await tapHomeButton(tester);
        expect(vpn.status.status, VpnStatus.disconnecting);
        expect(
          container.read(statusPhaseProvider),
          ConnectionPhase.disconnected,
        );

        await tapHomeButton(tester);
        await expectOneConnectAfterTheStop(tester);
      },
      variant: mode == ShellMode.mobile ? _android : _windows,
    );
  }

  testWidgets("Home's button connects before the core has reported the stop's "
      'beginning', (tester) async {
    await pumpApp(tester);
    await tapHomeButton(tester);
    await coreTakesTheStart(tester);
    final stop = vpn.stopGate = Completer<void>();

    await tapHomeButton(tester);
    expect(vpn.status.status, VpnStatus.connecting);
    await tapHomeButton(tester);
    stop.complete();
    await pumpFrames(tester);

    await expectOneConnectAfterTheStop(tester);
  }, variant: _android);

  testWidgets(
    'the button takes no press while an established session stops',
    (tester) async {
      await pumpApp(tester);
      await tapHomeButton(tester);
      await coreTakesTheStart(tester);
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      await tapHomeButton(tester);
      expect(
        container.read(statusPhaseProvider),
        ConnectionPhase.disconnecting,
      );
      await tapHomeButton(tester);
      vpn.emit(VpnStatus.disconnected);
      await pumpFrames(tester);

      expect(vpn.disconnects, 1);
      expect(vpn.elevationAllowed, hasLength(1));
      expect(container.read(statusPhaseProvider), ConnectionPhase.disconnected);
    },
    variant: _android,
  );

  Future<void> hostCalls(
    WidgetTester tester,
    MethodChannel channel,
    String method,
  ) async {
    unawaited(
      tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(MethodCall(method)),
        (_) {},
      ),
    );
    await pumpFrames(tester);
  }

  /// The arguments of every [method] the app sends the host over [channel].
  List<Map<Object?, Object?>> sentToHost(
    WidgetTester tester,
    MethodChannel channel,
    String method, {
    Object? answer,
  }) {
    final sent = <Map<Object?, Object?>>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method != method) return null;
      sent.add(call.arguments as Map<Object?, Object?>);
      return answer;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    return sent;
  }

  testWidgets("the tray's Connect connects once the stop is done", (
    tester,
  ) async {
    final menus = sentToHost(
      tester,
      windowsTrayChannel,
      'update',
      answer: true,
    );
    await pumpApp(tester, mode: ShellMode.desktopSimple);
    container.listen(windowsTrayProvider, (_, _) {});
    await pumpFrames(tester);
    await hostCalls(tester, windowsTrayChannel, 'connect');
    await coreTakesTheStart(tester);

    await hostCalls(tester, windowsTrayChannel, 'disconnect');
    expect(menus.last['actionEnabled'], isTrue);
    expect(menus.last['actionDisconnects'], isFalse);

    await hostCalls(tester, windowsTrayChannel, 'connect');
    await expectOneConnectAfterTheStop(tester);
  }, variant: _windows);

  testWidgets("the tile's Connect connects once the stop is done", (
    tester,
  ) async {
    final publications = sentToHost(tester, quickActionsChannel, 'publish');
    await pumpApp(tester);
    container.listen(quickActionsProvider, (_, _) {});
    await hostCalls(tester, quickActionsChannel, 'connect');
    await coreTakesTheStart(tester);
    expect(publications.last['connectOverStop'], isFalse);

    unawaited(container.read(homeControllerProvider.notifier).disconnect());
    await pumpFrames(tester);
    // Android hands the tile's press to the app only while this stands.
    expect(publications.last['connectOverStop'], isTrue);

    await hostCalls(tester, quickActionsChannel, 'connect');
    await expectOneConnectAfterTheStop(tester);
    expect(publications.last['connectOverStop'], isFalse);
  }, variant: _android);
}
