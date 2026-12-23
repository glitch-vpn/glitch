// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/notification_disconnect.dart';
import 'package:glitch/app/quick_actions.dart';
import 'package:glitch/app/windows_tray.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnDisconnectSource;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

const _android = TargetPlatformVariant({TargetPlatform.android});
const _windows = TargetPlatformVariant({TargetPlatform.windows});

/// A press on Connect while the core still stops the session a press before it
/// ended. The start call has returned, and the status is connecting or already
/// connected.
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

  Future<void> coreConnects(WidgetTester tester) async {
    vpn.emit(VpnStatus.connected);
    await pumpFrames(tester);
    expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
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

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets(
      "Home's button connects after a disconnect of an established session, "
      '${mode.name}',
      (tester) async {
        await pumpApp(tester, mode: mode);
        await tapHomeButton(tester);
        await coreTakesTheStart(tester);
        await coreConnects(tester);

        await tapHomeButton(tester);
        expect(
          container.read(statusPhaseProvider),
          ConnectionPhase.disconnecting,
        );
        await tapHomeButton(tester);
        await expectOneConnectAfterTheStop(tester);
      },
      variant: mode == ShellMode.mobile ? _android : _windows,
    );
  }

  testWidgets('a press reads Connecting while the core still reports the '
      'session it ends as connected', (tester) async {
    await pumpApp(tester);
    await tapHomeButton(tester);
    await coreTakesTheStart(tester);
    await coreConnects(tester);
    final stop = vpn.stopGate = Completer<void>();

    await tapHomeButton(tester);
    await tapHomeButton(tester);
    expect(vpn.status.status, VpnStatus.connected);
    expect(container.read(statusPhaseProvider), ConnectionPhase.connecting);
    stop.complete();
    await pumpFrames(tester);

    await expectOneConnectAfterTheStop(tester);
  }, variant: _android);

  testWidgets('a second press takes the waiting Connect back, and a third '
      'connects', (tester) async {
    await pumpApp(tester);
    await tapHomeButton(tester);
    await coreTakesTheStart(tester);
    await coreConnects(tester);

    await tapHomeButton(tester);
    await tapHomeButton(tester);
    expect(container.read(statusPhaseProvider), ConnectionPhase.connecting);
    await tapHomeButton(tester);
    expect(container.read(statusPhaseProvider), ConnectionPhase.disconnecting);
    vpn.emit(VpnStatus.disconnected);
    await pumpFrames(tester);
    expect(vpn.elevationAllowed, hasLength(1));
    expect(
      container.read(connectionPhaseProvider),
      ConnectionPhase.disconnected,
    );

    await tapHomeButton(tester);
    expect(vpn.elevationAllowed, hasLength(2));
  }, variant: _android);

  testWidgets('a press taken back during the stop of a start still connecting '
      'reads Not connected again', (tester) async {
    await pumpApp(tester);
    await tapHomeButton(tester);
    await coreTakesTheStart(tester);

    await tapHomeButton(tester);
    await tapHomeButton(tester);
    await tapHomeButton(tester);
    expect(vpn.status.status, VpnStatus.disconnecting);
    expect(container.read(statusPhaseProvider), ConnectionPhase.disconnected);
    vpn.emit(VpnStatus.disconnected);
    await pumpFrames(tester);
    expect(vpn.elevationAllowed, hasLength(1));
  }, variant: _android);

  testWidgets('a cancel that meets a core already connected reads '
      'Disconnecting, and the press after it connects', (tester) async {
    await pumpApp(tester);
    final accepted = vpn.connectGate = Completer<void>();
    await tapHomeButton(tester);
    expect(container.read(sessionStartProvider), PendingStart.fresh);
    vpn
      ..reportsSteps = true
      ..stopReportsLater = true
      // The core's word comes just before the cancel, with no frame between.
      ..emit(VpnStatus.connecting)
      ..emit(VpnStatus.connected);

    await tapHomeButton(tester);
    expect(container.read(statusPhaseProvider), ConnectionPhase.disconnecting);
    vpn.connectGate = null;
    accepted.complete();
    await tapHomeButton(tester);
    await expectOneConnectAfterTheStop(tester);
  }, variant: _android);

  testWidgets('a screen reader hears Connect, pressable, while a session '
      'disconnects', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await tapHomeButton(tester);
    await coreTakesTheStart(tester);
    await coreConnects(tester);
    await tapHomeButton(tester);

    final button = find.descendant(
      of: find.byType(ConnectButton),
      matching: find.bySemanticsLabel('Connect'),
    );
    expect(
      tester
          .getSemantics(button)
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    tester.semantics.tap(find.semantics.byLabel('Connect'));
    await pumpFrames(tester);
    await expectOneConnectAfterTheStop(tester);
    handle.dispose();
  }, variant: _android);

  testWidgets('a stop that fails leaves no Connect waiting', (tester) async {
    await pumpApp(tester);
    await tapHomeButton(tester);
    await coreTakesTheStart(tester);
    await coreConnects(tester);
    final stop = vpn.stopGate = Completer<void>();
    final home = container.read(homeControllerProvider.notifier);

    final stopped = expectLater(home.disconnect(), throwsStateError);
    final connected = home.connect();
    stop.completeError(StateError('the stop failed'));
    await stopped;
    expect(await connected, isA<Ok<void, ConnectFailure>>());
    await pumpFrames(tester);

    expect(container.read(sessionStartProvider), PendingStart.none);
    expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
    expect(vpn.elevationAllowed, hasLength(1));
  }, variant: _android);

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
    expect(menus.last['icon'], WindowsTrayIcon.disconnected.name);
    expect(menus.last['actionEnabled'], isTrue);
    expect(menus.last['actionDisconnects'], isFalse);

    await hostCalls(tester, windowsTrayChannel, 'connect');
    await expectOneConnectAfterTheStop(tester);
  }, variant: _windows);

  testWidgets("the tray's Connect connects after a disconnect of an "
      'established session', (tester) async {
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
    await coreConnects(tester);
    final connected = menus.last;

    await hostCalls(tester, windowsTrayChannel, 'disconnect');
    expect(menus.last['icon'], connected['icon']);
    expect(menus.last['status'], connected['status']);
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

  /// The tile's Disconnect goes to Android's service, which marks the session
  /// as ending and runs this in the app.
  testWidgets("the tile's Connect connects after the tile's Disconnect of an "
      'established session, and a press more takes it back', (tester) async {
    final publications = sentToHost(tester, quickActionsChannel, 'publish');
    await pumpApp(tester);
    adoptUiContainer(container);
    addTearDown(() => adoptUiContainer(null));
    container.listen(quickActionsProvider, (_, _) {});
    await hostCalls(tester, quickActionsChannel, 'connect');
    await coreTakesTheStart(tester);
    await coreConnects(tester);

    unawaited(onNotificationDisconnect(VpnDisconnectSource.notification));
    await pumpFrames(tester);
    expect(publications.last['sessionEnding'], isTrue);
    expect(publications.last['connectOverStop'], isFalse);
    expect(publications.last['connectWaits'], isFalse);

    await hostCalls(tester, quickActionsChannel, 'connect');
    expect(publications.last['sessionEnding'], isFalse);
    expect(publications.last['connectWaits'], isTrue);

    await hostCalls(tester, quickActionsChannel, 'disconnect');
    expect(publications.last['sessionEnding'], isTrue);
    expect(publications.last['connectOverStop'], isFalse);
    expect(publications.last['connectWaits'], isFalse);

    await hostCalls(tester, quickActionsChannel, 'connect');
    vpn.emit(VpnStatus.disconnected);
    await pumpFrames(tester);
    expect(vpn.elevationAllowed, hasLength(2));
    expect(container.read(statusPhaseProvider), ConnectionPhase.connected);
    expect(publications.last['connectWaits'], isFalse);
  }, variant: _android);
}
