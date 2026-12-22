// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/link_lost.dart';
import 'package:glitch/features/home/presentation/connection_mode_line.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/features/home/presentation/play_status_head.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnSessionKind;
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart' as fixtures;
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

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

  testWidgets('a listening proxy keeps its login when settings change', (
    tester,
  ) async {
    String? copied;
    captureClipboard((text) => copied = text);
    final vpn =
        FakeVpnService()
          ..proxyCredentials = const ProxyCredentials(
            login: _login,
            password: _password,
          );
    final database = inMemoryStore();
    final active = ActiveConnection(vpn, SettingsRepository(database));
    final preferences = StreamController<AppPreferences>();
    addTearDown(preferences.close);
    final initial = proxyPreferences();
    preferences.add(initial);
    await tester.runAsync(() async {
      await active.restored;
      await active.started([1], proxy: initial.sessionProxy);
    });
    await pumpHome(
      tester,
      mode: ShellMode.desktopSimple,
      root: const HomeShell(animate: false),
      overrides: [
        ...homeOverrides(
          vpn: vpn,
          db: database,
          active: active,
          preferencesStream: preferences.stream,
        ),
      ],
    );
    vpn.emit(VpnStatus.connected);
    await tester.runAsync(() async {
      active.settled();
      await active.recorded;
    });
    await pumpFrames(tester);

    expect(find.text(words.connectionInfo.state.connected), findsNothing);
    expect(find.text(_address), findsOneWidget);
    await tester.tap(find.text(_address));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final replacement = fixtures.preferences(
      connectionMode: ConnectionMode.proxy,
      proxy: const ProxySettings(
        port: 15808,
        login: 'replacement12',
        password: 'replacement-password',
      ),
    );
    preferences.add(replacement);
    await tester.pump();
    expect(find.text(_login), findsOneWidget);
    expect(find.text('replacement12'), findsNothing);

    await tester.runAsync(() async {
      await active.started([2], proxy: replacement.sessionProxy);
      active.replaceRefused();
      await active.recorded;
    });
    preferences.add(proxyPreferences(auth: false));
    await tester.pump();

    expect(find.text(_login), findsOneWidget);
    expect(find.text(_password), findsOneWidget);
    final passwordRow = find.ancestor(
      of: find.text(_password),
      matching: find.byType(GlitchSettingsValueRow),
    );
    await tester.tap(
      find.descendant(
        of: passwordRow,
        matching: findIconButton(
          '${words.accessibility.copy}: ${words.hotspot.password}',
        ),
      ),
    );
    await tester.pump();
    expect(copied, _password);

    await tester.tap(find.text(words.proxy.copyAsUrl));
    await tester.pump();
    expect(copied, 'socks5://$_login:$_password@$_address');
  });

  testWidgets('the system proxy panel stops offering access on disconnect', (
    tester,
  ) async {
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

    vpn.emit(VpnStatus.disconnected);
    await pumpFrames(tester);
    expect(find.text(_address), findsNothing);
    expect(find.text(words.proxy.copyAsUrl), findsNothing);
  });

  testWidgets('an Android reattach offers only the recorded address', (
    tester,
  ) async {
    final vpn =
        FakeVpnService(platform: RoutingPlatform.android)
          ..reportedSessionKind = VpnSessionKind.proxy
          ..emit(VpnStatus.connected);
    final database = inMemoryStore();
    final settings = SettingsRepository(database);
    final active = await tester.runAsync(() async {
      await settings.setConnectedServerIds([
        1,
      ], proxy: const SessionProxy(mode: ConnectionMode.proxy, port: 15808));
      final session = ActiveConnection(vpn, settings);
      await session.restored;
      return session;
    });
    await pumpHome(
      tester,
      mode: ShellMode.mobile,
      root: const HomeShell(animate: false),
      overrides: [
        ...homeOverrides(
          vpn: vpn,
          db: database,
          active: active!,
          preferences: proxyPreferences(),
        ),
      ],
    );
    const recordedAddress = '127.0.0.1:15808';
    await tester.tap(find.text(recordedAddress));
    await pumpFrames(tester);

    expect(find.text(recordedAddress), findsWidgets);
    expect(find.text(words.proxy.copyAsUrl), findsNothing);
    expect(find.text(_login), findsNothing);
    expect(find.text(_password), findsNothing);
  });

  // The proxy goldens have an address. An Android reattach can report the kind alone.
  for (final storedProxy in [null, 'unreadable']) {
    testWidgets('Android reattach without a valid port ($storedProxy)', (
      tester,
    ) async {
      final vpn =
          FakeVpnService(platform: RoutingPlatform.android)
            ..reportedSessionKind = VpnSessionKind.proxy
            ..emit(VpnStatus.connected);
      final database = inMemoryStore();
      final settings = SettingsRepository(database);
      final active = await tester.runAsync(() async {
        await settings.setConnectedServerIds([1]);
        await (database.update(database.appSettings)..where(
          (row) => row.id.equals(settingsRowId),
        )).write(AppSettingsCompanion(connectedProxy: Value(storedProxy)));
        final session = ActiveConnection(vpn, settings);
        await session.restored;
        return session;
      });
      await pumpHome(
        tester,
        mode: ShellMode.mobile,
        root: const HomeShell(animate: false),
        overrides: [
          ...homeOverrides(
            vpn: vpn,
            db: database,
            active: active!,
            preferences: fixtures.preferences(
              connectionMode: ConnectionMode.proxy,
              proxy: const ProxySettings(port: 16808),
            ),
          ),
        ],
      );

      expect(find.text(words.proxy.mode.proxy), findsOneWidget);
      expect(find.text(words.connectionInfo.state.connected), findsNothing);
      expect(find.text(_address), findsNothing);
      expect(find.text('127.0.0.1:16808'), findsNothing);
    });
  }

  // A turned or unfolded phone takes the tablet's Home. No golden shows it or the television in a proxy mode.
  for (final shell in [ShellMode.tablet, ShellMode.television]) {
    testWidgets('the hero of the ${shell.name} names a running proxy', (
      tester,
    ) async {
      final vpn = FakeVpnService();
      await pumpHome(
        tester,
        mode: shell,
        root: const HomeShell(animate: false),
        overrides: [
          ...homeOverrides(
            vpn: vpn,
            groups: homeGroups(),
            preferences: proxyPreferences(),
          ),
          runningProxyProvider.overrideWithValue(
            const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
          ),
        ],
      );
      expect(find.text(words.proxy.notRunning), findsOneWidget);

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);
      expect(find.text(words.connectionInfo.state.connected), findsNothing);
      expect(find.text(_address), findsOneWidget);
      expect(
        find.byType(ProxyAddressLink),
        shell == ShellMode.tablet ? findsOneWidget : findsNothing,
      );
    });
  }

  // Bounds a golden cannot see.
  for (final (homeStyle, name) in [
    (HomeStyle.button, 'under the mascot'),
    (HomeStyle.list, 'on Home with Play'),
  ]) {
    testWidgets('the address $name takes a finger 48 high', (tester) async {
      final vpn = FakeVpnService();
      await pumpHome(
        tester,
        mode: ShellMode.mobile,
        root: const HomeShell(animate: false),
        overrides: [
          ...homeOverrides(
            vpn: vpn,
            groups: homeGroups(),
            preferences: proxyPreferences(homeStyle: homeStyle),
          ),
          runningProxyProvider.overrideWithValue(
            const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
          ),
        ],
      );
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      final center = tester.getCenter(find.byType(ProxyAddressLink));
      for (final below in [-20.0, 0.0, 20.0]) {
        await tester.tapAt(center.translate(0, below));
        await pumpFrames(tester);
        expect(find.text(words.deviceLink.address), findsOneWidget);
        await tester.binding.handlePopRoute();
        await pumpFrames(tester, frames: 16);
        expect(find.text(words.deviceLink.address), findsNothing);
      }
    });
  }

  testWidgets('the traffic gives its room to the address', (tester) async {
    for (final (mode, figures) in [
      (ConnectionMode.vpn, 2),
      (ConnectionMode.proxy, 0),
    ]) {
      await pumpScreen(
        tester,
        PlayStatusHead(key: ValueKey(mode)),
        mode: ShellMode.mobile,
        settle: false,
        tickersEnabled: true,
        overrides: [
          ...homeOverrides(
            vpn: FakeVpnService(),
            preferences: proxyPreferences(mode: mode),
          ),
          connectionPhaseProvider.overrideWithValue(ConnectionPhase.connected),
          reportedStatsProvider.overrideWithBuild(
            (_, _) => VpnStats.now(4404019, 439398, 1438000),
          ),
          runningProxyProvider.overrideWithValue(
            mode == ConnectionMode.vpn
                ? null
                : const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
          ),
          homeCollectingProvider.overrideWithValue(false),
          linkLostProvider.overrideWithValue(false),
        ],
      );
      await pumpFrames(tester);
      expect(find.byType(TrafficFigure), findsNWidgets(figures));
      expect(find.text('23m 58s'), findsOneWidget);
    }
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

  // SP6's menu shows the saved and running modes in agreement.
  testWidgets('Home names the VPN that survives a refused proxy replacement', (
    tester,
  ) async {
    final vpn = FakeVpnService();
    final database = inMemoryStore();
    final active = ActiveConnection(vpn, SettingsRepository(database));
    final chosen = proxyPreferences();
    await tester.runAsync(() async {
      await active.restored;
      await active.started([1]);
      vpn.emit(VpnStatus.connected);
      active.settled();
      await active.started([2], proxy: chosen.sessionProxy);
      active.replaceRefused();
      await active.recorded;
    });

    await pumpHome(
      tester,
      mode: ShellMode.desktopSimple,
      root: const Column(
        children: [
          Expanded(child: HomeScreen(animate: false)),
          PlayStatusHead(),
          ConnectionModeLine(),
        ],
      ),
      overrides: [
        ...homeOverrides(
          vpn: vpn,
          db: database,
          active: active,
          preferences: chosen,
        ),
      ],
    );

    expect(find.text(words.connectionInfo.state.connected), findsNWidgets(2));
    expect(find.text(words.proxy.mode.proxy), findsNothing);
    expect(find.text(words.proxy.mode.vpn), findsOneWidget);

    await tester.tap(find.text(words.proxy.mode.vpn));
    await pumpFrames(tester);

    final vpnRow = tester.widget<GlitchMenuRow>(
      find.widgetWithText(GlitchMenuRow, words.proxy.mode.vpn),
    );
    final proxyRow = tester.widget<GlitchMenuRow>(
      find.widgetWithText(GlitchMenuRow, words.proxy.mode.proxy),
    );
    expect(vpnRow.checked, isTrue);
    expect(proxyRow.checked, isFalse);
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
