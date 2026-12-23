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
import 'package:glitch/app/shell/tablet_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart'
    show SystemPermissionReads, systemPermissionReadsProvider;
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/system_kill_switch.dart';
import 'package:glitch/data/vpn/vpn_service.dart'
    show AlwaysOnRequiresTunnel, ConnectFailure;
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/settings/application/kill_switch_row_focus.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:glitch/features/settings/presentation/hotspot_switch_row.dart';
import 'package:glitch/features/settings/presentation/kill_switch_row.dart';
import 'package:glitch/features/settings/presentation/proxy_panel.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/features/settings/presentation/tablet_settings.dart';
import 'package:glitch/features/settings/presentation/windows_kill_switch_row.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnAlwaysOn, VpnEngine, VpnSessionKind;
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

  /// Holds a read that already has its answer, so what is stored meanwhile is
  /// not in it.
  Completer<void>? nextAnswer;

  /// While true, [watch] does not tell of what is written.
  bool silent = false;

  @override
  Stream<AppPreferences> watch() => super.watch().where((_) => !silent);

  @override
  Future<AppPreferences> read() async {
    final waiting = nextRead;
    nextRead = null;
    await waiting?.future;
    final answer = await super.read();
    final held = nextAnswer;
    nextAnswer = null;
    await held?.future;
    return answer;
  }
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  var portTaken = false;

  setUp(() {
    db = AppDatabase.inMemory();
    portTaken = false;
  });

  tearDown(() => db.close());

  List<Override> overrides({
    VpnStatus status = VpnStatus.disconnected,
    bool killSwitchOn = false,
    FakeWindowsKillSwitch? killSwitch,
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
      systemPermissionReadsProvider.overrideWithValue(
        SystemPermissionReads(
          vpnConsent: () async => consents.vpnPermissionGranted,
        ),
      ),
    ],
    systemKillSwitchProvider.overrideWithValue(
      lockdown ?? FakeSystemKillSwitch(false),
    ),
    windowsKillSwitchProvider.overrideWith(
      () =>
          killSwitch ??
          FakeWindowsKillSwitch(WindowsKillSwitchState(on: killSwitchOn)),
    ),
    proxyPortProbeProvider.overrideWith(
      (ref) => portProbe ?? (int port) async => portTaken,
    ),
    proxyPanelReconnectProvider.overrideWith(reconnectHomeProxy),
  ];

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    VpnStatus status = VpnStatus.disconnected,
    bool killSwitchOn = false,
    FakeWindowsKillSwitch? killSwitch,
    SystemKillSwitch? lockdown,
    FakeHotspotService? hotspot,
    FakeVpnService? vpn,
  }) async {
    // Widget tests report Android. System proxy is kept only on Windows, which
    // is the desktop these shells stand in for.
    debugDefaultTargetPlatformOverride =
        mode.isDesktopScope && !mode.isTelevision
            ? TargetPlatform.windows
            : TargetPlatform.android;
    await pumpScreen(
      tester,
      mode == ShellMode.tablet
          ? const TabletPage(
            lead: TabletSettingsSections(),
            main: TabletSettingsDetail(),
          )
          : const SettingsScreen(),
      mode: mode,
      hotspot: hotspot,
      overrides: overrides(
        status: status,
        killSwitchOn: killSwitchOn,
        killSwitch: killSwitch,
        lockdown: lockdown,
        vpn: vpn,
      ),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await pumpFrames(tester);
    if (mode == ShellMode.mobile) {
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
    }
  }

  Future<Settings> stored() => db.select(db.appSettings).getSingle();

  Future<void> storeProxy({
    ConnectionMode mode = ConnectionMode.proxy,
    int port = 10808,
    bool auth = true,
    String? login = 'proxyuser',
    String? password = 'proxypass',
    bool advanced = false,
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
            desktopAdvanced: Value(advanced),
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

  /// The Connection settings of a whole app over a running session: a proxy
  /// where [running] is given, a tunnel otherwise.
  Future<FakeVpnService> pumpRunningSession(
    WidgetTester tester, {
    required SettingsRepository settings,
    required SessionProxy? running,
    Future<bool> Function(int port)? portProbe,
    List<(String, String?)> servers = const [('Test', null)],
    ShellMode mode = ShellMode.mobile,
  }) async {
    if (mode.isDesktopScope) {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    }
    final vpn =
        FakeVpnService(platform: RoutingPlatform.android)
          ..reportedSessionKind =
              running == null ? VpnSessionKind.tunnel : VpnSessionKind.proxy
          ..emit(VpnStatus.connected);
    final server = (await seedServers(db, 1, servers)).first;
    await settings.setSelection(SelectedServer(server.id));
    await settings.setConnectedServerIds([server.id], proxy: running);
    // The shell also runs the live mascot, so pump bounded frames.
    await pumpScreen(
      tester,
      const HomeShell(),
      mode: mode,
      overrides: overrides(
        vpn: vpn,
        consents: FakeSystemConsents(offersStatusNotification: false)
          ..vpnPermissionGranted = running == null,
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
    await openConnection(tester);
    return vpn;
  }

  Future<Result<void, ConnectFailure>> reconnect(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      ).read(homeControllerProvider.notifier).reconnect();

  Future<FakeVpnService> openRunningProxyPanel(
    WidgetTester tester, {
    required SettingsRepository settings,
    Future<bool> Function(int port)? portProbe,
    List<(String, String?)> servers = const [('Test', null)],
    ShellMode mode = ShellMode.mobile,
  }) async {
    final vpn = await pumpRunningSession(
      tester,
      settings: settings,
      running: const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
      portProbe: portProbe,
      servers: servers,
      mode: mode,
    );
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

  testMode('the tablet has VPN and Proxy, and the panel in a drawer', (
    tester,
  ) async {
    await pumpSettings(tester, ShellMode.tablet);
    await openConnection(tester);
    expect(find.text(_proxy.mode.systemProxy), findsNothing);

    await tester.tap(find.text(_proxy.mode.proxy));
    await letWritesFinish(tester);
    expect((await stored()).connectionMode, ConnectionMode.proxy);
    expect(find.text(_proxy.scope), findsOneWidget);

    await openPanel(tester);
    expect(
      tester.getTopLeft(find.byKey(_loginKey)).dx,
      greaterThan(tester.getSize(find.byType(TabletPage)).width / 2),
    );
  });

  for (final shell in [
    ShellMode.desktopAdvanced,
    ShellMode.mobile,
    ShellMode.tablet,
  ]) {
    testMode('Disable IPv6 promises no leak protection in a proxy mode on '
        '${shell.name}', (tester) async {
      final ipv6 = _labels.settings.disableIpv6;
      await storeProxy(mode: ConnectionMode.vpn, advanced: true);
      await pumpSettings(tester, shell);
      if (shell != ShellMode.mobile) await openConnection(tester);
      await tester.ensureVisible(find.text(ipv6.title));
      expect(find.text(ipv6.description), findsOneWidget);

      await storeProxy(advanced: true);
      await letWritesFinish(tester);
      expect(find.text(ipv6.title), findsOneWidget);
      expect(find.text(ipv6.description), findsNothing);
    });
  }

  testMode('a hotspot the desktop can host is the last row of the mode', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      ShellMode.desktopSimple,
      hotspot: FakeHotspotService.supported(),
    );
    await openConnection(tester);

    final group = find.ancestor(
      of: find.text(_proxy.mode.title),
      matching: find.byType(GlitchSettingsGroup),
    );
    expect(
      tester.widget<GlitchSettingsGroup>(group).children.last,
      isA<HotspotSwitchRow>(),
    );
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
    captureSecretClipboard(copied.add);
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

    await tester.tap(findIconButton(_labels.accessibility.copy).last);
    await pumpFrames(tester);
    expect(copied.last, fieldText(tester, _passwordKey));
  });

  testMode('a field that left a character out says so until it is entered '
      'again', (tester) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);
    final message = find.text(_proxy.characters);
    String? messageOf(Key field) =>
        tester.widget<GlitchField>(find.byKey(field)).message;

    await tester.enterText(find.byKey(_loginKey), 'ivan');
    await tester.pump();
    expect(message, findsNothing);

    await tester.enterText(find.byKey(_loginKey), 'ivan@home');
    await tester.pump();
    expect(messageOf(_loginKey), _proxy.characters);
    expect(messageOf(_passwordKey), isNull);

    await blur();
    await letWritesFinish(tester);
    expect((await stored()).proxyLogin, 'ivanhome');
    expect(messageOf(_loginKey), _proxy.characters);

    await tester.tap(
      find.descendant(
        of: find.byKey(_loginKey),
        matching: find.byType(EditableText),
      ),
    );
    await pumpFrames(tester);
    expect(message, findsNothing);

    await tester.enterText(find.byKey(_passwordKey), 'P@ssw0rd!');
    await tester.pump();
    expect(messageOf(_passwordKey), _proxy.characters);
    await tester.tap(findIconButton(_labels.hotspot.newPassword));
    await letWritesFinish(tester);
    expect(message, findsNothing);
  });

  testMode('a login cut at its length says the limit', (tester) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);

    await tester.enterText(
      find.byKey(_loginKey),
      'a' * (maximumProxyCredentialLength + 1),
    );
    await tester.pump();
    expect(
      fieldText(tester, _loginKey),
      hasLength(maximumProxyCredentialLength),
    );
    expect(find.text(_proxy.characters), findsNothing);
    expect(
      find.text(
        _labels.hotspot.passwordLong(max: maximumProxyCredentialLength),
      ),
      findsOneWidget,
    );
  });

  testMode('a pasted line break is told as any other character left out', (
    tester,
  ) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);

    await tester.enterText(find.byKey(_passwordKey), 'ab\ncd');
    await tester.pump();
    expect(fieldText(tester, _passwordKey), 'abcd');
    expect(find.text(_proxy.characters), findsOneWidget);
  });

  for (final leaves in [false, true]) {
    testMode('text still being composed is left alone until it is done, by '
        'leaving the field: $leaves', (tester) async {
      await storeProxy();
      await pumpSettings(tester, ShellMode.desktopSimple);
      await openConnection(tester);
      await openPanel(tester);

      const composing = TextEditingValue(
        text: 'ivan\u3042',
        selection: TextSelection.collapsed(offset: 5),
        composing: TextRange(start: 4, end: 5),
      );
      await tester.showKeyboard(find.byKey(_loginKey));
      tester.testTextInput.updateEditingValue(composing);
      await tester.pump();
      final controller =
          tester.widget<GlitchField>(find.byKey(_loginKey)).controller;
      expect(controller.value, composing);
      expect(find.text(_proxy.characters), findsNothing);

      if (leaves) {
        await blur();
      } else {
        tester.testTextInput.updateEditingValue(
          composing.copyWith(composing: TextRange.empty),
        );
      }
      await letWritesFinish(tester);
      expect(controller.text, 'ivan');
      expect(find.text(_proxy.characters), findsOneWidget);
      expect((await stored()).proxyLogin, leaves ? 'ivan' : 'proxyuser');
    });
  }

  testMode('a new password keeps the login written just before it', (
    tester,
  ) async {
    final settings = _SettingsWithHeldRead(db);
    await storeProxy();
    await openRunningProxyPanel(tester, settings: settings);
    settings.silent = true;

    await tester.enterText(find.byKey(_loginKey), 'edited');
    await blur();
    await letWritesFinish(tester);
    await tester.tap(findIconButton(_labels.hotspot.newPassword));
    await letWritesFinish(tester);

    final row = await stored();
    expect(row.proxyLogin, 'edited');
    expect(row.proxyPassword, isNot('proxypass'));

    settings.silent = false;
    await settings.setProxyAuth(true);
    await letWritesFinish(tester);
    expect(fieldText(tester, _loginKey), 'edited');
    expect(fieldText(tester, _passwordKey), row.proxyPassword);
  });

  for (final (field, first, original) in [
    (_loginKey, 'edited', 'proxyuser'),
    (_portKey, '10810', '10808'),
  ]) {
    testMode('an edit taken back before the store told of it is stored: '
        '$original', (tester) async {
      final settings = _SettingsWithHeldRead(db);
      await storeProxy();
      await openRunningProxyPanel(tester, settings: settings);
      settings.silent = true;

      for (final value in [first, original]) {
        await tester.enterText(find.byKey(field), value);
        await blur();
        await letWritesFinish(tester);
      }

      final row = await stored();
      expect(
        field == _loginKey ? row.proxyLogin : '${row.proxyPort}',
        original,
      );
      settings.silent = false;
      await settings.setProxyAuth(true);
      await letWritesFinish(tester);
      expect(fieldText(tester, field), original);
    });
  }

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
    final vpn = await openRunningProxyPanel(
      tester,
      settings: SettingsRepository(db),
    );
    await closePanel(tester);

    expect(vpn.replacements, isEmpty);
  });

  testMode('closing a changed panel reconnects once while connected', (
    tester,
  ) async {
    await storeProxy();
    final vpn = await openRunningProxyPanel(
      tester,
      settings: SettingsRepository(db),
    );
    await tester.enterText(find.byKey(_portKey), '10810');
    await closePanel(tester);

    expect(vpn.replacements, hasLength(1));
    expect(vpn.preferences?.proxy.port, 10810);
  });

  testMode('a drawer closed over Home reconnects as one closed over Settings', (
    tester,
  ) async {
    await storeProxy();
    final vpn = await openRunningProxyPanel(
      tester,
      settings: SettingsRepository(db),
      mode: ShellMode.desktopSimple,
    );
    ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(shellControllerProvider.notifier).select(ShellDestination.home);
    await pumpFrames(tester);
    expect(find.byType(SettingsScreen), findsNothing);

    await tester.enterText(find.byKey(_portKey), '10810');
    await blur();
    await letWritesFinish(tester);
    await closePanel(tester);

    expect(tester.takeException(), isNull);
    expect(vpn.replacements, hasLength(1));
    expect(vpn.preferences?.proxy.port, 10810);
  });

  testMode('an edit made while a server change prepares is not lost', (
    tester,
  ) async {
    final pickRead = Completer<void>();
    final settings = _SettingsWithHeldRead(db);
    await storeProxy();
    final vpn = await openRunningProxyPanel(
      tester,
      settings: settings,
      servers: const [('First', null), ('Second', null)],
    );
    settings.nextAnswer = pickRead;
    final pick = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(homeControllerProvider.notifier).selectServer(2);
    await pumpFrames(tester);
    expect(settings.nextAnswer, isNull);

    await tester.enterText(find.byKey(_portKey), '10810');
    await closePanel(tester);
    expect(vpn.replacements, isEmpty);

    pickRead.complete();
    await pick;
    await pumpFrames(tester);
    expect(vpn.replacements, hasLength(2));
    expect(vpn.preferences?.proxy.port, 10810);
    expect(await settings.readConnectedServerIds(), [2]);
  });

  testMode('an edit the last connection already took up does not reconnect', (
    tester,
  ) async {
    await storeProxy();
    final vpn = await openRunningProxyPanel(
      tester,
      settings: SettingsRepository(db),
    );
    await tester.enterText(find.byKey(_portKey), '10810');
    await blur();
    await letWritesFinish(tester);
    await reconnect(tester);
    await pumpFrames(tester);
    expect(vpn.replacements, hasLength(1));

    await closePanel(tester);
    expect(vpn.replacements, hasLength(1));
  });

  for (final edited in [false, true]) {
    testMode('a panel closed over a VPN that refused the proxy leaves it '
        'running, edited: $edited', (tester) async {
      final settings = SettingsRepository(db);
      await storeProxy(mode: ConnectionMode.vpn, login: null, password: null);
      final vpn = await pumpRunningSession(
        tester,
        settings: settings,
        running: null,
      );
      await reconnect(tester);
      await pumpFrames(tester);
      expect(vpn.replacements, hasLength(1));

      vpn.refusalBeforeHandover = const AlwaysOnRequiresTunnel();
      await settings.setConnectionMode(ConnectionMode.proxy);
      await letWritesFinish(tester);
      expect((await stored()).proxyLogin, isNotNull);
      expect(vpn.replacements, hasLength(1));

      vpn.refusalBeforeHandover = null;
      await openPanel(tester);
      if (edited) await tester.enterText(find.byKey(_portKey), '10810');
      await closePanel(tester);

      expect((await stored()).proxyPort, edited ? 10810 : 10808);
      expect(vpn.replacements, hasLength(1));
    });
  }

  testMode('an edit made while the change from VPN prepares is not lost', (
    tester,
  ) async {
    final changeRead = Completer<void>();
    final settings = _SettingsWithHeldRead(db);
    await storeProxy(mode: ConnectionMode.vpn);
    final vpn = await pumpRunningSession(
      tester,
      settings: settings,
      running: null,
    );
    await settings.setConnectionMode(ConnectionMode.proxy);
    settings.nextAnswer = changeRead;
    await pumpFrames(tester);
    expect(settings.nextAnswer, isNull);

    await openPanel(tester);
    await tester.enterText(find.byKey(_portKey), '10810');
    await closePanel(tester);
    expect(vpn.replacements, isEmpty);

    changeRead.complete();
    await pumpFrames(tester);
    await pumpFrames(tester);
    expect(vpn.replacements, hasLength(2));
    expect(vpn.preferences?.proxy.port, 10810);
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
      const picked = 2;
      final pick = container
          .read(homeControllerProvider.notifier)
          .selectServer(picked);
      await tester.pump();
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
        picked,
      );
      expect(vpn.replacements, hasLength(1));
      expect(await settings.readConnectedServerIds(), [picked]);
      expect(vpn.preferences?.proxy.port, 10810);
    });
  }

  for (final answered in [false, true]) {
    testMode(
      'a proxy panel closed before a choice of VPN leaves its disclosure '
      'standing, the store answered: $answered',
      (tester) async {
        final closeRead = Completer<void>();
        final settings = _SettingsWithHeldRead(db);
        await storeProxy();
        final vpn = await openRunningProxyPanel(tester, settings: settings);
        await tester.enterText(find.byKey(_portKey), '10810');
        if (answered) {
          settings.nextAnswer = closeRead;
        } else {
          settings.nextRead = closeRead;
        }
        await closePanel(tester);
        expect((await stored()).proxyPort, 10810);
        expect(settings.nextRead, isNull);
        expect(settings.nextAnswer, isNull);

        final vpnSegment = find.text(_proxy.mode.vpn);
        await Scrollable.ensureVisible(
          tester.element(vpnSegment),
          alignment: 0.35,
        );
        await pumpFrames(tester);
        await tester.tap(vpnSegment.hitTestable());
        await pumpFrames(tester);
        expect(find.byType(VpnDisclosureScreen), findsOneWidget);

        closeRead.complete();
        await pumpFrames(tester);
        expect(vpn.replacements, isEmpty);
        expect(
          (await settings.readConnectedProxy())?.mode,
          ConnectionMode.proxy,
        );

        await tester.tap(find.text(_labels.common.kContinue));
        await pumpFrames(tester);
        await pumpFrames(tester);
        expect(vpn.replacements, hasLength(1));
        expect(await settings.readConnectedProxy(), isNull);
      },
    );
  }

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
    final vpn = FakeVpnService();
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple, vpn: vpn);
    await openConnection(tester);
    await openPanel(tester);
    await tester.enterText(find.byKey(_portKey), '10811');
    await closePanel(tester);

    expect((await stored()).proxyPort, 10811);
    expect(vpn.replacements, isEmpty);
    expect(vpn.preferences, isNull);
  });

  testMode('a refused character leaves the caret where it was typed', (
    tester,
  ) async {
    await storeProxy();
    await pumpSettings(tester, ShellMode.desktopSimple);
    await openConnection(tester);
    await openPanel(tester);

    await tester.showKeyboard(find.byKey(_loginKey));
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'proxy@user',
        selection: TextSelection.collapsed(offset: 6),
      ),
    );
    await tester.pump();

    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(_loginKey),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, 'proxyuser');
    expect(field.controller.selection.baseOffset, 5);
  });

  for (final mode in [ShellMode.desktopSimple, ShellMode.mobile]) {
    testMode('Standard on ${mode.name} says what a proxy leaves out', (
      tester,
    ) async {
      await pumpSettings(tester, mode);
      if (mode.isDesktopScope) await openConnection(tester);
      expect(find.text(_proxy.scope), findsNothing);

      await storeProxy();
      await letWritesFinish(tester);
      expect(find.text(_proxy.scope), findsOneWidget);
    });

    testMode('Advanced on ${mode.name} leaves the term to say it', (
      tester,
    ) async {
      await storeProxy(advanced: true);
      await pumpSettings(tester, mode);
      if (mode.isDesktopScope) await openConnection(tester);

      expect(find.byKey(const Key('proxy-row')), findsOneWidget);
      expect(find.text(_proxy.scope), findsNothing);
    });
  }

  FocusNode? segmentFocus(WidgetTester tester, String label) =>
      Focus.maybeOf(tester.element(find.text(label).first));

  for (final advanced in [false, true]) {
    testMode('the kill switch leaves a proxy mode once it is off, advanced: '
        '$advanced', (tester) async {
      await storeProxy(advanced: advanced);
      final killSwitch = FakeWindowsKillSwitch(
        const WindowsKillSwitchState(
          service: WindowsServicePresence.running,
          on: true,
          reported: true,
        ),
      );
      await pumpSettings(
        tester,
        ShellMode.desktopSimple,
        killSwitch: killSwitch,
      );
      await openConnection(tester);
      final row = find.byType(WindowsKillSwitchRow);
      expect(row, findsOneWidget);
      expect(find.text(_proxy.warning.killSwitch), findsOneWidget);
      expect(find.text(_proxy.scope), findsNothing);
      final standing = tester.getSize(row);

      Focus.of(
        tester.element(
          find.descendant(
            of: row,
            matching: find.text(_labels.settings.killSwitch.title),
          ),
        ),
      ).requestFocus();
      await tester.pump();
      killSwitch.setOn(false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(row, findsOneWidget);
      expect(tester.getSize(row), standing);
      expect(find.text(_proxy.warning.killSwitch), findsNothing);
      expect(segmentFocus(tester, _proxy.mode.proxy)?.hasPrimaryFocus, isTrue);

      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(row, findsNothing);

      await tester.tap(find.text(_proxy.mode.vpn));
      await letWritesFinish(tester);
      expect(row, findsOneWidget);
    });
  }

  for (final shell in [ShellMode.mobile, ShellMode.tablet]) {
    testMode('${shell.name} shows its kill switch in a proxy mode only while '
        'Android blocks', (tester) async {
      final blocked = StreamController<bool>.broadcast();
      addTearDown(blocked.close);
      await storeProxy();
      await pumpSettings(
        tester,
        shell,
        lockdown: PlatformSystemKillSwitch(
          isAndroid: true,
          readAlwaysOn: () async => null,
          networkBlocked: blocked.stream,
        ),
      );
      if (shell == ShellMode.tablet) await openConnection(tester);
      final row = find.byType(KillSwitchRow);
      final warning = find.text(_proxy.warning.blockWithoutVpn);
      expect(row, findsNothing);
      expect(warning, findsNothing);

      blocked.add(true);
      await pumpFrames(tester);
      expect(row, findsOneWidget);
      expect(warning, findsOneWidget);
      Focus.of(
        tester.element(find.text(_labels.settings.killSwitch.title)),
      ).requestFocus();
      await tester.pump();

      blocked.add(false);
      await pumpFrames(tester);
      await pumpFrames(tester);
      expect(row, findsNothing);
      expect(warning, findsNothing);
      expect(segmentFocus(tester, _proxy.mode.proxy)?.hasPrimaryFocus, isTrue);
      expect(find.text(_proxy.mode.proxy).first.hitTestable(), findsOneWidget);

      await storeProxy(mode: ConnectionMode.vpn);
      await letWritesFinish(tester);
      expect(row, findsOneWidget);
    });
  }

  testMode('a block Android lifts takes the lockdown seen before with it', (
    tester,
  ) async {
    final blocked = StreamController<bool>.broadcast();
    addTearDown(blocked.close);
    await storeProxy();
    VpnAlwaysOn? answer = const VpnAlwaysOn(enabled: true, lockdown: true);
    await pumpSettings(
      tester,
      ShellMode.mobile,
      lockdown: PlatformSystemKillSwitch(
        isAndroid: true,
        readAlwaysOn: () async => answer,
        networkBlocked: blocked.stream,
      ),
    );
    answer = null;
    blocked.add(true);
    await pumpFrames(tester);
    expect(find.text(_proxy.warning.blockWithoutVpn), findsOneWidget);

    blocked.add(false);
    await pumpFrames(tester);
    expect(find.text(_proxy.warning.blockWithoutVpn), findsNothing);
  });

  testMode(
    'a request for the kill switch is taken when a proxy hides its row',
    (tester) async {
      await storeProxy();
      await pumpSettings(
        tester,
        ShellMode.desktopSimple,
        killSwitch: FakeWindowsKillSwitch(
          const WindowsKillSwitchState(
            service: WindowsServicePresence.running,
            reported: true,
          ),
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SettingsScreen)),
      );
      container.read(killSwitchRowFocusProvider.notifier).request();
      await pumpFrames(tester);

      expect(container.read(killSwitchRowFocusProvider), 0);
      expect(find.text(_proxy.mode.title), findsNothing);
    },
  );
}
