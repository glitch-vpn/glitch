// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/subscription_status.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch/features/connection_info/presentation/connection_info_page.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/connection_mode_line.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/connection_info_fixtures.dart';
import '../support/copy_button.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart' as fixtures;
import '../support/inspector_host.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';

const _address = '127.0.0.1:10808';
const _login = 'u5k2m9qd';
const _password = 'Xr7pQ2vLm9KdT4wz';

const _windows = TargetPlatformVariant({TargetPlatform.windows});

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });
  final words = AppLocale.en.buildSync();

  Future<void> capture(WidgetTester tester, String name) async {
    await precacheVisibleImages(tester, settle: false);
    await tester.pump(const Duration(milliseconds: 50));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  Future<void> pumpProxyHome(
    WidgetTester tester, {
    required ShellMode mode,
    required ThemeVariant variant,
    bool play = false,
    bool connected = false,
    ConnectionPhase? phase,
    ConnectionMode connectionMode = ConnectionMode.proxy,
    bool killSwitch = false,
  }) async {
    final preferences = fixtures.preferences(
      connectionMode: connectionMode,
      homeStyle: play ? HomeStyle.list : HomeStyle.button,
      proxy: ProxySettings(
        auth: connectionMode == ConnectionMode.proxy,
        login: connectionMode == ConnectionMode.proxy ? _login : null,
        password: connectionMode == ConnectionMode.proxy ? _password : null,
      ),
    );
    final groups = homeGroups();
    LiveSavedServer? live;
    if (connected) {
      for (final group in groups) {
        for (final server in group.servers) {
          if (server.id == 11) {
            live = LiveSavedServer(provider: group.provider, server: server);
          }
        }
      }
    }
    final service = FakeVpnService();
    await pumpHome(
      tester,
      root: const HomeShell(animate: false),
      mode: mode,
      size: mode.frame,
      variant: variant,
      overrides: [
        if (!connected && phase != null)
          connectionPhaseProvider.overrideWithValue(phase),
        ...homeOverrides(
          vpn: service,
          groups: groups,
          subscriptions: homeSubscriptions(),
          preferences: preferences,
        ),
        statusBarMomentProvider.overrideWithValue(tvMoment),
        homeControllerProvider.overrideWith(
          () => SelectedHomeController(const SelectedServer(11)),
        ),
        if (live != null) liveConnectionProvider.overrideWithValue(live),
        runningProxyProvider.overrideWithValue(
          connected
              ? SessionProxy.withReportedLogin(
                mode: connectionMode,
                port: 10808,
                credentials: preferences.proxy.credentials,
              )
              : null,
        ),
        homeCollectingProvider.overrideWithValue(false),
        if (killSwitch) windowsKillSwitchHoldsProvider.overrideWithValue(true),
      ],
    );
    if (!connected) return;
    service.emit(VpnStatus.connected);
    await pumpFrames(tester);
    service.emitStats(VpnStats.now(4404019, 439398, 1438000));
    await pumpFrames(tester);
  }

  Future<void> showRefusal(WidgetTester tester, String message) async {
    GlitchToastMessenger.maybeOf(tester.element(find.byType(HomeShell)))!.show(
      type: GlitchToastType.error,
      message: message,
      duration: const Duration(minutes: 10),
    );
    await tester.pump();
  }

  Future<void> openAccess(WidgetTester tester, {bool copied = false}) async {
    captureClipboard((_) {});
    await tester.tap(find.text(_address));
    await pumpFrames(tester);
    if (!copied) return;
    await tester.tap(find.text(words.proxy.copyAsUrl));
    await tester.pump();
  }

  Future<void> pumpInfo(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant,
    ConnectionMode connectionMode,
  ) async {
    final vpn = FakeVpnService(initialLogLevel: LogLevelChoice.off)
      ..loggedLines.addAll(sampleLogs);
    final preferences = fixtures.preferences(
      connectionMode: connectionMode,
      proxy: ProxySettings(
        auth: connectionMode == ConnectionMode.proxy,
        login: connectionMode == ConnectionMode.proxy ? _login : null,
        password: connectionMode == ConnectionMode.proxy ? _password : null,
      ),
    );
    await pumpScreen(
      tester,
      framed(
        const Material(
          type: MaterialType.transparency,
          child: ConnectionInfoPage(),
        ),
      ),
      mode: mode,
      size: mode == ShellMode.mobile ? null : const Size(1124, 690),
      variant: variant,
      settle: false,
      tickersEnabled: true,
      overrides: [
        ...inspectorOverrides(vpn, clock: () => DateTime.utc(2026, 11, 26, 12)),
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(connectedInfo()),
        connectionPhaseProvider.overrideWithValue(ConnectionPhase.connected),
        preferencesProvider.overrideWith((ref) => Stream.value(preferences)),
        runningProxyProvider.overrideWithValue(
          SessionProxy.withReportedLogin(
            mode: connectionMode,
            port: 10808,
            credentials: preferences.proxy.credentials,
          ),
        ),
      ],
    );
    await pumpFrames(tester);
  }

  for (final variant in goldenVariants.entries) {
    // Design golden: SS7 goldens/proxy_session_ss7
    testWidgets('SS7 simple connected ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        connected: true,
      );
      expect(find.text(_address), findsOneWidget);
      await capture(tester, 'proxy_session_ss7_${variant.key}');
    }, variant: _windows);

    // Design golden: SS8 goldens/proxy_session_ss8
    testWidgets('SS8 address open ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        connected: true,
      );
      await openAccess(tester, copied: true);
      expect(find.text(_login), findsOneWidget);
      expect(find.text(_password), findsOneWidget);
      await capture(tester, 'proxy_session_ss8_${variant.key}');
    }, variant: _windows);

    // Design golden: SS39 goldens/proxy_session_ss39
    testWidgets('SS39 not running ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopSimple,
        variant: variant.value,
      );
      expect(find.text(words.proxy.notRunning), findsOneWidget);
      await capture(tester, 'proxy_session_ss39_${variant.key}');
    }, variant: _windows);

    // Design golden: SS40 goldens/proxy_session_ss40
    testWidgets('SS40 port in use ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        phase: ConnectionPhase.error,
      );
      await showRefusal(tester, words.connectFailure.portInUse(port: 10808));
      expect(
        find.text(words.connectFailure.portInUse(port: 10808)),
        findsOneWidget,
      );
      await capture(tester, 'proxy_session_ss40_${variant.key}');
    }, variant: _windows);

    // Design golden: SS41 goldens/proxy_session_ss41
    testWidgets('SS41 kill switch ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        killSwitch: true,
      );
      await showRefusal(tester, words.connectFailure.killSwitchBlocksProxy);
      expect(find.text(words.proxy.notRunning), findsOneWidget);
      expect(find.text(words.home.killSwitchHolds), findsOneWidget);
      await capture(tester, 'proxy_session_ss41_${variant.key}');
    }, variant: _windows);

    // Design golden: SS42 goldens/proxy_session_ss42
    testWidgets('SS42 system proxy not running ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        connectionMode: ConnectionMode.systemProxy,
      );
      expect(find.text(words.proxy.systemNotRunning), findsOneWidget);
      await capture(tester, 'proxy_session_ss42_${variant.key}');
    }, variant: _windows);

    // Design golden: SM12 goldens/proxy_session_sm12
    testWidgets('SM12 phone connected ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
        connected: true,
      );
      expect(find.text(_address), findsOneWidget);
      await capture(tester, 'proxy_session_sm12_${variant.key}');
    });

    // Design golden: SM13 goldens/proxy_session_sm13
    testWidgets('SM13 address open ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
        connected: true,
      );
      await openAccess(tester, copied: true);
      expect(find.text(_password), findsOneWidget);
      await capture(tester, 'proxy_session_sm13_${variant.key}');
    });

    // Design golden: SM55 goldens/proxy_session_sm55
    testWidgets('SM55 not running ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
      );
      expect(find.text(words.proxy.notRunning), findsOneWidget);
      await capture(tester, 'proxy_session_sm55_${variant.key}');
    });

    // Design golden: SM56 goldens/proxy_session_sm56
    testWidgets('SM56 port in use ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
        phase: ConnectionPhase.error,
      );
      await showRefusal(tester, words.connectFailure.portInUse(port: 10808));
      await capture(tester, 'proxy_session_sm56_${variant.key}');
    });

    // Design golden: SP5 goldens/proxy_session_sp5
    testWidgets('SP5 mode chip ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopAdvanced,
        variant: variant.value,
        connected: true,
      );
      expect(find.text(_address), findsOneWidget);
      await capture(tester, 'proxy_session_sp5_${variant.key}');
    }, variant: _windows);

    // Design golden: SP6 goldens/proxy_session_sp6
    testWidgets('SP6 mode menu ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopAdvanced,
        variant: variant.value,
        connected: true,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(ConnectionModeLine),
          matching: find.text(words.proxy.mode.proxy),
        ),
      );
      await pumpFrames(tester);
      expect(find.text(words.proxy.mode.systemProxy), findsOneWidget);
      await capture(tester, 'proxy_session_sp6_${variant.key}');
    }, variant: _windows);

    // Design golden: SP29 goldens/proxy_session_sp29
    testWidgets('SP29 not running ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopAdvanced,
        variant: variant.value,
      );
      expect(find.text(words.proxy.notRunning), findsOneWidget);
      expect(find.text(_address), findsNothing);
      await capture(tester, 'proxy_session_sp29_${variant.key}');
    }, variant: _windows);

    // Design golden: LM27 goldens/proxy_session_lm27
    testWidgets('LM27 Play not running ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
        play: true,
      );
      expect(find.text(words.proxy.notRunning), findsOneWidget);
      await capture(tester, 'proxy_session_lm27_${variant.key}');
    });

    // Design golden: LM30 goldens/proxy_session_lm30
    testWidgets('LM30 Play connected ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.mobile,
        variant: variant.value,
        play: true,
        connected: true,
      );
      expect(find.text(_address), findsOneWidget);
      expect(find.text(words.connectionInfo.state.connected), findsNothing);
      await capture(tester, 'proxy_session_lm30_${variant.key}');
    });

    // Design golden: LS14 goldens/proxy_session_ls14
    testWidgets('LS14 desktop Play connected ${variant.key}', (tester) async {
      await pumpProxyHome(
        tester,
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        play: true,
        connected: true,
      );
      expect(find.text(_address), findsOneWidget);
      expect(find.text(words.connectionInfo.state.connected), findsNothing);
      await capture(tester, 'proxy_session_ls14_${variant.key}');
    }, variant: _windows);

    // Design golden: IP7 goldens/proxy_session_ip7
    testWidgets('IP7 info strip ${variant.key}', (tester) async {
      await pumpInfo(
        tester,
        ShellMode.desktopAdvanced,
        variant.value,
        ConnectionMode.systemProxy,
      );
      expect(find.text(words.proxy.mode.proxy), findsOneWidget);
      expect(find.text(_address), findsOneWidget);
      await capture(tester, 'proxy_session_ip7_${variant.key}');
    });

    // Design golden: IM15 goldens/proxy_session_im15
    testWidgets('IM15 info card ${variant.key}', (tester) async {
      await pumpInfo(
        tester,
        ShellMode.mobile,
        variant.value,
        ConnectionMode.proxy,
      );
      expect(find.text(words.proxy.mode.proxy), findsOneWidget);
      expect(find.text(words.deviceLink.address), findsOneWidget);
      expect(find.text(_address), findsOneWidget);
      await capture(tester, 'proxy_session_im15_${variant.key}');
    });
  }
}
