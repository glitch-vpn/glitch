// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart' show reconnectHomeProxy;
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart'
    show vpnConsentProvider;
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/system_kill_switch.dart';
import 'package:glitch/data/vpn/vpn_service.dart' show ConnectFailure;
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/permission_flow.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:glitch/features/settings/presentation/proxy_panel.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnEngine, VpnSessionKind;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/copy_button.dart';
import '../../support/fake_hotspot_service.dart';
import '../../support/fake_system_consents.dart';
import '../../support/fake_system_kill_switch.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fake_windows_kill_switch.dart';
import '../../support/pump_screen.dart';
import '../../support/seed_servers.dart';

final _labels = AppLocale.en.buildSync();
final _proxy = _labels.proxy;

const _portKey = Key('proxy-port-field');
const _loginKey = Key('proxy-login-field');
const _passwordKey = Key('proxy-password-field');

class _SettingsWithHeldRead extends SettingsRepository {
  _SettingsWithHeldRead(super.database);

  Completer<void>? nextRead;
  Completer<void>? vpnModeWatch;

  @override
  Future<AppPreferences> read() async {
    final waiting = nextRead;
    nextRead = null;
    await waiting?.future;
    return super.read();
  }

  @override
  Stream<AppPreferences> watch() => super.watch().asyncMap((preferences) async {
    if (preferences.connectionMode == ConnectionMode.vpn) {
      await vpnModeWatch?.future;
    }
    return preferences;
  });
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late int reconnects;
  var portTaken = false;

  setUp(() {
    db = AppDatabase.inMemory();
    reconnects = 0;
    portTaken = false;
  });

  tearDown(() => db.close());

  List<Override> overrides({
    VpnStatus status = VpnStatus.disconnected,
    bool killSwitchOn = false,
    SystemKillSwitch? lockdown,
    FakeVpnService? vpn,
    Future<bool> Function(int port)? portProbe,
    FakeSystemConsents? consents,
    SettingsRepository? settings,
  }) => [
    subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
    configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
    appDatabaseProvider.overrideWithValue(db),
    settingsRepositoryProvider.overrideWithValue(
      settings ?? SettingsRepository(db),
    ),
    availableEnginesProvider.overrideWith(
      (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
    ),
    vpnServiceProvider.overrideWithValue(
      vpn ?? (FakeVpnService()..emit(status)),
    ),
    if (consents != null) ...[
      systemConsentsProvider.overrideWithValue(consents),
      vpnConsentProvider.overrideWith(
        (ref) async => consents.vpnPermissionGranted,
      ),
    ],
    systemKillSwitchProvider.overrideWithValue(
      lockdown ?? FakeSystemKillSwitch(false),
    ),
    windowsKillSwitchProvider.overrideWith(
      () => FakeWindowsKillSwitch(WindowsKillSwitchState(on: killSwitchOn)),
    ),
    proxyPortProbeProvider.overrideWith(
      (ref) => portProbe ?? (int port) async => portTaken,
    ),
    if (vpn == null)
      proxySessionHoldsPortProvider.overrideWith((ref) => (int port) => false),
    if (vpn != null)
      proxyPanelReconnectProvider.overrideWith(reconnectHomeProxy)
    else
      proxyPanelReconnectProvider.overrideWith(
        (ref) => (_) async {
          reconnects++;
          return const Ok<void, ConnectFailure>(null);
        },
      ),
  ];

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    VpnStatus status = VpnStatus.disconnected,
    bool killSwitchOn = false,
    SystemKillSwitch? lockdown,
    FakeHotspotService? hotspot,
  }) async {
    // Widget tests report Android. System proxy is kept only on Windows, which
    // is the desktop these shells stand in for.
    debugDefaultTargetPlatformOverride =
        mode.isDesktopScope && !mode.isTelevision
            ? TargetPlatform.windows
            : TargetPlatform.android;
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      hotspot: hotspot,
      overrides: overrides(
        status: status,
        killSwitchOn: killSwitchOn,
        lockdown: lockdown,
      ),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await pumpFrames(tester);
  }

  Future<Settings> stored() => db.select(db.appSettings).getSingle();

  Future<void> storeProxy({
    ConnectionMode mode = ConnectionMode.proxy,
    int port = 10808,
    bool auth = true,
    String? login = 'proxyuser',
    String? password = 'proxypass',
  }) async {
    await stored();
    await db
        .update(db.appSettings)
        .write(
          AppSettingsCompanion(
            connectionMode: Value(mode),
            proxyPort: Value(port),
            proxyAuth: Value(auth),
            proxyLogin: Value(login),
            proxyPassword: Value(password),
          ),
        );
  }

  Future<void> openConnection(WidgetTester tester) async {
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);
  }

  Future<void> openPanel(WidgetTester tester) async {
    final row = find.byKey(const Key('proxy-row'));
    await tester.scrollUntilVisible(row, 200);
    await tester.tap(row);
    await pumpFrames(tester);
  }

  Future<void> blur() async {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Future<void> letWritesFinish(WidgetTester tester) async {
    await pumpFrames(tester);
    await tester.pump();
  }

  String fieldText(WidgetTester tester, Key key) {
    final field = find.descendant(
      of: find.byKey(key),
      matching: find.byType(EditableText),
    );
    return tester.widget<EditableText>(field).controller.text;
  }

  Future<void> closePanel(WidgetTester tester) async {
    Navigator.of(tester.element(find.byKey(_portKey))).pop();
    await letWritesFinish(tester);
  }

  Future<FakeVpnService> openRunningProxyPanel(
    WidgetTester tester, {
    required SettingsRepository settings,
    Future<bool> Function(int port)? portProbe,
    List<(String, String?)> servers = const [('Test', null)],
  }) async {
    final vpn =
        FakeVpnService(platform: RoutingPlatform.android)
          ..reportedSessionKind = VpnSessionKind.proxy
          ..emit(VpnStatus.connected);
    final server = (await seedServers(db, 1, servers)).first;
    await settings.setSelection(SelectedServer(server.id));
    await settings.setConnectedServerIds([
      server.id,
    ], proxy: const SessionProxy(mode: ConnectionMode.proxy, port: 10808));
    // The shell also runs the live mascot, so pump bounded frames.
    await pumpScreen(
      tester,
      const HomeShell(),
      overrides: overrides(
        vpn: vpn,
        consents: FakeSystemConsents(offersStatusNotification: false),
        settings: settings,
        portProbe: portProbe,
      ),
      settle: false,
      tickersEnabled: true,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    container
        .read(shellControllerProvider.notifier)
        .select(ShellDestination.settings);
    await pumpFrames(tester);
    await openPanel(tester);
    return vpn;
  }

  /// The binding checks the platform override before a teardown runs.
  void testMode(String name, WidgetTesterCallback body) {
    testWidgets(name, (tester) async {
      try {
        await body(tester);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  test('a port field keeps digits and a credential keeps its alphabet', () {
    expect(proxyPortFieldText('10a808'), '10808');
    expect(proxyPortFieldText('1234567'), '12345');
    expect(proxyCredentialFieldText('ab c@d'), 'abcd');
    expect(
      proxyCredentialFieldText('a' * (maximumProxyCredentialLength + 4)).length,
      maximumProxyCredentialLength,
    );
  });

  testMode('the desktop offers VPN, Proxy and System proxy', (tester) async {
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);

    expect(find.text(_proxy.mode.title), findsOneWidget);
    expect(find.text(_proxy.mode.vpn), findsOneWidget);
    expect(find.text(_proxy.mode.proxy), findsOneWidget);
    expect(find.text(_proxy.mode.systemProxy), findsOneWidget);
    expect(find.byKey(const Key('proxy-row')), findsNothing);
  });

  testMode('choosing Proxy stores the mode and mints a login', (tester) async {
    await pumpSettings(tester, ShellMode.desktopAdvanced);
    await openConnection(tester);

    await tester.tap(find.text(_proxy.mode.proxy));
    await letWritesFinish(tester);

    final row = await stored();
    expect(row.connectionMode, ConnectionMode.proxy);
    expect(isValidProxyCredential(row.proxyLogin!), isTrue);
    expect(isValidProxyCredential(row.proxyPassword!), isTrue);
    expect(find.text('127.0.0.1:${row.proxyPort}'), findsOneWidget);
    expect(find.text(_proxy.auth), findsWidgets);
  });

  testMode('System proxy shows the address and a port-only panel', (
    tester,
  ) async {
    await storeProxy(mode: ConnectionMode.systemProxy);
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);

    expect(find.text('127.0.0.1:10808'), findsOneWidget);
    expect(find.text(_proxy.auth), findsNothing);
    expect(find.text(_proxy.noAuth), findsNothing);

    await openPanel(tester);
    expect(find.text(_labels.record.port), findsOneWidget);
    expect(find.byKey(const Key('proxy-auth')), findsNothing);
    expect(find.byKey(_loginKey), findsNothing);
  });

  testMode('the phone has VPN and Proxy, and no System proxy', (tester) async {
    await pumpSettings(tester, ShellMode.mobile);

    expect(find.text(_proxy.mode.systemProxy), findsNothing);
    await tester.scrollUntilVisible(find.text(_proxy.mode.proxy), 200);
    expect(find.text(_proxy.mode.vpn), findsOneWidget);
    expect(find.text(_proxy.mode.proxy), findsOneWidget);
  });

  testMode('the tablet does not draw the mode', (tester) async {
    await pumpSettings(tester, ShellMode.tablet);

    expect(find.text(_proxy.mode.title), findsNothing);
  });

  testMode('a hotspot the desktop can host is the last row of the mode', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      ShellMode.desktopSimple,
      hotspot: FakeHotspotService.supported(),
    );
    await openConnection(tester);

    expect(find.text(_labels.hotspot.title), findsOneWidget);
  });

  testMode('Windows warns when the kill switch is on in a proxy mode', (
    tester,
  ) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple, killSwitchOn: true);
    await openConnection(tester);

    expect(find.text(_proxy.warning.killSwitch), findsOneWidget);
  });

  testMode('the phone warns from the last lockdown it could read', (
    tester,
  ) async {
    await storeProxy();
    await pumpSettings(
      tester,
      ShellMode.mobile,
      lockdown: FakeSystemKillSwitch(null, sawLockdown: true),
    );

    expect(find.text(_proxy.warning.blockWithoutVpn), findsOneWidget);
  });

  testMode('the phone warns when Android blocks its network at launch', (
    tester,
  ) async {
    final blocked = StreamController<bool>.broadcast();
    addTearDown(blocked.close);
    await storeProxy();
    await pumpSettings(
      tester,
      ShellMode.mobile,
      lockdown: PlatformSystemKillSwitch(
        isAndroid: true,
        readAlwaysOn: () async => null,
        networkBlocked: blocked.stream,
      ),
    );
    expect(find.text(_proxy.warning.blockWithoutVpn), findsNothing);

    blocked.add(true);
    await pumpFrames(tester);
    expect(find.text(_proxy.warning.blockWithoutVpn), findsOneWidget);

    blocked.add(false);
    await pumpFrames(tester);
    expect(find.text(_proxy.warning.blockWithoutVpn), findsNothing);
  });

  testMode('an empty port returns and an out-of-range port is not stored', (
    tester,
  ) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);

    await tester.enterText(find.byKey(_portKey), '');
    await blur();
    await letWritesFinish(tester);
    expect(fieldText(tester, _portKey), '10808');

    await tester.enterText(find.byKey(_portKey), '80');
    await blur();
    await letWritesFinish(tester);
    expect(find.text(_proxy.port.range), findsOneWidget);
    expect((await stored()).proxyPort, 10808);
  });

  testMode('a taken port is stored and told on the port row', (tester) async {
    await storeProxy();
    portTaken = true;
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);

    expect(find.text(_proxy.port.inUse), findsOneWidget);

    await tester.enterText(find.byKey(_portKey), '10809');
    await blur();
    await letWritesFinish(tester);

    expect((await stored()).proxyPort, 10809);
    expect(find.text(_proxy.port.inUse), findsOneWidget);
    expect(reconnects, 0);
  });

  testMode('turning auth off asks, and cancel keeps it', (tester) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);

    await tester.tap(find.byKey(const Key('proxy-auth')));
    await pumpFrames(tester);
    expect(find.text(_proxy.disableAuth.title), findsOneWidget);

    await tester.tap(find.text(_labels.common.cancel));
    await pumpFrames(tester);
    expect((await stored()).proxyAuth, isTrue);
    expect(find.byKey(_loginKey), findsOneWidget);
  });

  testMode('turning auth off hides the login and the password', (tester) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);

    await tester.tap(find.byKey(const Key('proxy-auth')));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.killSwitch.keep.turnOff));
    await letWritesFinish(tester);

    expect((await stored()).proxyAuth, isFalse);
    expect(find.byKey(_loginKey), findsNothing);
    expect(find.byKey(_passwordKey), findsNothing);
  });

  testMode('a login keeps the allowed characters and can be copied', (
    tester,
  ) async {
    await storeProxy();
    final copied = <String?>[];
    captureClipboard(copied.add);
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);

    await tester.enterText(find.byKey(_loginKey), 'ab c@d');
    expect(fieldText(tester, _loginKey), 'abcd');
    await blur();
    await letWritesFinish(tester);
    expect((await stored()).proxyLogin, 'abcd');

    await tester.tap(findIconButton(_labels.accessibility.copy).first);
    await pumpFrames(tester);
    expect(copied, ['abcd']);
  });

  testMode('a new password replaces the one in force', (tester) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);

    final before = (await stored()).proxyPassword;
    await tester.tap(findIconButton(_labels.hotspot.newPassword));
    await letWritesFinish(tester);

    final after = (await stored()).proxyPassword!;
    expect(after, isNot(before));
    expect(isValidProxyCredential(after), isTrue);
    expect(fieldText(tester, _passwordKey), after);
  });

  testMode('closing an unchanged panel does not reconnect', (tester) async {
    await storeProxy();
    await pumpSettings(
      tester,
      ShellMode.desktopSimple,
      status: VpnStatus.connected,
    );
    await openConnection(tester);
    await openPanel(tester);
    await closePanel(tester);

    expect(reconnects, 0);
  });

  testMode('closing a changed panel reconnects once while connected', (
    tester,
  ) async {
    await storeProxy();
    await pumpSettings(
      tester,
      ShellMode.desktopSimple,
      status: VpnStatus.connected,
    );
    await openConnection(tester);
    await openPanel(tester);
    await tester.enterText(find.byKey(_portKey), '10810');
    await closePanel(tester);

    expect((await stored()).proxyPort, 10810);
    expect(reconnects, 1);
  });

  for (final (pickFinishesFirst, name) in [
    (false, 'a server pick takes precedence over a pending proxy panel close'),
    (true, 'a proxy panel close leaves a completed server pick alone'),
  ]) {
    testMode(name, (tester) async {
      final closeRead = Completer<void>();
      final pickRead = Completer<void>();
      final settings = _SettingsWithHeldRead(db);
      await storeProxy();
      final vpn = await openRunningProxyPanel(
        tester,
        settings: settings,
        servers: const [('First', null), ('Second', null)],
      );
      await tester.enterText(find.byKey(_portKey), '10810');
      settings.nextRead = closeRead;
      await closePanel(tester);
      expect(settings.nextRead, isNull);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      );
      settings.nextRead = pickRead;
      const picked = SelectedServer(2);
      final pick = container
          .read(homeControllerProvider.notifier)
          .choose(picked);
      expect(settings.nextRead, isNull);

      if (!pickFinishesFirst) {
        closeRead.complete();
        await pumpFrames(tester);
      }
      pickRead.complete();
      await pick;
      if (pickFinishesFirst) closeRead.complete();
      await pumpFrames(tester);

      expect(
        (await settings.readSelection() as SelectedServer).serverId,
        picked.serverId,
      );
      expect(vpn.replacements, hasLength(1));
      expect(await settings.readConnectedServerIds(), [picked.serverId]);
      expect(vpn.preferences?.proxy.port, 10810);
    });
  }

  testMode('closing a proxy panel cannot start a VPN before disclosure', (
    tester,
  ) async {
    final closeRead = Completer<void>();
    final settings = _SettingsWithHeldRead(db);
    await storeProxy();
    final vpn = await openRunningProxyPanel(tester, settings: settings);
    await tester.enterText(find.byKey(_portKey), '10810');
    settings.nextRead = closeRead;
    await closePanel(tester);
    expect((await stored()).proxyPort, 10810);
    expect(settings.nextRead, isNull);

    final vpnSegment = find.text(_proxy.mode.vpn);
    await Scrollable.ensureVisible(tester.element(vpnSegment), alignment: 0.35);
    await pumpFrames(tester);
    await tester.tap(vpnSegment.hitTestable());
    await pumpFrames(tester);
    expect(find.byType(VpnDisclosureScreen), findsOneWidget);

    closeRead.complete();
    await pumpFrames(tester);
    expect(vpn.replacements, isEmpty);
    expect((await settings.readConnectedProxy())?.mode, ConnectionMode.proxy);
  });

  testMode('closing a proxy panel keeps the mode checked by the start itself', (
    tester,
  ) async {
    final closeRead = Completer<void>();
    final startRead = Completer<void>();
    final vpnModeWatch = Completer<void>();
    final settings = _SettingsWithHeldRead(db)..vpnModeWatch = vpnModeWatch;
    await storeProxy();
    final vpn = await openRunningProxyPanel(tester, settings: settings);
    await tester.enterText(find.byKey(_portKey), '10810');
    settings.nextRead = closeRead;
    await closePanel(tester);
    expect(settings.nextRead, isNull);

    settings.nextRead = startRead;
    closeRead.complete();
    await pumpFrames(tester);
    expect(settings.nextRead, isNull);

    // The store has the new mode before the shell sees it and asks for consent.
    await settings.setConnectionMode(ConnectionMode.vpn);
    expect((await stored()).connectionMode, ConnectionMode.vpn);
    startRead.complete();
    await pumpFrames(tester);
    final replacementsBeforeDisclosure = vpn.replacements.length;
    final runningProxy = await settings.readConnectedProxy();

    vpnModeWatch.complete();
    await pumpFrames(tester);
    expect(replacementsBeforeDisclosure, 0);
    expect(runningProxy?.mode, ConnectionMode.proxy);
    expect(find.byType(VpnDisclosureScreen), findsOneWidget);
  });

  for (final (field, name) in [
    (_loginKey, 'login'),
    (_passwordKey, 'password'),
  ]) {
    testMode('closing saves the focused $name during a port probe', (
      tester,
    ) async {
      final probe = Completer<bool>();
      var probed = false;
      await storeProxy(port: 10810);
      final settings = SettingsRepository(db);
      final vpn = await openRunningProxyPanel(
        tester,
        settings: settings,
        portProbe: (_) {
          probed = true;
          return probe.future;
        },
      );
      expect(probed, isTrue);
      await tester.enterText(find.byKey(field), 'edited');
      await closePanel(tester);
      expect(find.byKey(field, skipOffstage: false), findsNothing);

      final replacementBeforeProbeFinished = vpn.preferences?.proxy;
      probe.complete(false);
      await pumpFrames(tester);
      final saved = await stored();
      expect(
        field == _loginKey ? saved.proxyLogin : saved.proxyPassword,
        'edited',
      );
      expect(
        field == _loginKey
            ? replacementBeforeProbeFinished?.login
            : replacementBeforeProbeFinished?.password,
        'edited',
      );
      expect(vpn.replacements, hasLength(1));
    });
  }

  testMode('a change while disconnected waits for the next connection', (
    tester,
  ) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);
    await tester.enterText(find.byKey(_portKey), '10811');
    await closePanel(tester);

    expect((await stored()).proxyPort, 10811);
    expect(reconnects, 0);
  });
}
