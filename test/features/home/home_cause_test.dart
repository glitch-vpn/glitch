// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/cause_notice.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode, HomeStyle;
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch/features/home/application/connect_steps.dart';
import 'package:glitch/features/home/presentation/add_config_stepper.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_device_network.dart';
import '../../support/fake_system_kill_switch.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/tablet_harness.dart';
import '../../support/tv_harness.dart';

// K9, «The cause under the state», on every Home.

final _labels = AppLocale.en.translations;
const _refusedServer = NoEngineCarriesGroup();

typedef _Home =
    ({
      ShellMode mode,
      HomeStyle style,

      /// The servers stand on the page, so nothing offers a way to them.
      bool lists,
    });

const _homes = <String, _Home>{
  'the phone': (mode: ShellMode.mobile, style: HomeStyle.button, lists: false),
  'the window': (
    mode: ShellMode.desktopSimple,
    style: HomeStyle.button,
    lists: false,
  ),
  'the phone\'s List': (
    mode: ShellMode.mobile,
    style: HomeStyle.list,
    lists: true,
  ),
  'the window\'s List': (
    mode: ShellMode.desktopSimple,
    style: HomeStyle.list,
    lists: true,
  ),
  'the table': (
    mode: ShellMode.desktopAdvanced,
    style: HomeStyle.button,
    lists: true,
  ),
  'the tablet': (mode: ShellMode.tablet, style: HomeStyle.button, lists: true),
  'the television': (
    mode: ShellMode.television,
    style: HomeStyle.button,
    lists: true,
  ),
};

/// Refuses each mode it is asked to store, so no connect follows.
class _RecordedModes extends SettingsRepository {
  _RecordedModes(super.db);

  final chosen = <ConnectionMode>[];

  @override
  Future<Result<void, RepositoryFailure>> setConnectionMode(
    ConnectionMode mode,
  ) async {
    chosen.add(mode);
    return const Err(StoreUnavailable(StoreUnwritable()));
  }
}

void main() {
  setUpAll(loadAppFonts);

  late FakeDeviceNetwork network;
  late FakeSystemKillSwitch systemSettings;
  setUp(() {
    network = FakeDeviceNetwork();
    systemSettings = FakeSystemKillSwitch(null);
  });

  Future<FakeVpnService> pump(
    WidgetTester tester,
    _Home home, {
    ConnectSteps steps = const {},
    Size? size,
    bool killSwitchHolds = false,
    SettingsRepository? settings,
  }) {
    final overrides = [
      if (settings != null)
        settingsRepositoryProvider.overrideWithValue(settings),
      if (killSwitchHolds)
        windowsKillSwitchHoldsProvider.overrideWithValue(true),
      systemKillSwitchProvider.overrideWithValue(systemSettings),
      connectStepsProvider.overrideWithValue(steps),
      if (home.style == HomeStyle.list)
        homeStyleProvider.overrideWithValue(HomeStyle.list),
    ];
    return pumpHomeOver(
      tester,
      mode: home.mode,
      root: switch (home.mode) {
        ShellMode.television => null,
        ShellMode.tablet => tabletShell(),
        _ => const HomeShell(animate: false),
      },
      network: network,
      size: size,
      extraOverrides: overrides,
    );
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Overlay).first));

  Future<void> fail(WidgetTester tester, ConnectFailure failure) async {
    containerOf(
      tester,
    ).read(standingConnectFailureProvider.notifier).tell(failure);
    await pumpFrames(tester);
  }

  testWidgets('a refused sole manual server leads to Add server', (
    tester,
  ) async {
    await pumpHomeOver(
      tester,
      mode: ShellMode.mobile,
      root: const HomeShell(animate: false),
      groups: [
        ProviderWithServers(
          provider: manualProvider,
          servers: [
            savedServer(11, 'Amsterdam 1', providerId: manualProvider.id),
          ],
        ),
      ],
      selection: const SelectedServer(11),
    );
    await fail(tester, _refusedServer);
    expect(find.text(_labels.home.action.changeServer), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(CauseButton),
        matching: find.text(_labels.home.empty.action),
      ),
    );
    await pumpFrames(tester);
    expect(find.byType(AddConfigStepperBody), findsOneWidget);
  });

  /// The state and the cause are read out as one node, once.
  void expectSaidOnce(WidgetTester tester, String state, String title) {
    expect(find.text(title), findsOneWidget);
    expect(
      find.semantics.byPredicate(
        (node) =>
            node.flagsCollection.isLiveRegion &&
            node.label.contains(state) &&
            node.label.contains(title),
      ),
      findsOne,
    );
    expect(find.byType(GlitchToast), findsNothing);
  }

  for (final MapEntry(key: name, value: home) in _homes.entries) {
    group(name, () {
      testWidgets('says why a connect failed until a session runs', (
        tester,
      ) async {
        final vpn = await pump(tester, home);
        await fail(tester, const VpnPermissionDenied());

        expectSaidOnce(
          tester,
          _labels.connectionInfo.state.error,
          _labels.connectFailure.permissionDenied,
        );
        expect(find.byType(CauseButton), findsNothing);

        await tester.pump(const Duration(seconds: 30));
        expect(
          find.text(_labels.connectFailure.permissionDenied),
          findsOneWidget,
        );

        vpn
          ..emit(VpnStatus.connecting)
          ..emit(VpnStatus.connected);
        await pumpFrames(tester);
        expect(find.byType(CauseTitle), findsNothing);
      });

      testWidgets('offers another server only where none is on the page', (
        tester,
      ) async {
        await pump(tester, home);
        await fail(tester, _refusedServer);

        expect(
          find.text(_labels.connectFailure.serverNotSupported),
          findsOneWidget,
        );
        if (home.lists) {
          expect(find.byType(CauseButton), findsNothing);
          return;
        }
        await tester.tap(find.text(_labels.home.action.changeServer));
        await pumpFrames(tester);
        expect(find.byType(ProviderChoiceBody), findsOneWidget);
      });

      testWidgets('leads to the VPN settings where the system has them', (
        tester,
      ) async {
        await pump(tester, home);
        await fail(tester, const ConsentClosedAtOnce());

        expect(
          find.text(_labels.connectFailure.alwaysOnElsewhere),
          findsOneWidget,
        );
        final button = find.text(_labels.vpnConsent.vpnSettings);
        if (home.mode.isTelevision) {
          expect(button, findsNothing);
          return;
        }
        await tester.tap(button);
        expect(systemSettings.settingsOpened, 1);
      });

      testWidgets('takes the step the cause names, where there is one', (
        tester,
      ) async {
        final taken = <Object?>[];
        await pump(
          tester,
          home,
          steps: {
            for (final step in ConnectStep.values)
              step: (_, failure) => taken.add((step, failure)),
          },
        );
        for (final (failure, label, step) in [
          (
            const ProxyPortInUse(10808),
            _labels.home.action.changePort,
            ConnectStep.changePort,
          ),
          (
            const RuleUnbuildable(7),
            _labels.linkWarning.open,
            ConnectStep.openRule,
          ),
        ]) {
          await fail(tester, failure);
          if (home.mode.isTelevision) {
            expect(find.byType(CauseButton), findsNothing);
            continue;
          }
          await tester.tap(find.text(label));
          await tester.pump();
          expect(taken.removeLast(), (step, failure));
        }
      });

      testWidgets('draws no button for a step nobody here can take', (
        tester,
      ) async {
        await pump(tester, home);
        await fail(tester, const ProxyPortInUse(10808));
        expect(
          find.text(_labels.connectFailure.portInUse(port: 10808)),
          findsOneWidget,
        );
        expect(find.byType(CauseButton), findsNothing);
      });

      testWidgets('waits for the network under a session', (tester) async {
        // The block is Windows', which has neither a tablet nor a television.
        final holds = home.mode != ShellMode.tablet && !home.mode.isTelevision;
        final vpn = await pump(tester, home, killSwitchHolds: holds);
        vpn.emit(VpnStatus.connected);
        await pumpFrames(tester);
        network.leave();
        vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: false));
        await pumpFrames(tester);

        expectSaidOnce(
          tester,
          _labels.home.status.waitingForNetwork,
          _labels.common.noInternet,
        );
        expect(find.byType(CauseButton), findsNothing);
        expect(
          find.text(_labels.connectionInfo.state.reconnecting),
          findsNothing,
        );
        expect(
          find.text(_labels.home.killSwitchHolds),
          holds ? findsOneWidget : findsNothing,
        );

        network.arrive();
        await pumpFrames(tester);
        expect(find.text(_labels.common.noInternet), findsNothing);
      });

      testWidgets('says that there is no network before a connect', (
        tester,
      ) async {
        network.offline = true;
        await pump(tester, home);
        expectSaidOnce(
          tester,
          _labels.home.status.notConnected,
          _labels.common.noInternet,
        );
        network.arrive();
        await pumpFrames(tester);
        expect(find.text(_labels.common.noInternet), findsNothing);
      });
    });
  }

  testWidgets('the D-pad stays on Connect as a cause comes and goes', (
    tester,
  ) async {
    await pump(tester, _homes['the television']!);
    final connect = FocusManager.instance.primaryFocus;
    await fail(tester, const TunnelSetupFailed());
    expect(FocusManager.instance.primaryFocus, connect);
    containerOf(tester).read(standingConnectFailureProvider.notifier).clear();
    await settleTv(tester);
    expect(FocusManager.instance.primaryFocus, connect);
  });

  for (final (failure, label, mode) in [
    (
      const KillSwitchBlocksProxy(),
      _labels.home.action.vpnMode,
      ConnectionMode.vpn,
    ),
    (
      const SystemProxyRefused(),
      _labels.home.action.proxyMode,
      ConnectionMode.proxy,
    ),
  ]) {
    testWidgets('«$label» chooses the mode', (tester) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final settings = _RecordedModes(db);
      await pump(tester, _homes['the window']!, settings: settings);
      await fail(tester, failure);
      await tester.tap(find.text(label));
      await tester.pump();
      expect(settings.chosen, [mode]);
    });
  }

  testWidgets('a small phone shows the cause and its button whole', (
    tester,
  ) async {
    for (final size in const [Size(360, 640), Size(320, 640)]) {
      await pump(tester, _homes['the phone']!, size: size);
      await fail(tester, _refusedServer);
      final button = tester.getRect(find.byType(CauseButton));
      expect(button.bottom, lessThan(size.height));
      expect(
        find.text(_labels.home.action.changeServer).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
