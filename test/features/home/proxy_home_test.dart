// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/link_lost.dart';
import 'package:glitch/features/home/presentation/connection_mode_line.dart';
import 'package:glitch/features/home/presentation/play_status_head.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart' as fixtures;
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

const _password = 'sample-secret-1';
const _login = 'reader12';
const _address = '127.0.0.1:10808';

void main() {
  setUpAll(loadAppFonts);
  final words = AppLocale.en.buildSync();

  AppPreferences proxyPreferences({
    ConnectionMode mode = ConnectionMode.proxy,
    bool auth = true,
    HomeStyle homeStyle = HomeStyle.button,
  }) => fixtures.preferences(
    connectionMode: mode,
    homeStyle: homeStyle,
    proxy: ProxySettings(
      auth: auth,
      login: auth ? _login : null,
      password: auth ? _password : null,
    ),
  );

  Future<void> pump({
    required WidgetTester tester,
    required ConnectionMode mode,
    ShellMode shell = ShellMode.desktopSimple,
    SessionProxy? running,
    HomeStyle homeStyle = HomeStyle.button,
    bool auth = true,
    bool killSwitch = false,
  }) => pumpHome(
    tester,
    mode: shell,
    root: const HomeShell(animate: false),
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
        preferences: proxyPreferences(
          mode: mode,
          auth: auth,
          homeStyle: homeStyle,
        ),
      ),
      runningProxyProvider.overrideWithValue(running),
      if (killSwitch) windowsKillSwitchHoldsProvider.overrideWithValue(true),
    ],
  );

  testWidgets('a proxy that is not running says so', (tester) async {
    await pump(tester: tester, mode: ConnectionMode.proxy);
    expect(find.text(words.proxy.notRunning), findsOneWidget);
    expect(find.text(words.home.status.notConnected), findsNothing);
    expect(find.text(_address), findsNothing);
  });

  testWidgets('Play says the proxy is not running', (tester) async {
    await pumpScreen(
      tester,
      const PlayStatusHead(),
      mode: ShellMode.mobile,
      settle: false,
      tickersEnabled: true,
      overrides: [
        ...homeOverrides(
          vpn: FakeVpnService(),
          preferences: fixtures.preferences(
            connectionMode: ConnectionMode.proxy,
          ),
        ),
        connectionPhaseProvider.overrideWithValue(ConnectionPhase.disconnected),
        runningProxyProvider.overrideWithValue(null),
        homeCollectingProvider.overrideWithValue(false),
        linkLostProvider.overrideWithValue(false),
      ],
    );
    await pumpFrames(tester);
    expect(find.text(words.proxy.notRunning), findsOneWidget);
  });

  testWidgets('system proxy that is not running says so', (tester) async {
    await pump(tester: tester, mode: ConnectionMode.systemProxy);
    expect(find.text(words.proxy.systemNotRunning), findsOneWidget);
  });

  testWidgets('a listening proxy is the address, and the panel copies it', (
    tester,
  ) async {
    String? copied;
    captureClipboard((text) => copied = text);
    final vpn = FakeVpnService();
    await pumpHome(
      tester,
      mode: ShellMode.desktopSimple,
      root: const HomeShell(animate: false),
      overrides: [
        ...homeOverrides(vpn: vpn, preferences: proxyPreferences()),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
      ],
    );
    vpn.emit(VpnStatus.connected);
    await pumpFrames(tester);

    expect(find.text(words.connectionInfo.state.connected), findsNothing);
    expect(find.text(_address), findsOneWidget);
    await tester.tap(find.text(_address));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(_login), findsOneWidget);
    expect(find.text(_password), findsOneWidget);
    final passwordRow = find.ancestor(
      of: find.text(_password),
      matching: find.byType(GlitchSettingsValueRow),
    );
    await tester.tap(
      find.descendant(
        of: passwordRow,
        matching: findIconButton(words.accessibility.copy),
      ),
    );
    await tester.pump();
    expect(copied, _password);

    await tester.tap(find.text(words.proxy.copyAsUrl));
    await tester.pump();
    expect(copied, 'socks5://$_login:$_password@$_address');
  });

  testWidgets('a system proxy panel has no login', (tester) async {
    String? copied;
    captureClipboard((text) => copied = text);
    final vpn = FakeVpnService();
    await pumpHome(
      tester,
      mode: ShellMode.mobile,
      root: const HomeShell(animate: false),
      overrides: [
        ...homeOverrides(
          vpn: vpn,
          preferences: proxyPreferences(mode: ConnectionMode.systemProxy),
        ),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.systemProxy, port: 10808),
        ),
      ],
    );
    vpn.emit(VpnStatus.connected);
    await pumpFrames(tester);
    await tester.tap(find.text(_address));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(_password), findsNothing);
    expect(find.text(_login), findsNothing);
    await tester.tap(find.text(words.proxy.copyAsUrl));
    await tester.pump();
    expect(copied, 'socks5://$_address');
  });

  testWidgets('an error names the mode', (tester) async {
    final vpn = FakeVpnService();
    await pumpHome(
      tester,
      mode: ShellMode.desktopSimple,
      root: const HomeShell(animate: false),
      overrides: [...homeOverrides(vpn: vpn, preferences: proxyPreferences())],
    );
    vpn.emit(VpnStatus.error);
    await pumpFrames(tester);
    expect(find.text(words.proxy.mode.proxy), findsWidgets);
    expect(find.text(words.connectionInfo.state.error), findsOneWidget);
    expect(find.text(_address), findsNothing);
  });

  testWidgets('the address stays hidden while a proxy is connecting', (
    tester,
  ) async {
    final vpn = FakeVpnService();
    await pumpHome(
      tester,
      mode: ShellMode.mobile,
      root: const HomeShell(animate: false),
      overrides: [
        ...homeOverrides(vpn: vpn, preferences: proxyPreferences()),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
      ],
    );
    vpn.emit(VpnStatus.connecting);
    await pumpFrames(tester);
    expect(find.text(words.connectionInfo.state.connecting), findsOneWidget);
    expect(find.text(_address), findsNothing);
  });

  testWidgets('a held kill switch keeps its line under the phrase', (
    tester,
  ) async {
    await pump(tester: tester, mode: ConnectionMode.proxy, killSwitch: true);
    expect(find.text(words.proxy.notRunning), findsOneWidget);
    expect(find.text(words.home.killSwitchHolds), findsOneWidget);
  });

  testWidgets('the chip shows the stored mode and a listening address', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ConnectionModeLine(),
      mode: ShellMode.desktopAdvanced,
      settle: false,
      tickersEnabled: true,
      overrides: [
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            fixtures.preferences(connectionMode: ConnectionMode.proxy),
          ),
        ),
        connectionPhaseProvider.overrideWithValue(ConnectionPhase.connected),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
        homeCollectingProvider.overrideWithValue(false),
        linkLostProvider.overrideWithValue(false),
      ],
    );
    await pumpFrames(tester);
    expect(
      find.descendant(
        of: find.byType(ConnectionModeLine),
        matching: find.text(words.proxy.mode.proxy),
      ),
      findsOneWidget,
    );
    expect(find.text(_address), findsOneWidget);
  });

  testWidgets('the mode chip stores the choice', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      await pumpScreen(
        tester,
        const ConnectionModeLine(),
        mode: ShellMode.desktopAdvanced,
        settle: false,
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          connectionPhaseProvider.overrideWithValue(
            ConnectionPhase.disconnected,
          ),
          runningProxyProvider.overrideWithValue(null),
          homeCollectingProvider.overrideWithValue(false),
          linkLostProvider.overrideWithValue(false),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(fixtures.preferences()),
          ),
        ],
      );
      await tester.pump();

      await tester.tap(find.text(words.proxy.mode.vpn));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(words.proxy.mode.systemProxy), findsOneWidget);

      await tester.tap(find.text(words.proxy.mode.proxy));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final stored =
          await (db.select(db.appSettings)
            ..where((row) => row.id.equals(settingsRowId))).getSingle();
      expect(stored.connectionMode, ConnectionMode.proxy);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a refused mode change is reported', (tester) async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    await pumpScreen(
      tester,
      const ConnectionModeLine(),
      mode: ShellMode.desktopAdvanced,
      settle: false,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        settingsRepositoryProvider.overrideWithValue(_RefusingSettings(db)),
        connectionPhaseProvider.overrideWithValue(ConnectionPhase.disconnected),
        runningProxyProvider.overrideWithValue(null),
        homeCollectingProvider.overrideWithValue(false),
        linkLostProvider.overrideWithValue(false),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(fixtures.preferences()),
        ),
      ],
    );
    await tester.pump();
    await tester.tap(find.text(words.proxy.mode.vpn));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text(words.proxy.mode.proxy));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text(words.storeFailure.notSaved), findsOneWidget);
    final stored =
        await (db.select(db.appSettings)
          ..where((row) => row.id.equals(settingsRowId))).getSingle();
    expect(stored.connectionMode, ConnectionMode.vpn);
  });

  testWidgets('a phone hides system proxy from the chip', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await pumpScreen(
        tester,
        const ConnectionModeLine(),
        mode: ShellMode.desktopAdvanced,
        settle: false,
        overrides: [
          connectionPhaseProvider.overrideWithValue(
            ConnectionPhase.disconnected,
          ),
          runningProxyProvider.overrideWithValue(null),
          homeCollectingProvider.overrideWithValue(false),
          linkLostProvider.overrideWithValue(false),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(fixtures.preferences()),
          ),
        ],
      );
      await tester.pump();
      await tester.tap(find.text(words.proxy.mode.vpn));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(words.proxy.mode.systemProxy), findsNothing);
      expect(find.text(words.proxy.mode.proxy), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

class _RefusingSettings extends SettingsRepository {
  _RefusingSettings(super.db);

  @override
  Future<Result<void, RepositoryFailure>> setConnectionMode(
    ConnectionMode mode,
  ) async => const Err(StoreUnavailable(StoreUnwritable()));
}
