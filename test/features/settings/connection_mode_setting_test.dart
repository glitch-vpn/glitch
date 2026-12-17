// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/vpn_service.dart' show ConnectFailure;
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:glitch/features/settings/presentation/hotspot_switch_row.dart';
import 'package:glitch/features/settings/presentation/proxy_panel.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/copy_button.dart';
import '../../support/fake_hotspot_service.dart';
import '../../support/fake_system_kill_switch.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fake_windows_kill_switch.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();
final _proxy = _labels.proxy;

const _portKey = Key('proxy-port-field');
const _loginKey = Key('proxy-login-field');
const _passwordKey = Key('proxy-password-field');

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
    FakeSystemKillSwitch? lockdown,
  }) => [
    subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
    configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
    appDatabaseProvider.overrideWithValue(db),
    settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
    availableEnginesProvider.overrideWith(
      (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
    ),
    vpnServiceProvider.overrideWithValue(FakeVpnService()..emit(status)),
    systemKillSwitchProvider.overrideWithValue(
      lockdown ?? FakeSystemKillSwitch(false),
    ),
    windowsKillSwitchProvider.overrideWith(
      () => FakeWindowsKillSwitch(WindowsKillSwitchState(on: killSwitchOn)),
    ),
    proxyPortProbeProvider.overrideWith((ref) => (int port) async => portTaken),
    proxySessionHoldsPortProvider.overrideWith((ref) => (int port) => false),
    routingReconnectProvider.overrideWith(
      (ref) => () async {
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
    FakeSystemKillSwitch? lockdown,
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
