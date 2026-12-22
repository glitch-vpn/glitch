// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/quick_actions.dart';
import 'package:glitch/app/system_start.dart';
import 'package:glitch/app/ui_launch.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/data/vpn/service_resume.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/data/vpn/vpn_service.dart' show StartCancelled;
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/connect_press.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_system_consents.dart';
import '../support/fake_vpn_service.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

/// Android's dialog, held open by [dialog].
class _HeldDialog extends FakeSystemConsents {
  _HeldDialog() : super(permissionIsAsked: false);

  Completer<void>? dialog;

  @override
  Future<VpnConsentAnswer> requestVpnConsent() async {
    final answer = await super.requestVpnConsent();
    await dialog?.future;
    return answer;
  }
}

class _RecoveringService extends ServiceResume {
  @override
  ServiceResumeState build() => ServiceResumeState.waiting;
}

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.buildSync();
  final disclosure = find.byType(VpnDisclosureScreen);

  late AppDatabase db;
  late FakeVpnService vpn;
  late _HeldDialog consents;
  late SettingsRepository settings;
  late ProviderContainer container;
  late List<SavedServer> servers;
  late Future<bool?> Function() readGrant;

  /// The app over two saved servers with A chosen and no VPN consent. Home
  /// hears of the settings from the store, as the app does.
  Future<void> pumpApp(
    WidgetTester tester, {
    ConnectionMode mode = ConnectionMode.vpn,
    bool granted = false,
    bool recovering = false,
    bool connectOnLaunch = false,
  }) async {
    db = inMemoryStore();
    vpn = FakeVpnService(platform: RoutingPlatform.android)
      ..reportsSteps = true;
    consents = _HeldDialog()..vpnPermissionGranted = granted;
    readGrant = () async => consents.vpnPermissionGranted;
    settings = SettingsRepository(db);
    await tester.runAsync(() async {
      final seed = ProviderContainer(
        overrides: homeOverrides(vpn: FakeVpnService(), db: db),
      );
      await seed
          .read(configRepositoryProvider)
          .addConfigs(
            'vless://uuid@a.example.com:443#A\n'
            'vless://uuid@b.example.com:443#B',
          );
      servers = await db.select(db.servers).get();
      await settings.setSelection(SelectedServer(servers.first.id));
      await settings.setConnectionMode(mode);
      await settings.setConnectOnLaunch(connectOnLaunch);
      await seed.read(activeConnectionProvider).restored;
      seed.dispose();
    });
    // The store closes a query a turn after its last listener leaves, which
    // would outlive the tree: this one stays listened to.
    final preferences = settings.watch().asBroadcastStream();
    await pumpHome(
      tester,
      root: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return const HomeShell(animate: false);
        },
      ),
      overrides: [
        ...homeOverrides(vpn: vpn, db: db, preferencesStream: preferences),
        settingsRepositoryProvider.overrideWithValue(settings),
        systemConsentsProvider.overrideWithValue(consents),
        systemPermissionReadsProvider.overrideWithValue(
          SystemPermissionReads(vpnConsent: () => readGrant()),
        ),
        routingReconnectProvider.overrideWith(reconnectHome),
        if (recovering)
          serviceResumeProvider.overrideWith(_RecoveringService.new),
      ],
    );
    await pumpFrames(tester);
  }

  Future<void> chooseMode(WidgetTester tester, ConnectionMode mode) async {
    await settings.setConnectionMode(mode);
    await pumpFrames(tester);
    expect(
      container.read(preferencesProvider).value?.connectionMode,
      mode,
      reason: 'Home has not heard of the mode',
    );
  }

  HomeController home() => container.read(homeControllerProvider.notifier);

  Element shell(WidgetTester tester) =>
      tester.element(find.byType(HomeShell, skipOffstage: false));

  Future<void> pressConnectOnHome(WidgetTester tester) async {
    final element = shell(tester);
    unawaited(pressConnect(element, element as WidgetRef, onAddConfig: () {}));
    await pumpFrames(tester);
  }

  void startPick(
    WidgetTester tester,
    SavedServer server, {
    VoidCallback? onPicked,
  }) {
    final element = shell(tester);
    unawaited(
      pickThroughDisclosure(
        element,
        element as WidgetRef,
        SelectedServer(server.id),
        onPicked: onPicked,
      ),
    );
  }

  Future<void> pickAuto(WidgetTester tester, GroupKey group) async {
    final element = shell(tester);
    unawaited(
      pickThroughDisclosure(
        element,
        element as WidgetRef,
        SelectedBalancer(group),
      ),
    );
    await pumpFrames(tester);
  }

  Future<void> pick(
    WidgetTester tester,
    SavedServer server, {
    VoidCallback? onPicked,
  }) async {
    startPick(tester, server, onPicked: onPicked);
    await pumpFrames(tester);
  }

  Future<void> pressReconnect(WidgetTester tester) async {
    unawaited(container.read(routingReconnectProvider)());
    await pumpFrames(tester);
  }

  Future<void> pressTile(WidgetTester tester) async {
    unawaited(
      tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        quickActionsChannel.name,
        quickActionsChannel.codec.encodeMethodCall(const MethodCall('connect')),
        (_) {},
      ),
    );
    await pumpFrames(tester);
  }

  /// Riverpod asserts, in debug alone, when the route over Home closes on
  /// providers that changed behind it (`_updateTickerMode`): that one error is
  /// left out here, and every other still fails the test.
  Future<void> answer(WidgetTester tester, String label) async {
    final report = FlutterError.onError;
    FlutterError.onError = (details) {
      final fromRiverpod =
          details.exceptionAsString().contains('called during build') &&
          '${details.stack}'.contains(
            'ConsumerStatefulElement._updateTickerMode',
          );
      if (!fromRiverpod) report?.call(details);
    };
    try {
      await tester.tap(
        find.descendant(
          of: find.byType(GlitchButton),
          matching: find.text(label),
        ),
      );
      await pumpFrames(tester);
    } finally {
      FlutterError.onError = report;
    }
  }

  Future<void> disconnect(WidgetTester tester) async {
    unawaited(home().disconnect());
    await pumpFrames(tester);
  }

  /// A proxy running on A, with VPN chosen and its question declined.
  Future<void> pumpProxyWithVpnChosen(WidgetTester tester) async {
    await pumpApp(tester, mode: ConnectionMode.proxy);
    await pressConnectOnHome(tester);
    expect(vpn.preferences?.connectionMode, ConnectionMode.proxy);
    await chooseMode(tester, ConnectionMode.vpn);
    await answer(tester, labels.common.notNow);
    expect(disclosure, findsNothing);
  }

  void expectProxyOnA() {
    final active = container.read(activeConnectionProvider);
    expect(vpn.elevationAllowed, hasLength(1));
    expect(vpn.disconnects, 0);
    expect(vpn.status.status, VpnStatus.connected);
    expect(active.handedOver, [servers.first.id]);
    expect(active.proxy?.mode, ConnectionMode.proxy);
  }

  Future<void> expectChoiceOnA() async {
    final chosen = SelectedServer(servers.first.id);
    expect(container.read(homeControllerProvider).selection, chosen);
    expect(await settings.readSelection(), chosen);
  }

  final replacements = <String, Future<void> Function(WidgetTester tester)>{
    'a Reconnect': pressReconnect,
    'a pick': (tester) => pick(tester, servers.last),
  };

  group('without the consent, over a running proxy', () {
    testWidgets('choosing VPN asks first and leaves the proxy running until '
        'the answer', (tester) async {
      await pumpApp(tester, mode: ConnectionMode.proxy);
      await pressConnectOnHome(tester);
      expect(disclosure, findsNothing);

      await chooseMode(tester, ConnectionMode.vpn);
      expect(disclosure, findsOneWidget);
      expectProxyOnA();

      await answer(tester, labels.common.notNow);
      expectProxyOnA();
      expect(consents.vpnConsentsRequested, 0);
      expect((await settings.read()).connectionMode, ConnectionMode.vpn);

      await chooseMode(tester, ConnectionMode.proxy);
      expect(disclosure, findsNothing);
      expectProxyOnA();
      await chooseMode(tester, ConnectionMode.vpn);
      await answer(tester, labels.common.kContinue);
      expect(vpn.replacements, hasLength(1));
      expect(vpn.preferences?.connectionMode, ConnectionMode.vpn);
      expect(vpn.connected?.single.name, 'A');
    });

    for (final MapEntry(key: press, value: start) in replacements.entries) {
      testWidgets('$press asks first and changes nothing until the answer', (
        tester,
      ) async {
        await pumpProxyWithVpnChosen(tester);

        await start(tester);
        expect(disclosure, findsOneWidget);
        expectProxyOnA();
        await expectChoiceOnA();
        await answer(tester, labels.common.notNow);

        expectProxyOnA();
        await expectChoiceOnA();

        await start(tester);
        await answer(tester, labels.common.kContinue);
        expect(consents.vpnConsentsRequested, 1);
        expect(vpn.replacements, hasLength(1));
        expect(vpn.preferences?.connectionMode, ConnectionMode.vpn);
      });

      testWidgets('a Disconnect behind the disclosure of $press asks Android '
          'nothing and starts nothing', (tester) async {
        await pumpProxyWithVpnChosen(tester);
        await start(tester);
        await disconnect(tester);

        await answer(tester, labels.common.kContinue);

        expect(consents.vpnConsentsRequested, 0);
        expect(vpn.elevationAllowed, hasLength(1));
        expect(vpn.status.status, VpnStatus.disconnected);
        expect(await settings.readSelection(), SelectedServer(servers[0].id));
      });

      testWidgets('a Disconnect behind the system dialog of $press starts '
          'nothing', (tester) async {
        await pumpProxyWithVpnChosen(tester);
        final dialog = consents.dialog = Completer<void>();
        await start(tester);
        await answer(tester, labels.common.kContinue);
        expect(consents.vpnConsentsRequested, 1);

        await disconnect(tester);
        dialog.complete();
        await pumpFrames(tester);

        expect(vpn.elevationAllowed, hasLength(1));
        expect(vpn.status.status, VpnStatus.disconnected);
      });
    }

    testWidgets('a pick closes its panel only when it goes ahead', (
      tester,
    ) async {
      await pumpProxyWithVpnChosen(tester);
      var closed = 0;
      await pick(tester, servers.last, onPicked: () => closed++);
      await answer(tester, labels.common.notNow);
      expect(closed, 0);

      await pick(tester, servers.last, onPicked: () => closed++);
      await answer(tester, labels.common.kContinue);
      expect(closed, 1);
      expect(vpn.connected?.single.name, 'B');
      expect(await settings.readSelection(), SelectedServer(servers.last.id));
    });

    testWidgets('a pick whose proxy dies behind the question is stored by Yes '
        'and starts nothing', (tester) async {
      await pumpProxyWithVpnChosen(tester);
      await pick(tester, servers.last);
      vpn.emit(VpnStatus.disconnected);
      await pumpFrames(tester);

      await answer(tester, labels.common.kContinue);

      expect(vpn.elevationAllowed, hasLength(1));
      expect(await settings.readSelection(), SelectedServer(servers.last.id));
    });

    for (final auto in [false, true]) {
      testWidgets('${auto ? "a group's Auto" : 'a server'} that goes behind '
          'its question changes nothing and is told', (tester) async {
        await pumpProxyWithVpnChosen(tester);
        final configs = container.read(configRepositoryProvider);
        if (auto) {
          await configs.toggleServerFavourite(servers.last.id);
          await pickAuto(tester, GroupKey.favourites);
        } else {
          await pick(tester, servers.last);
        }
        expect(disclosure, findsOneWidget);
        await configs.deleteServer(servers.last.id);
        await pumpFrames(tester);

        await answer(tester, labels.common.kContinue);

        expectProxyOnA();
        await expectChoiceOnA();
        expect(
          find.text(labels.connectFailure.nothingSelected),
          findsOneWidget,
        );
      });
    }

    testWidgets('a pick right after Yes finds the grant and asks nothing', (
      tester,
    ) async {
      await pumpProxyWithVpnChosen(tester);
      await pick(tester, servers.last);
      final read = Completer<bool?>();
      readGrant = () => read.future;
      await answer(tester, labels.common.kContinue);
      expect(consents.vpnConsentsRequested, 1);
      expectProxyOnA();

      final connecting = vpn.connectGate = Completer<void>();
      read.complete(true);
      await pumpFrames(tester);
      expect(container.read(sessionStartProvider), PendingStart.replacing);
      await pick(tester, servers.first);
      expect(disclosure, findsNothing);

      connecting.complete();
      await pumpFrames(tester);
      expect(vpn.connected?.single.name, 'A');
      expect(vpn.preferences?.connectionMode, ConnectionMode.vpn);
    });

    for (final MapEntry(key: press, value: start)
        in <String, Future<void> Function(WidgetTester)>{
          'Connect': pressConnectOnHome,
          'the tile': pressTile,
        }.entries) {
      testWidgets("$press pressed while a Settings row's question stands is "
          'dropped, and the grant connects nothing', (tester) async {
        await pumpApp(tester);
        readGrant = () async => consents.vpnPermissionGranted;
        bool? granted;
        unawaited(
          askVpnConsentFromSettings(
            shell(tester),
            VpnConsentAsker.killSwitchRow,
          ).then((answer) => granted = answer),
        );
        await pumpFrames(tester);

        await start(tester);
        expect(disclosure, findsOneWidget);
        await answer(tester, labels.common.kContinue);

        expect(granted, isTrue);
        expect(consents.vpnConsentsRequested, 1);
        expect(vpn.elevationAllowed, isEmpty);
        expect(vpn.connected, isNull);
        expect(vpn.status.status, VpnStatus.disconnected);
      });
    }

    testWidgets('a press while the question stands is dropped, and the first '
        'one gets the answer', (tester) async {
      await pumpProxyWithVpnChosen(tester);
      await pick(tester, servers.last);
      await pressTile(tester);
      await pressReconnect(tester);
      expect(disclosure, findsOneWidget);

      await answer(tester, labels.common.kContinue);

      expect(consents.vpnConsentsRequested, 1);
      expect(vpn.replacements, hasLength(1));
      expect(vpn.connected?.single.name, 'B');
    });

    for (final MapEntry(key: press, value: start)
        in {
          'choosing VPN': (WidgetTester tester) async {
            await chooseMode(tester, ConnectionMode.proxy);
            await chooseMode(tester, ConnectionMode.vpn);
          },
          ...replacements,
        }.entries) {
      testWidgets('a consent that cannot be read counts as missing for $press, '
          "and Android's answer counts all the same", (tester) async {
        await pumpProxyWithVpnChosen(tester);
        readGrant = () async => null;
        container.invalidate(vpnConsentProvider);
        await pumpFrames(tester);
        expect(container.read(vpnConsentProvider).hasValue, isTrue);
        expect(container.read(vpnConsentProvider).value, isNull);

        await start(tester);
        expect(disclosure, findsOneWidget);
        expectProxyOnA();

        await answer(tester, labels.common.kContinue);
        expect(consents.vpnConsentsRequested, 1);
        expect(vpn.replacements, hasLength(1));
        expect(vpn.preferences?.connectionMode, ConnectionMode.vpn);
      });
    }
  });

  group('a Connect while a proxy is being stopped', () {
    for (final chosenAfter in [true, false]) {
      testWidgets('connects once by Continue after the stop, with VPN chosen '
          '${chosenAfter ? 'after' : 'before'} it', (tester) async {
        if (chosenAfter) {
          await pumpApp(tester, mode: ConnectionMode.proxy);
          await pressConnectOnHome(tester);
        } else {
          await pumpProxyWithVpnChosen(tester);
        }
        final stop = vpn.stopGate = Completer<void>();
        await disconnect(tester);
        final element = shell(tester);
        unawaited(connectSelection(element, element as WidgetRef));
        await pumpFrames(tester);
        if (chosenAfter) await chooseMode(tester, ConnectionMode.vpn);
        expect(disclosure, findsOneWidget);
        expect(vpn.elevationAllowed, hasLength(1));

        stop.complete();
        await pumpFrames(tester);
        expect(vpn.status.status, VpnStatus.disconnected);
        expect(vpn.elevationAllowed, hasLength(1));

        await answer(tester, labels.common.kContinue);
        expect(consents.vpnConsentsRequested, 1);
        expect(vpn.elevationAllowed, hasLength(2));
        expect(vpn.preferences?.connectionMode, ConnectionMode.vpn);
        expect(vpn.connected?.single.name, 'A');
        expect(vpn.status.status, VpnStatus.connected);
      });
    }
  });

  testWidgets("Home's toggle pressed while the core reports the stop connects "
      'after Continue', (tester) async {
    await pumpProxyWithVpnChosen(tester);
    vpn.stopReportsLater = true;
    await disconnect(tester);
    expect(vpn.status.status, VpnStatus.disconnecting);
    expect(
      container.read(connectionPhaseProvider),
      ConnectionPhase.disconnecting,
    );

    await pressConnectOnHome(tester);
    expect(disclosure, findsOneWidget);
    expect(vpn.disconnects, 1);
    expect(vpn.elevationAllowed, hasLength(1));

    vpn.emit(VpnStatus.disconnected);
    await pumpFrames(tester);
    expect(vpn.elevationAllowed, hasLength(1));

    await answer(tester, labels.common.kContinue);
    expect(consents.vpnConsentsRequested, 1);
    expect(vpn.elevationAllowed, hasLength(2));
    expect(vpn.preferences?.connectionMode, ConnectionMode.vpn);
    expect(vpn.status.status, VpnStatus.connected);
  });

  group('without the consent and nothing running', () {
    testWidgets('Connect asks and calls the core after Yes alone', (
      tester,
    ) async {
      await pumpApp(tester);
      await pressConnectOnHome(tester);
      expect(disclosure, findsOneWidget);
      expect(container.read(sessionStartProvider), PendingStart.none);
      await answer(tester, labels.common.notNow);
      expect(vpn.elevationAllowed, isEmpty);

      await pressConnectOnHome(tester);
      await answer(tester, labels.common.kContinue);
      expect(vpn.elevationAllowed, hasLength(1));
    });

    testWidgets('a Disconnect while Connect reads the consent asks nothing', (
      tester,
    ) async {
      await pumpApp(tester);
      final read = Completer<bool?>();
      readGrant = () => read.future;
      container.invalidate(vpnConsentProvider);
      await pressConnectOnHome(tester);
      await disconnect(tester);
      read.complete(false);
      await pumpFrames(tester);

      expect(disclosure, findsNothing);
      expect(vpn.elevationAllowed, isEmpty);
    });

    testWidgets('a pick and a change of mode are stored and ask nothing', (
      tester,
    ) async {
      await pumpApp(tester, mode: ConnectionMode.proxy);
      await pick(tester, servers.last);
      await chooseMode(tester, ConnectionMode.vpn);

      expect(disclosure, findsNothing);
      expect(vpn.elevationAllowed, isEmpty);
      expect(await settings.readSelection(), SelectedServer(servers.last.id));
    });
  });

  group('with the consent', () {
    testWidgets('a pick and a Reconnect over a VPN begin in their own tap', (
      tester,
    ) async {
      await pumpApp(tester, granted: true);
      await pressConnectOnHome(tester);
      var closed = 0;

      startPick(tester, servers.last, onPicked: () => closed++);
      expect(closed, 1);
      expect(container.read(sessionStartProvider), PendingStart.replacing);
      expect(
        container.read(homeControllerProvider).selection,
        SelectedServer(servers.last.id),
      );
      await pumpFrames(tester);
      expect(vpn.connected?.single.name, 'B');

      unawaited(container.read(routingReconnectProvider)());
      expect(container.read(sessionStartProvider), PendingStart.replacing);
      await pumpFrames(tester);
      expect(vpn.replacements, hasLength(2));
      expect(disclosure, findsNothing);
    });

    testWidgets(
      'a pick that enters the VPN from a proxy begins in its own tap',
      (tester) async {
        await pumpProxyWithVpnChosen(tester);
        consents.vpnPermissionGranted = true;
        container.invalidate(vpnConsentProvider);
        await pumpFrames(tester);

        startPick(tester, servers.last);
        expect(container.read(sessionStartProvider), PendingStart.replacing);
        await pumpFrames(tester);

        expect(disclosure, findsNothing);
        expect(vpn.connected?.single.name, 'B');
        expect(vpn.preferences?.connectionMode, ConnectionMode.vpn);
      },
    );

    testWidgets('a change of mode replaces the session at once, each way', (
      tester,
    ) async {
      await pumpApp(tester, granted: true);
      await pressConnectOnHome(tester);

      // Heard after the shell's own listener, in the same turn.
      final startsWhenHeard = <PendingStart>[];
      container.listen(
        preferencesProvider.select((read) => read.value?.connectionMode),
        (_, _) => startsWhenHeard.add(container.read(sessionStartProvider)),
      );
      for (final mode in [ConnectionMode.proxy, ConnectionMode.vpn]) {
        vpn.replacements.clear();
        startsWhenHeard.clear();
        await chooseMode(tester, mode);
        expect(startsWhenHeard, [PendingStart.replacing]);
        expect(vpn.replacements, hasLength(1));
        expect(vpn.preferences?.connectionMode, mode);
      }
      expect(disclosure, findsNothing);
      expect(vpn.disconnects, 0);
    });
  });

  testWidgets('a mode chosen during service recovery is left to the resume', (
    tester,
  ) async {
    await pumpApp(tester, granted: true, recovering: true);
    vpn.emit(VpnStatus.connected);
    await pumpFrames(tester);

    await chooseMode(tester, ConnectionMode.proxy);

    expect(vpn.elevationAllowed, isEmpty);
  });

  testWidgets('a mode chosen while service recovery is starting the session '
      'replaces that start', (tester) async {
    await pumpApp(tester, granted: true, recovering: true);
    final starting = vpn.connectGate = Completer<void>();
    unawaited(
      home().connectStoredSelection(
        allowElevation: false,
        proxyRefusal: const StartCancelled(),
      ),
    );
    await pumpFrames(tester);
    expect(vpn.elevationAllowed, [false]);

    await chooseMode(tester, ConnectionMode.proxy);
    starting.complete();
    await pumpFrames(tester);

    expect(vpn.preferences?.connectionMode, ConnectionMode.proxy);
    expect(vpn.status.status, VpnStatus.connected);
  });

  group('a launch without the consent', () {
    Future<void> launch(WidgetTester tester) async {
      unawaited(onUiLaunch(container, gate: UiLaunchGate()));
      await pumpFrames(tester);
    }

    testWidgets('is recorded and leaves the question to Home, which connects '
        'after Yes', (tester) async {
      await pumpApp(tester, connectOnLaunch: true);
      await launch(tester);

      expect(disclosure, findsOneWidget);
      expect(vpn.elevationAllowed, isEmpty);
      final starts = await tester.runAsync(
        () => container.read(automaticStartRepositoryProvider).watch().first,
      );
      expect(starts!.single.message, endsWith('no VPN consent'));

      await answer(tester, labels.common.kContinue);
      expect(consents.vpnConsentsRequested, 1);
      expect(vpn.connected?.single.name, 'A');
      expect(vpn.elevationAllowed, hasLength(1));
    });

    testWidgets('holds up no other automatic start behind its question', (
      tester,
    ) async {
      await pumpApp(tester, connectOnLaunch: true);
      await launch(tester);
      expect(disclosure, findsOneWidget);
      var ran = false;
      unawaited(runOneAutomaticConnect(() async => ran = true));
      await pumpFrames(tester);

      expect(ran, isTrue);
    });

    testWidgets('and the tile that opened the app ask once', (tester) async {
      await pumpApp(tester, connectOnLaunch: true);
      await launch(tester);
      await pressTile(tester);
      await answer(tester, labels.common.kContinue);

      expect(disclosure, findsNothing);
      expect(vpn.elevationAllowed, hasLength(1));
    });

    testWidgets('asks nothing once the question has stood in the process', (
      tester,
    ) async {
      await pumpApp(tester, connectOnLaunch: true);
      await pressTile(tester);
      await answer(tester, labels.common.notNow);
      await launch(tester);
      expect(disclosure, findsNothing);
      expect(vpn.elevationAllowed, isEmpty);

      await pressConnectOnHome(tester);
      expect(disclosure, findsOneWidget);
    });
  });

  testWidgets('a VPN that runs without a readable consent takes a pick with no '
      'question', (tester) async {
    await pumpApp(tester, granted: true);
    await pressConnectOnHome(tester);
    readGrant = () async => null;
    container.invalidate(vpnConsentProvider);
    await pumpFrames(tester);

    await pick(tester, servers.last);

    expect(disclosure, findsNothing);
    expect(vpn.connected?.single.name, 'B');
  });

  testWidgets('a pick just after Disconnect stays down', (tester) async {
    await pumpApp(tester, granted: true);
    await pressConnectOnHome(tester);
    final stop = vpn.stopGate = Completer<void>();
    await disconnect(tester);
    await pick(tester, servers.last);
    stop.complete();
    await pumpFrames(tester);

    expect(vpn.elevationAllowed, hasLength(1));
    expect(vpn.status.status, VpnStatus.disconnected);
  });
}
