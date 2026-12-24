// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/cause_notice.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart' show HomeStyle;
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_device_network.dart';
import '../../support/fake_system_kill_switch.dart';
import '../../support/fake_vpn_service.dart';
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

void main() {
  setUpAll(loadAppFonts);

  late FakeDeviceNetwork network;
  late FakeSystemKillSwitch systemSettings;
  setUp(() {
    network = FakeDeviceNetwork();
    systemSettings = FakeSystemKillSwitch(null);
  });

  Future<FakeVpnService> pump(WidgetTester tester, _Home home) {
    final overrides = [
      systemKillSwitchProvider.overrideWithValue(systemSettings),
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

      testWidgets('waits for the network under a session', (tester) async {
        final vpn = await pump(tester, home);
        vpn.emit(VpnStatus.connected);
        await pumpFrames(tester);
        network.leave();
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
      });
    });
  }
}
