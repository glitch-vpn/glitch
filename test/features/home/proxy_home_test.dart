// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/connect_button.dart';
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
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/vpn_service.dart' show ConnectFailure;
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/link_lost.dart';
import 'package:glitch/features/home/presentation/advanced_details.dart';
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
import '../../support/pressable_height.dart';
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
    captureSecretClipboard((text) => copied = text);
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
    expect(copied, 'http://$_login:$_password@$_address');
  });

  testWidgets('the system proxy panel stops offering access on disconnect', (
    tester,
  ) async {
    String? copied;
    captureSecretClipboard((text) => copied = text);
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
    expect(copied, 'http://$_address');

    vpn.emit(VpnStatus.disconnected);
    await pumpFrames(tester);
    expect(find.text(_address), findsNothing);
    expect(find.text(words.proxy.copyAsUrl), findsNothing);
  });

  testWidgets('a system proxy whose setting was taken is a proxy with its '
      'address and a URL', (tester) async {
    String? copied;
    captureSecretClipboard((text) => copied = text);
    final vpn = FakeVpnService();
    final database = inMemoryStore();
    final active = ActiveConnection(vpn, SettingsRepository(database));
    final preferences = proxyPreferences(mode: ConnectionMode.systemProxy);
    await tester.runAsync(() async {
      await active.restored;
      await active.started([1], proxy: preferences.sessionProxy);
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
          preferences: preferences,
        ),
      ],
    );
    vpn.emit(VpnStatus.connected);
    await tester.runAsync(() async {
      active.settled();
      await active.recorded;
    });
    await pumpFrames(tester);
    expect(find.text(words.proxy.mode.systemProxy), findsOneWidget);

    vpn.takeSystemProxy();
    await pumpFrames(tester);
    expect(find.text(words.proxy.mode.systemProxy), findsNothing);
    expect(find.text(words.proxy.mode.proxy), findsOneWidget);

    await tester.tap(find.text(_address));
    await pumpFrames(tester);
    expect(find.text(_login), findsNothing);
    await tester.tap(find.text(words.proxy.copyAsUrl));
    await tester.pump();
    expect(copied, 'http://$_address');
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

  // A turned or unfolded phone takes the tablet's Home.
  testWidgets('the tablet names a running proxy', (tester) async {
    final vpn = FakeVpnService();
    await pumpHome(
      tester,
      mode: ShellMode.tablet,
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
    expect(find.byType(ProxyAddressLink), findsOneWidget);
  });

  // Bounds a golden cannot see.
  for (final (shell, homeStyle, height, selected) in [
    (ShellMode.mobile, HomeStyle.button, 48, true),
    (ShellMode.mobile, HomeStyle.list, 48, true),
    (ShellMode.tablet, HomeStyle.button, 48, true),
    // With no server to name the status is its lowest.
    (ShellMode.tablet, HomeStyle.button, 48, false),
    (ShellMode.desktopSimple, HomeStyle.list, 24, true),
  ]) {
    testWidgets('the address takes a press $height high on the ${shell.name} '
        'with ${homeStyle.name}${selected ? '' : ' and no server'}', (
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
            preferences: proxyPreferences(homeStyle: homeStyle),
          ),
          if (selected)
            homeControllerProvider.overrideWith(
              () => SelectedHomeController(const SelectedServer(11)),
            ),
          runningProxyProvider.overrideWithValue(
            const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
          ),
        ],
      );
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      expect(find.text('Amsterdam 1'), selected ? findsWidgets : findsNothing);
      expect(pressableHeight(tester, find.byType(ProxyAddressLink)), height);
      await tester.tap(find.byType(ProxyAddressLink));
      await pumpFrames(tester);
      expect(find.text(words.deviceLink.address), findsOneWidget);
    });
  }

  for (final shell in [ShellMode.mobile, ShellMode.tablet]) {
    testWidgets('Connect keeps its lower edge over the address on the '
        '${shell.name}', (tester) async {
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
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      final connect = tester.getRect(find.byType(ConnectButton));
      final address = tester.getCenter(find.byType(ProxyAddressLink));
      await tester.tapAt(Offset(address.dx, connect.bottom - 1));
      await pumpFrames(tester);

      expect(find.text(words.deviceLink.address), findsNothing);
      expect(vpn.disconnects, 1);
    });
  }

  testWidgets('the panel stays while the server changes', (tester) async {
    final phase = ValueNotifier(ConnectionPhase.connected);
    addTearDown(phase.dispose);
    await pumpHome(
      tester,
      mode: ShellMode.desktopSimple,
      root: const HomeShell(animate: false),
      overrides: [
        ...homeOverrides(
          vpn: FakeVpnService(),
          preferences: proxyPreferences(),
        ),
        connectionPhaseProvider.overrideWith((ref) {
          phase.addListener(ref.invalidateSelf);
          ref.onDispose(() => phase.removeListener(ref.invalidateSelf));
          return phase.value;
        }),
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
      ],
    );
    await tester.tap(find.byType(ProxyAddressLink));
    await pumpFrames(tester);

    phase.value = ConnectionPhase.switching;
    await pumpFrames(tester);
    expect(find.text(words.deviceLink.address), findsOneWidget);
  });

  // The advanced column at its narrowest, which a larger interface scale gives it.
  for (final locale in AppLocale.values) {
    testWidgets('the mode line holds both in ${locale.languageCode} at its '
        'narrowest', (tester) async {
      await pumpScreen(
        tester,
        const Align(alignment: Alignment.topLeft, child: ConnectionModeLine()),
        mode: ShellMode.desktopAdvanced,
        size: const Size(184, 200),
        locale: locale,
        // One frame lays the line out.
        settle: false,
        overrides: [
          connectionPhaseProvider.overrideWithValue(ConnectionPhase.connected),
          runningProxyProvider.overrideWithValue(
            const SessionProxy(mode: ConnectionMode.systemProxy, port: 10808),
          ),
          homeCollectingProvider.overrideWithValue(false),
          linkLostProvider.overrideWithValue(false),
        ],
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      final line = tester.getRect(find.byType(ConnectionModeLine));
      final address = tester.getRect(find.text(_address));
      expect(line.contains(address.topLeft), isTrue);
      expect(line.contains(address.bottomRight), isTrue);
    });
  }

  // The smallest window at the largest interface scale.
  for (final locale in AppLocale.values) {
    testWidgets('every fact is whole at 1.5 in ${locale.languageCode}', (
      tester,
    ) async {
      Future<void> pumpAdvanced(FakeVpnService vpn) => pumpHome(
        tester,
        mode: ShellMode.desktopAdvanced,
        root: const HomeShell(animate: false),
        scale: 1.5,
        locale: locale,
        overrides: [
          ...homeOverrides(
            vpn: vpn,
            groups: homeGroups(),
            preferences: proxyPreferences(),
          ),
          homeControllerProvider.overrideWith(
            () => SelectedHomeController(const SelectedServer(11)),
          ),
          runningProxyProvider.overrideWithValue(
            const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
          ),
        ],
      );
      void expectWhole() {
        final column = tester.getRect(
          find.ancestor(
            of: find.byType(AdvancedDetails),
            matching: find.byType(SingleChildScrollView),
          ),
        );
        final facts = find.descendant(
          of: find.descendant(
            of: find.byType(AdvancedDetails),
            matching: find.byType(Table),
          ),
          matching: find.byType(RichText),
        );
        for (final fact in facts.evaluate()) {
          final paragraph = fact.renderObject! as RenderParagraph;
          final right =
              paragraph.localToGlobal(Offset(paragraph.size.width, 0)).dx;
          final text = paragraph.text.toPlainText();
          expect(right, lessThanOrEqualTo(column.right), reason: text);
          expect(paragraph.didExceedMaxLines, isFalse, reason: text);
          expect(
            paragraph.getMaxIntrinsicWidth(double.infinity) <=
                    paragraph.size.width + 0.01 ||
                paragraph.maxLines != 1,
            isTrue,
            reason: '$text is cut',
          );
        }
      }

      final vpn = FakeVpnService();
      await pumpAdvanced(vpn);
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);
      // No address yet, and then the longest.
      expectWhole();
      vpn.emitStats(VpnStats.now(4404019, 439398, 143800000));
      vpn.emitExternalIp(
        ipv4: '198.51.100.143',
        ipv6: '2001:db8:3812:76cb:9f21:6d0e:44aa:1b2c',
      );
      await pumpFrames(tester);
      expectWhole();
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

  for (final (picked, reconnects) in [
    (ConnectionMode.proxy, 1),
    (ConnectionMode.vpn, 0),
  ]) {
    testWidgets('picking ${picked.name} over a VPN that a stored proxy did not '
        'replace asks $reconnects times', (tester) async {
      final vpn = FakeVpnService();
      final database = inMemoryStore();
      final active = ActiveConnection(vpn, SettingsRepository(database));
      final chosen = proxyPreferences();
      await tester.runAsync(() async {
        await active.restored;
        await active.started([1]);
        vpn.emit(VpnStatus.connected);
        active.settled();
        await active.recorded;
      });
      final home = _CountingReconnects();
      await pumpHome(
        tester,
        mode: ShellMode.desktopAdvanced,
        root: const HomeShell(animate: false),
        overrides: [
          ...homeOverrides(
            vpn: vpn,
            db: database,
            active: active,
            preferences: chosen,
          ),
          homeControllerProvider.overrideWith(() => home),
        ],
      );
      final chip = find.descendant(
        of: find.byType(ConnectionModeLine),
        matching: find.text(words.proxy.mode.vpn),
      );
      await tester.tap(chip);
      await pumpFrames(tester);
      await tester.tap(
        find.widgetWithText(
          GlitchMenuRow,
          picked == ConnectionMode.vpn
              ? words.proxy.mode.vpn
              : words.proxy.mode.proxy,
        ),
      );
      await pumpFrames(tester);

      expect(home.reconnects, reconnects);
    });
  }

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

class _CountingReconnects extends HomeController {
  var reconnects = 0;

  @override
  Future<Result<void, ConnectFailure>> reconnect({
    bool consentGranted = false,
  }) async {
    reconnects++;
    return const Ok(null);
  }
}

class _RefusingSettings extends SettingsRepository {
  _RefusingSettings(super.db);

  @override
  Future<Result<void, RepositoryFailure>> setConnectionMode(
    ConnectionMode mode,
  ) async => const Err(StoreUnavailable(StoreUnwritable()));
}
