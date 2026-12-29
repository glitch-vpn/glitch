// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/quick_actions.dart';
import 'package:glitch/app/windows_tray.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/proxy_settings.dart' show SessionProxy;
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/service_resume.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/system_proxy.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/connect_steps.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/link_lost.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_device_network.dart';
import '../support/fake_system_proxy.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/link_verdicts.dart';
import '../support/reporting_core.dart';
import '../support/window_manager_channel.dart';

class _TrayHome extends HomeController {
  _TrayHome([this.selection]);

  final ServerSelection? selection;
  final connectFinished = Completer<Result<void, ConnectFailure>>();
  int connects = 0;
  int disconnects = 0;
  Future<void> restoring = Future.value();

  @override
  Future<void> get selectionRestored => restoring;

  @override
  HomeState build() => HomeState(selection: selection);

  @override
  Future<Result<void, ConnectFailure>> connect() {
    connects++;
    return connectFinished.future;
  }

  @override
  Future<void> disconnect() async {
    disconnects++;
  }
}

class _TrayVpn extends FakeVpnService {
  final stopReported = Completer<void>();

  int quits = 0;
  int sessionEnds = 0;

  @override
  Future<void> stopForQuit(Future<Result<void, ConnectFailure>> ready) {
    quits++;
    return stopReported.future;
  }

  @override
  Future<void> stopForEndSession(Future<Result<void, ConnectFailure>> ready) {
    sessionEnds++;
    return stopReported.future;
  }
}

class _TrayServiceResume extends ServiceResume {
  @override
  ServiceResumeState build() => ServiceResumeState.none;

  void report(ServiceResumeState resume) => state = resume;
}

final _phaseProvider = NotifierProvider<_TrayPhase, ConnectionPhase>(
  _TrayPhase.new,
);

class _TrayPhase extends Notifier<ConnectionPhase> {
  @override
  ConnectionPhase build() => ConnectionPhase.disconnected;

  void report(ConnectionPhase phase) => state = phase;
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final words = AppLocale.en.buildSync();

  test('only a sign-in launch starts with no window', () {
    expect(startsInWindowsTray([]), isFalse);
    expect(startsInWindowsTray(['--tray']), isTrue);
    expect(startsInWindowsTray(['--tray', '--glitch-admin-elevated']), isFalse);
    expect(startsInWindowsTray(['--glitch-admin-elevated']), isFalse);
    expect(startsInWindowsTray(['--after-update']), isFalse);
    expect(startsInWindowsTray(['--tray', 'glitch://example']), isFalse);
  });

  // Read, not run: main takes Windows from Platform, which no test can set.
  test('a start heeds its arguments on Windows alone', () {
    final lines = File(
      'lib/main.dart',
    ).readAsLinesSync().where((line) => line.contains('arguments'));
    expect(lines.first, contains('Future<void> main('));
    expect(
      lines.elementAt(1).trim(),
      'if (!Platform.isWindows) arguments = const [];',
    );
  });

  test('the uninstaller\'s entry point does nothing outside Windows', () {
    final lines = File('lib/main.dart').readAsLinesSync();
    final start = lines.indexWhere(
      (line) => line.contains(' stopHotspotForUninstall('),
    );
    expect(lines[start + 1].trim(), 'if (!Platform.isWindows) return;');
  });

  test('the elevated argument continues the connect that asked for it', () {
    expect(elevatedConnectArgument, '--glitch-admin-elevated');
    expect(elevatedConnectLaunch([]), isFalse);
    expect(elevatedConnectLaunch(['--tray']), isFalse);
    expect(elevatedConnectLaunch(['glitch://example']), isFalse);
    expect(elevatedConnectLaunch(['--glitch-admin-elevated']), isTrue);
    expect(
      elevatedConnectLaunch(['--tray', '--glitch-admin-elevated']),
      isTrue,
    );
  });

  test('the after-update argument is the one the installer passes', () {
    expect(afterUpdateArgument, '--after-update');
    expect(afterUpdateLaunch([]), isFalse);
    expect(afterUpdateLaunch(['--tray']), isFalse);
    expect(afterUpdateLaunch(['glitch://example']), isFalse);
    expect(afterUpdateLaunch(['--after-update']), isTrue);
    expect(afterUpdateLaunch(['--tray', '--after-update']), isTrue);
  });

  for (final (phase, icon, status, action, enabled) in [
    (
      ConnectionPhase.disconnected,
      WindowsTrayIcon.disconnected,
      'Not connected',
      'Connect',
      true,
    ),
    (
      ConnectionPhase.connecting,
      WindowsTrayIcon.connecting,
      'Connecting to Amsterdam 2…',
      'Disconnect',
      true,
    ),
    (
      ConnectionPhase.connected,
      WindowsTrayIcon.connected,
      'Connected to Amsterdam 2',
      'Disconnect',
      true,
    ),
    (
      ConnectionPhase.disconnecting,
      WindowsTrayIcon.connected,
      'Connected to Amsterdam 2',
      'Connect',
      true,
    ),
    (
      ConnectionPhase.error,
      WindowsTrayIcon.error,
      'Connection failed',
      'Connect',
      true,
    ),
  ]) {
    test('${phase.name} maps to the K49 tray icon, tooltip and menu', () {
      final menu = trayMenu((
        phase: phase,
        reconnecting: false,
        server: 'Amsterdam 2',
        poolSize: null,
        hasServers: true,
      ), words);
      expect(menu.icon, icon);
      expect(menu.status, status);
      expect(menu.tooltip, 'Glitch\n$status');
      expect(menu.action, action);
      expect(menu.actionDisconnects, action == 'Disconnect');
      expect(menu.actionEnabled, enabled);
      expect(menu.showWindow, 'Show window');
      expect(menu.quit, 'Quit Glitch');
      expect(menu.serverLine, isNull);
    });
  }

  test('a disconnected proxy names that it is not running', () {
    final menu = trayMenu(
      (
        phase: ConnectionPhase.disconnected,
        reconnecting: false,
        server: null,
        poolSize: null,
        hasServers: true,
      ),
      words,
      mode: ConnectionMode.proxy,
    );
    expect(menu.status, 'Proxy not running');
    expect(menu.serverLine, isNull);
    expect(menu.tooltip, 'Glitch\nProxy not running');
  });

  test('a running proxy leads with its address, the server under it', () {
    TrayMenu running(
      ConnectionMode mode, {
      ConnectionPhase phase = ConnectionPhase.connected,
      String? server = 'Amsterdam 2',
      int? poolSize,
      int? port = 10808,
    }) => trayMenu(
      (
        phase: phase,
        reconnecting: false,
        server: server,
        poolSize: poolSize,
        hasServers: true,
      ),
      words,
      mode: mode,
      proxyPort: port,
    );

    for (final (menu, status, server) in [
      (running(ConnectionMode.proxy), 'Proxy 127.0.0.1:10808', 'Amsterdam 2'),
      (
        running(ConnectionMode.systemProxy, server: null, poolSize: 4),
        'System proxy 127.0.0.1:10808',
        'Balancing across 4 servers',
      ),
      (running(ConnectionMode.proxy, port: null), 'Proxy', 'Amsterdam 2'),
      (
        running(ConnectionMode.proxy, phase: ConnectionPhase.disconnecting),
        'Proxy 127.0.0.1:10808',
        'Amsterdam 2',
      ),
    ]) {
      expect(menu.status, status);
      expect(menu.serverLine, server);
      expect(menu.tooltip, 'Glitch\n$status\n$server');
    }
    final connecting = running(
      ConnectionMode.proxy,
      phase: ConnectionPhase.connecting,
    );
    expect(connecting.status, 'Connecting to Amsterdam 2…');
    expect(connecting.serverLine, isNull);
  });

  test('the tooltip shortens a long server name and keeps the address', () {
    final server = 'Amsterdam ' * 10;
    final menu = trayMenu(
      (
        phase: ConnectionPhase.connected,
        reconnecting: false,
        server: server,
        poolSize: null,
        hasServers: true,
      ),
      words,
      mode: ConnectionMode.systemProxy,
      proxyPort: 15808,
    );

    expect(menu.tooltip, hasLength(maximumTrayTooltip));
    expect(
      menu.tooltip,
      startsWith('Glitch\nSystem proxy 127.0.0.1:15808\nAmsterdam '),
    );
    expect(menu.tooltip, endsWith('…'));
    expect(menu.serverLine, server);
  });

  for (final phase in [ConnectionPhase.connected, ConnectionPhase.connecting]) {
    test('a lost link reads Reconnecting while ${phase.name}', () {
      final container = ProviderContainer.test(
        overrides: [
          serverGroupsProvider().overrideWith((_) => const AsyncData([])),
          homeControllerProvider.overrideWith(
            () => _TrayHome(const SelectedServer(1)),
          ),
          liveConnectionProvider.overrideWithValue(null),
          connectionPhaseProvider.overrideWithValue(phase),
          linkLostProvider.overrideWithBuild((_, _) => true),
        ],
      );
      final menu = trayMenu(container.read(trayConnectionProvider), words);
      expect(menu.icon, WindowsTrayIcon.connecting);
      expect(menu.status, 'Reconnecting');
      expect(menu.action, 'Disconnect');
      expect(menu.actionEnabled, isTrue);
    });
  }

  test('Connect is disabled with no servers, including after an error', () {
    for (final phase in [ConnectionPhase.disconnected, ConnectionPhase.error]) {
      final menu = trayMenu((
        phase: phase,
        reconnecting: false,
        server: null,
        poolSize: null,
        hasServers: false,
      ), words);
      expect(menu.action, 'Connect');
      expect(menu.actionEnabled, isFalse);
    }
  });

  test('the tray says why a connect failed', () {
    final menu = trayMenu(
      (
        phase: ConnectionPhase.error,
        reconnecting: false,
        server: null,
        poolSize: null,
        hasServers: true,
      ),
      words,
      cause: const FailedConnect(ServiceNotRunning()),
    );
    expect(menu.icon, WindowsTrayIcon.error);
    expect(menu.status, 'Connection failed');
    expect(menu.cause, words.connectFailure.serviceNotRunning);
    expect(menu.actionEnabled, isTrue);
  });

  test('the tray waits for the network', () {
    final menu = trayMenu(
      (
        phase: ConnectionPhase.connected,
        reconnecting: true,
        server: 'A',
        poolSize: null,
        hasServers: true,
      ),
      words,
      cause: const NoNetwork(),
    );
    expect(menu.icon, WindowsTrayIcon.connecting);
    expect(menu.status, words.home.status.waitingForNetwork);
    expect(menu.cause, words.common.noInternet);
    expect(menu.actionDisconnects, isTrue);
  });

  test('a cause fits the tooltip beside the kill switch', () async {
    for (final locale in AppLocale.values) {
      final menu = trayMenu(
        (
          phase: ConnectionPhase.error,
          reconnecting: false,
          server: null,
          poolSize: null,
          hasServers: true,
        ),
        await locale.build(),
        cause: const FailedConnect(ConsentClosedAtOnce()),
        holdsTraffic: true,
      );
      expect(
        menu.tooltip.length,
        lessThanOrEqualTo(maximumTrayTooltip),
        reason: locale.languageCode,
      );
    }
  });

  test('the tray names the live server and falls back to the selection', () {
    final provider = subscriptionProvider(2, 'Provider');
    final selected = savedServer(1, 'Selected', providerId: 2);
    final picked = savedServer(2, 'Live pick', providerId: 2);
    final groups = [
      ServerGroup(
        key: const ProviderGroupKey(2),
        kind: ServerGroupKind.subscription,
        provider: provider,
        members: [OwnMember(server: selected, owner: provider)],
      ),
    ];
    for (final (selection, live, name, poolSize, phase) in [
      (
        const SelectedBalancer(ProviderGroupKey(2)),
        LiveSavedServer(provider: provider, server: picked),
        'Live pick',
        null,
        ConnectionPhase.connected,
      ),
      (
        const SelectedServer(1),
        const LiveUnsavedServer(name: 'Unsaved exit', protocol: null),
        'Unsaved exit',
        null,
        ConnectionPhase.connected,
      ),
      (
        const SelectedBalancer(ProviderGroupKey(2)),
        const LiveBalancedPool(3),
        null,
        3,
        ConnectionPhase.connected,
      ),
      (
        const SelectedServer(1),
        null,
        'Selected',
        null,
        ConnectionPhase.connecting,
      ),
    ]) {
      final container = ProviderContainer.test(
        overrides: [
          serverGroupsProvider().overrideWith((_) => AsyncData(groups)),
          homeControllerProvider.overrideWith(() => _TrayHome(selection)),
          liveConnectionProvider.overrideWithValue(live),
          connectionPhaseProvider.overrideWithValue(phase),
        ],
      );
      final connection = container.read(trayConnectionProvider);
      expect(connection, (
        phase: phase,
        reconnecting: false,
        server: name,
        poolSize: poolSize,
        hasServers: true,
      ));
      if (poolSize != null) {
        expect(
          trayMenu(connection, words).status,
          words.tray.status.connected(
            server: words.connectionInfo.live.balancing(n: poolSize),
          ),
        );
      }
    }
  });

  test(
    'both switches are read back from Windows after reopening the app',
    () async {
      final stored = <String, bool>{};
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        windowsTrayChannel,
        (call) async => switch (call.method) {
          'readSettings' => stored,
          'setMinimizeOnClose' =>
            stored['minimizeOnClose'] = call.arguments as bool,
          'setLaunchAtSignIn' =>
            stored['launchAtSignIn'] = call.arguments as bool,
          _ => throw MissingPluginException(),
        },
      );
      addTearDown(() {
        binding.defaultBinaryMessenger.setMockMethodCallHandler(
          windowsTrayChannel,
          null,
        );
      });

      final first = ProviderContainer.test();
      expect(
        await first.read(windowsTrayPreferencesProvider.future),
        defaultWindowsTraySettings,
      );
      final settings = first.read(windowsTrayPreferencesProvider.notifier);
      expect(
        await settings.set(WindowsTraySwitch.minimizeOnClose, false),
        isA<Ok>(),
      );
      expect(
        await settings.set(WindowsTraySwitch.launchAtSignIn, true),
        isA<Ok>(),
      );

      final reopened = ProviderContainer.test();
      expect(await reopened.read(windowsTrayPreferencesProvider.future), (
        minimizeOnClose: false,
        launchAtSignIn: true,
        firstCloseNotified: false,
      ));
    },
  );

  test(
    'the first close notice is shown after hide and survives restart',
    () async {
      var notified = false;
      final events = <String>[];
      FirstTrayCloseNotice newNotice() => FirstTrayCloseNotice(
        wasNotified: () async => notified,
        show: () async {
          events.add('notice');
          return true;
        },
        markNotified: () async => notified = true,
      );
      WindowsCloseRequests newWindow() => WindowsCloseRequests(
        shouldHide: () async => true,
        hide: () async => events.add('hide'),
        notify: newNotice().afterHide,
        stopTunnel: () async => events.add('stop'),
        exit: () async => events.add('exit'),
      );

      final first = newWindow();
      await first.close();
      await first.close();
      await newWindow().close();

      expect(notified, isTrue);
      expect(events, ['hide', 'notice', 'hide', 'hide']);
    },
  );

  test(
    'a refused Windows notice does not spend the first-close flag',
    () async {
      var notified = false;
      var attempts = 0;
      final notice = FirstTrayCloseNotice(
        wasNotified: () async => notified,
        show: () async => ++attempts == 2,
        markNotified: () async => notified = true,
      );
      await notice.afterHide();
      expect(notified, isFalse);
      await notice.afterHide();
      expect(notified, isTrue);
    },
  );

  // The Settings goldens do not exercise events from the native tray or window.
  group('Windows tray channels', () {
    final messenger = binding.defaultBinaryMessenger;
    late _TrayHome home;
    late _TrayVpn vpn;
    late List<String> windowCalls;
    late List<String> trayCalls;
    late List<Map<Object?, Object?>> trayUpdates;
    late List<Map<Object?, Object?>> trayNotices;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      home = _TrayHome();
      vpn = _TrayVpn();
      addTearDown(vpn.blockReports.close);
      windowCalls = [];
      trayCalls = [];
      trayUpdates = [];
      trayNotices = [];
      mockWindowManager((call) async {
        windowCalls.add(call.method);
        return call.method == 'isMinimized' ? false : null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(windowsTrayChannel, null);
      });
    });

    Future<ProviderContainer> start({
      bool shouldHide = true,
      bool hasIcon = true,
      bool hasServers = true,
      ConnectionMode? runningMode,
      bool Function()? appOnScreen,
      VpnService? service,
      ActiveConnection? active,
      ConnectSteps steps = const {},
      List<ServerGroup>? groups,
      FakeDeviceNetwork? network,
      ServiceResume? resume,
    }) async {
      messenger.setMockMethodCallHandler(windowsTrayChannel, (call) async {
        trayCalls.add(call.method);
        if (call.method == 'update') {
          trayUpdates.add(call.arguments as Map<Object?, Object?>);
        }
        if (call.method == 'showNotice') {
          trayNotices.add(call.arguments as Map<Object?, Object?>);
        }
        return switch (call.method) {
          'update' when !hasIcon => throw PlatformException(code: 'NO_ICON'),
          'update' || 'showNotice' => true,
          'readSettings' => {'minimizeOnClose': shouldHide},
          _ => null,
        };
      });
      final container = ProviderContainer.test(
        overrides: [
          homeControllerProvider.overrideWith(() => home),
          if (groups != null)
            serverGroupsProvider().overrideWith((_) => AsyncData(groups)),
          if (network != null) deviceNetworkProvider.overrideWithValue(network),
          connectStepsProvider.overrideWithValue(steps),
          vpnServiceProvider.overrideWithValue(service ?? vpn),
          vpnInitializationProvider.overrideWith((_) async => const Ok(null)),
          if (resume != null) serviceResumeProvider.overrideWith(() => resume),
          trayConnectionProvider.overrideWith(
            (ref) => (
              phase: ref.watch(connectionPhaseProvider),
              reconnecting: ref.watch(linkLostProvider),
              server: null,
              poolSize: null,
              hasServers: hasServers,
            ),
          ),
          if (service == null)
            connectionPhaseProvider.overrideWith(
              (ref) => ref.watch(_phaseProvider),
            ),
          if (active != null)
            activeConnectionProvider.overrideWithValue(active)
          else
            runningProxyProvider.overrideWithValue(
              runningMode == null
                  ? null
                  : SessionProxy(mode: runningMode, port: 10808),
            ),
          appOnScreenProvider.overrideWithValue(appOnScreen ?? () => true),
        ],
      );
      expect(await container.read(windowsTrayProvider.future), hasIcon);
      return container;
    }

    Future<void> send(MethodChannel channel, MethodCall call) async {
      final reply = await messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(call),
        null,
      );
      channel.codec.decodeEnvelope(reply!);
    }

    Future<void> trayAction(String name) =>
        send(windowsTrayChannel, MethodCall(name));

    test(
      'a refused sole subscription server keeps Update after a network loss',
      () async {
        final provider = subscriptionProvider(2, 'Example VPN');
        final network = FakeDeviceNetwork();
        var onScreen = true;
        final container = await start(
          appOnScreen: () => onScreen,
          network: network,
          groups: [
            ServerGroup(
              key: ProviderGroupKey(provider.id),
              kind: ServerGroupKind.subscription,
              provider: provider,
              members: [
                OwnMember(
                  server: savedServer(
                    11,
                    'Amsterdam 1',
                    providerId: provider.id,
                  ),
                  owner: provider,
                ),
              ],
            ),
          ],
        );
        container.read(_phaseProvider.notifier).report(ConnectionPhase.error);
        container
            .read(standingConnectFailureProvider.notifier)
            .tell(const NoEngineCarriesGroup());
        await pumpEventQueue();
        expect(trayUpdates.last['stepLabel'], words.serverSelection.update);
        vpn.reportBlock(on: true);
        await pumpEventQueue();
        expect(trayUpdates.last['killSwitchHolds'], words.home.killSwitchHolds);
        expect(trayUpdates.last['stepLabel'], words.serverSelection.update);
        onScreen = false;
        network.leave();
        await pumpEventQueue();
        expect(trayUpdates.last['cause'], words.common.noInternet);
        network.arrive();
        await pumpEventQueue();
        expect(trayUpdates.last['stepLabel'], words.serverSelection.update);
        expect(trayNotices, isEmpty);

        await container
            .read(serverRecoveryUpdateProvider.notifier)
            .refresh(11, (onUpdated) async => onUpdated());
        await pumpEventQueue();
        expect(trayUpdates.last['stepLabel'], words.home.empty.action);
      },
    );

    test(
      'the native menu and tooltip show a reported block while held',
      () async {
        final container = await start();
        final phase = container.read(_phaseProvider.notifier);
        final line = words.home.killSwitchHolds;
        expect(trayUpdates.last['killSwitchHolds'], isNull);
        expect(trayUpdates.last['tooltip'], 'Glitch\nNot connected');

        void report({required bool on}) => vpn.reportBlock(on: on);

        report(on: true);
        await pumpEventQueue();
        expect(trayUpdates.last['killSwitchHolds'], line);
        expect(trayUpdates.last['tooltip'], 'Glitch\nNot connected\n$line');

        phase.report(ConnectionPhase.connecting);
        await pumpEventQueue();
        expect(trayUpdates.last['killSwitchHolds'], isNull);
        expect(trayUpdates.last['tooltip'], isNot(contains(line)));

        phase.report(ConnectionPhase.error);
        await pumpEventQueue();
        expect(trayUpdates.last['killSwitchHolds'], line);
        expect(trayUpdates.last['tooltip'], 'Glitch\nConnection failed\n$line');

        report(on: false);
        await pumpEventQueue();
        expect(trayUpdates.last['killSwitchHolds'], isNull);
        expect(trayUpdates.last['tooltip'], 'Glitch\nConnection failed');
      },
    );

    for (final (onScreen, notices) in [(false, 1), (true, 0)]) {
      test('notices of a sign-in launch that needs the administrator, the '
          'window on screen: $onScreen', () async {
        final container = await start(appOnScreen: () => onScreen);
        expect(trayCalls, isNot(contains('showNotice')));

        container.read(launchNeedsAdministratorProvider).complete();
        await pumpEventQueue();

        expect(trayNotices, [
          for (var i = 0; i < notices; i++)
            {
              'title': '',
              'body': "VPN isn't connected. Administrator rights needed",
              'connects': false,
            },
        ]);
      });
    }

    for (final (onScreen, holds, notices) in [
      (false, true, 1),
      (true, true, 0),
      (false, false, 0),
    ]) {
      test('notices of a sign-in that did not connect, the window on screen: '
          '$onScreen, the kill switch holding: $holds', () async {
        final container = await start(appOnScreen: () => onScreen);
        vpn.reportBlock(on: holds);
        await pumpEventQueue();

        container.read(launchSignedInUnconnectedProvider).complete();
        await pumpEventQueue();

        expect(trayNotices, [
          for (var i = 0; i < notices; i++)
            {
              'title': words.tray.signInKillSwitch,
              'body': 'Connect',
              'connects': true,
            },
        ]);
      });
    }

    test(
      'a press on the sign-in notice connects and opens no window',
      () async {
        home = _TrayHome(const SelectedAllProviders());
        await start(appOnScreen: () => false);
        windowCalls.clear();

        final pressed = trayAction('noticeConnect');
        await pumpEventQueue();
        home.connectFinished.complete(const Ok(null));
        await pressed;

        expect(home.connects, 1);
        expect(windowCalls, isNot(contains('show')));
      },
    );

    test('a press on it leaves a connect begun meanwhile to go on', () async {
      home = _TrayHome(const SelectedAllProviders());
      final restored = Completer<void>();
      home.restoring = restored.future;
      final container = await start(appOnScreen: () => false);

      final pressed = trayAction('noticeConnect');
      await pumpEventQueue();
      container
          .read(_phaseProvider.notifier)
          .report(ConnectionPhase.connecting);
      restored.complete();
      await pressed;

      expect(home.connects, 0);
      expect(home.disconnects, 0);
    });

    test('a press on it with no server chosen opens the window', () async {
      await start(appOnScreen: () => false);
      windowCalls.clear();

      await trayAction('noticeConnect');

      expect(home.connects, 0);
      expect(windowCalls, contains('show'));
    });

    for (final (mode, onScreen, notices) in [
      (ConnectionMode.systemProxy, false, 1),
      (ConnectionMode.systemProxy, true, 0),
      (ConnectionMode.proxy, false, 0),
      (null, false, 0),
    ]) {
      test('notices of an error that ends ${mode?.name ?? 'a VPN'}, '
          'the window on screen: $onScreen', () async {
        final container = await start(
          runningMode: mode,
          appOnScreen: () => onScreen,
        );
        final phase = container.read(_phaseProvider.notifier);
        for (final next in [
          ConnectionPhase.connecting,
          ConnectionPhase.connected,
          ConnectionPhase.error,
          ConnectionPhase.connecting,
          ConnectionPhase.error,
        ]) {
          phase.report(next);
          await pumpEventQueue();
        }
        expect(
          trayCalls.where((method) => method == 'showNotice'),
          hasLength(notices),
        );
      });
    }

    group('a System proxy session out of sight', () {
      late FakeSystemProxy setting;
      late ReportingCore core;
      late VpnService service;

      setUp(() {
        setting = FakeSystemProxy();
        core = ReportingCore(setting);
        service = VpnService(
          core: core,
          isWindows: true,
          systemProxy: setting,
          initializeCore: () async {},
          readLinkedEngines: () async => const {VpnEngine.xray},
        );
        addTearDown(service.dispose);
        GlitchVpnCore.debugCheckLinksJsonProvider = stubCheckLinksJson(
          (link, _) => defaultStubVerdict(link),
        );
        addTearDown(() => GlitchVpnCore.debugCheckLinksJsonProvider = null);
      });

      Future<void> connect() async {
        await start(
          runningMode: ConnectionMode.systemProxy,
          appOnScreen: () => false,
          service: service,
        );
        await service.connect(
          servers: const [
            ParsedServer(
              rawLink: 'vless://uuid@vless.example.com:443?security=tls',
              protocol: ServerProtocol.vless,
              name: 'vless',
              host: 'vless.example.com',
              port: 443,
            ),
          ],
          notification: testNotificationTexts,
          preferences: preferences(connectionMode: ConnectionMode.systemProxy),
        );
        await pumpEventQueue();
        core.report(VpnStatus.connected);
        await pumpEventQueue();
      }

      int notices() => trayCalls.where((name) => name == 'showNotice').length;

      test('is never called connected where Windows refused it', () async {
        setting.pointOutcome = const SystemProxyPolicyForbids();
        await connect();
        expect(service.status.status, VpnStatus.error);
        expect(trayUpdates.map((update) => update['icon']), [
          'disconnected',
          'connecting',
          'error',
        ]);
        expect(trayNotices.single, {
          'title': words.connectFailure.systemProxyRefused,
          'body': words.tray.status.failed,
          'connects': false,
        });
      });

      for (final (end, expected) in [
        (VpnStatus.error, 1),
        (VpnStatus.disconnected, 1),
      ]) {
        test('raises a notice when it ends in ${end.name} unasked', () async {
          await connect();
          expect(trayUpdates.last['icon'], 'connected');
          core.report(end);
          await pumpEventQueue();
          expect(notices(), expected);
        });
      }

      test('raises none for a disconnect', () async {
        await connect();
        await service.disconnect();
        await pumpEventQueue();
        expect(service.status.status, VpnStatus.disconnected);
        expect(notices(), 0);
      });
    });

    test('a session that lost the setting reads Proxy with its address, and '
        'raises no notice at its end', () async {
      final database = AppDatabase.inMemory();
      addTearDown(database.close);
      final active = ActiveConnection(vpn, SettingsRepository(database));
      await active.restored;
      await active.started(
        [1],
        proxy: const SessionProxy(
          mode: ConnectionMode.systemProxy,
          port: 10808,
        ),
      );
      vpn.emit(VpnStatus.connected);
      active.settled();
      final container = await start(active: active, appOnScreen: () => false);
      final phase = container.read(_phaseProvider.notifier);
      phase.report(ConnectionPhase.connected);
      await pumpEventQueue();
      expect(trayUpdates.last['status'], 'System proxy 127.0.0.1:10808');

      vpn.takeSystemProxy();
      await pumpEventQueue();
      expect(trayUpdates.last['status'], 'Proxy 127.0.0.1:10808');
      expect(
        trayUpdates.last['tooltip'],
        'Glitch\nProxy 127.0.0.1:10808\nAuto',
      );

      phase.report(ConnectionPhase.error);
      await pumpEventQueue();
      expect(trayCalls, isNot(contains('showNotice')));
    });

    test('connect and disconnect honor the state and quit guards', () async {
      final container = await start();
      final phase = container.read(_phaseProvider.notifier);
      await trayAction('disconnect');
      expect(home.disconnects, 0);
      final connecting = trayAction('connect');
      await pumpEventQueue();
      phase.report(ConnectionPhase.connecting);
      await pumpEventQueue();
      expect(trayUpdates.last['actionEnabled'], isTrue);
      expect(trayUpdates.last['actionDisconnects'], isTrue);
      await trayAction('connect');
      expect(home.connects, 1);
      expect(home.disconnects, 1);
      home.connectFinished.complete(const Ok(null));
      await connecting;
      phase.report(ConnectionPhase.connected);
      await trayAction('connect');
      await trayAction('disconnect');
      expect(home.connects, 1);
      expect(home.disconnects, 2);
      phase.report(ConnectionPhase.disconnecting);
      await trayAction('disconnect');
      expect(home.disconnects, 2);

      final quitting = trayAction('quit');
      await pumpEventQueue();
      expect(vpn.quits, 1);
      expect(trayCalls, isNot(contains('finishQuit')));
      phase.report(ConnectionPhase.disconnected);
      await trayAction('connect');
      phase.report(ConnectionPhase.connected);
      await trayAction('disconnect');
      expect(home.connects, 1);
      expect(home.disconnects, 2);
      vpn.stopReported.complete();
      await quitting;
      expect(trayCalls.where((method) => method == 'finishQuit'), hasLength(1));
      expect(windowCalls, isEmpty);
    });

    test('the tray says the VPN is off until it comes back', () async {
      final container = await start(service: vpn, appOnScreen: () => false);
      await container.read(activeConnectionProvider).started([1]);
      vpn.emit(VpnStatus.connected);
      vpn.reportBlock(on: true);
      await pumpEventQueue();
      vpn.emit(VpnStatus.error, reason: 'service stopped');
      await pumpEventQueue();
      expect(trayUpdates.last['status'], 'Reconnecting');
      expect(trayNotices, isEmpty);
      vpn.reportBlock(on: false);
      await pumpEventQueue();
      const status = 'VPN is off, connecting';
      expect(trayUpdates.last['status'], status);
      expect(trayUpdates.last['tooltip'], contains(status));
      expect(trayUpdates.last['actionDisconnects'], isTrue);
      expect(trayNotices.single['body'], status);
      expect(trayNotices.single['tunnelGone'], isTrue);
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();
      expect(
        trayCalls.where((call) => call == 'dismissTunnelNotice'),
        hasLength(1),
      );
    });

    test('the tray shows no second notice after recovery times out', () async {
      final resume = _TrayServiceResume();
      await start(service: vpn, appOnScreen: () => false, resume: resume);
      vpn.emit(VpnStatus.connected);
      vpn.reportBlock(on: false);
      await pumpEventQueue();
      resume.report(ServiceResumeState.waiting);
      vpn.emit(VpnStatus.error, reason: 'service stopped');
      await pumpEventQueue();
      const status = 'VPN is off, connecting';
      expect(trayNotices.single['body'], status);

      resume.report(ServiceResumeState.notBack);
      await pumpEventQueue();
      expect(trayCalls, contains('dismissTunnelNotice'));
      vpn.emit(VpnStatus.connecting);
      await pumpEventQueue();

      expect(trayUpdates.last['status'], status);
      expect(trayNotices, hasLength(1));
    });

    for (final (leaving, action) in [
      ('Quit', 'quit'),
      ('the end of the Windows session', 'endSession'),
    ]) {
      test('$leaving stops waiting for the VPN service', () async {
        final container = await start();
        container.listen(serviceResumeProvider, (_, _) {});
        await container.read(activeConnectionProvider).started([1]);
        vpn.emit(VpnStatus.error, reason: 'service stopped');
        await pumpEventQueue();
        expect(
          container.read(serviceResumeProvider),
          ServiceResumeState.waiting,
        );

        final left = trayAction(action);
        await pumpEventQueue();

        expect(container.read(serviceResumeProvider), ServiceResumeState.none);
        vpn.stopReported.complete();
        await left;
      });
    }

    for (final onScreen in [true, false]) {
      test('a lost tunnel is named until the next connect, '
          'the window on screen: $onScreen', () async {
        final container = await start(appOnScreen: () => onScreen);
        final phase = container.read(_phaseProvider.notifier);
        final lost = words.connectFailure.tunnelLost;

        phase.report(ConnectionPhase.connected);
        vpn.emit(VpnStatus.connected);
        await pumpEventQueue();
        phase.report(ConnectionPhase.error);
        vpn.loseTunnel();
        await pumpEventQueue();
        final failed = words.tray.status.failed;
        expect(trayUpdates.last['status'], failed);
        expect(trayUpdates.last['cause'], lost);
        expect(trayUpdates.last['tooltip'], 'Glitch\n$failed\n$lost');
        expect(trayNotices, [
          if (!onScreen)
            {
              'title': lost,
              'body': words.tray.status.failed,
              'connects': false,
            },
        ]);

        // The next failure is not this loss.
        phase.report(ConnectionPhase.connecting);
        vpn.emit(VpnStatus.connecting);
        phase.report(ConnectionPhase.error);
        vpn.emit(VpnStatus.error, reason: 'service stopped');
        await pumpEventQueue();
        expect(trayUpdates.last['status'], failed);
        expect(trayUpdates.last['cause'], isNull);
        expect(trayNotices, hasLength(onScreen ? 0 : 1));
      });
    }

    test(
      'the cause\'s step stands in the menu where it can be taken',
      () async {
        final container = await start(
          steps: {ConnectStep.changePort: (_, _) {}},
        );
        final phase = container.read(_phaseProvider.notifier);
        final standing = container.read(
          standingConnectFailureProvider.notifier,
        );
        phase.report(ConnectionPhase.error);

        standing.tell(const ProxyPortInUse(10808));
        await pumpEventQueue();
        expect(trayUpdates.last['step'], ConnectStep.changePort.name);
        expect(trayUpdates.last['stepLabel'], words.home.action.changePort);
        Future<void> press(ConnectStep step) =>
            send(windowsTrayChannel, MethodCall('step', step.name));
        // A menu that stood open keeps the button of an earlier failure.
        await press(ConnectStep.openRule);
        expect(container.read(connectStepRequestsProvider), 0);
        await press(ConnectStep.changePort);
        expect(container.read(connectStepRequestsProvider), 1);

        standing.tell(const TunnelSetupFailed());
        await pumpEventQueue();
        expect(trayUpdates.last['cause'], words.connectFailure.other);
        expect(trayUpdates.last['step'], isNull);
      },
    );

    test('a press on a notice about the connection shows Home', () async {
      final container = await start(appOnScreen: () => false);
      container.listen(shellControllerProvider, (_, _) {});
      final shell = container.read(shellControllerProvider.notifier);
      ShellDestination page() =>
          container.read(shellControllerProvider).destination;

      await trayAction('windowClose');
      await pumpEventQueue();
      expect(trayNotices, hasLength(1));
      shell.select(ShellDestination.settings);
      await trayAction('noticeOpened');
      expect(page(), ShellDestination.settings);

      container.read(_phaseProvider.notifier).report(ConnectionPhase.error);
      container
          .read(standingConnectFailureProvider.notifier)
          .tell(const TunnelSetupFailed());
      await pumpEventQueue();
      expect(trayNotices, hasLength(2));
      await trayAction('noticeOpened');
      expect(page(), ShellDestination.home);
    });

    test('connect does nothing without servers', () async {
      await start(hasServers: false);
      await trayAction('connect');
      expect(home.connects, 0);
    });

    test(
      'native close hides, notifies once and leaves the VPN alone',
      () async {
        await start();
        await trayAction('windowClose');
        await trayAction('windowClose');
        expect(windowCalls, ['hide', 'hide']);
        expect(trayCalls, [
          'listenForWindowClose',
          'update',
          'readSettings',
          'showNotice',
          'setFirstCloseNotified',
        ]);
        expect(vpn.quits, 0);
      },
    );

    for (final (reason, shouldHide, hasIcon) in [
      ('with the switch off', false, true),
      ('without a tray icon', true, false),
    ]) {
      test('native close $reason waits for VPN stop before exit', () async {
        await start(shouldHide: shouldHide, hasIcon: hasIcon);
        final closing = trayAction('windowClose');
        await pumpEventQueue();
        expect(vpn.quits, 1);
        expect(trayCalls, isNot(contains('finishQuit')));
        vpn.stopReported.complete();
        await closing;
        expect(
          trayCalls.where((method) => method == 'finishQuit'),
          hasLength(1),
        );
        expect(windowCalls, isEmpty);
        expect(await binding.handleRequestAppExit(), AppExitResponse.exit);
        expect(vpn.quits, 1);
      });
    }

    test(
      'session end runs the app exit hooks even without a tray icon',
      () async {
        await start(hasIcon: false);
        final otherCleanup = Completer<void>();
        var exitRequests = 0;
        final listener = AppLifecycleListener(
          onExitRequested: () async {
            exitRequests++;
            await otherCleanup.future;
            return AppExitResponse.exit;
          },
        );
        addTearDown(listener.dispose);
        var acknowledged = false;
        final endSession = trayAction(
          'endSession',
        ).then((_) => acknowledged = true);
        await pumpEventQueue();
        expect(acknowledged, isFalse);
        expect(vpn.sessionEnds, 1);
        expect(vpn.quits, 0);
        expect(windowCalls, isEmpty);
        vpn.stopReported.complete();
        await pumpEventQueue();
        expect(exitRequests, 1);
        expect(acknowledged, isFalse);
        otherCleanup.complete();
        await endSession;
        expect(await binding.handleRequestAppExit(), AppExitResponse.exit);
        expect(vpn.sessionEnds, 1);
        expect(vpn.quits, 0);
        expect(trayCalls, isNot(contains('finishQuit')));
      },
    );
  });

  test('a refused stop does not strand a quitting app', () async {
    var exited = false;
    final window = WindowsCloseRequests(
      shouldHide: () async => false,
      hide: () async => fail('Quit must not hide to the tray'),
      notify: () async => fail('Quit must not notify'),
      stopTunnel: () async => throw StateError('Stop refused'),
      exit: () async => exited = true,
    );
    await expectLater(window.quit(), throwsStateError);
    expect(exited, isTrue);
  });
}
