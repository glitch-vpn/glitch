// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/connect_look.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/vpn/service_resume.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/pump_screen.dart';
import '../../support/tablet_harness.dart';
import '../../support/tv_harness.dart';

// Every Home says the link is lost while the core calls it down (K9,
// «Reconnecting»): the status word, Connect's connecting look, and a press that
// disconnects. Home with Play is held in `play_home_test.dart`.

final _labels = AppLocale.en.translations;

ConnectLookState _lookState({required bool reconnecting}) => ConnectLookState(
  phase: ConnectionPhase.connected,
  reconnecting: reconnecting,
  layout: const ConnectLookLayout(art: Size.zero, verticalPadding: 0),
);

void main() {
  setUpAll(loadAppFonts);

  test('a look draws connecting while the link is lost under a session', () {
    expect(
      _lookState(reconnecting: true).drawnPhase,
      ConnectionPhase.connecting,
    );
    expect(
      _lookState(reconnecting: false).drawnPhase,
      ConnectionPhase.connected,
    );
  });

  void expectReconnecting(WidgetTester tester) {
    expect(find.text(_labels.connectionInfo.state.reconnecting), findsWidgets);
    expect(find.text(_labels.connectionInfo.state.connected), findsNothing);
    expect(
      tester.widget<ConnectButton>(find.byType(ConnectButton)).reconnecting,
      isTrue,
    );
  }

  Future<void> expectPressDisconnects(
    WidgetTester tester,
    FakeVpnService service,
  ) async {
    await tester.tap(find.byType(ConnectButton));
    await tester.pump();
    expect(service.disconnects, 1);
  }

  for (final mode in [ShellMode.desktopSimple, ShellMode.desktopAdvanced]) {
    for (final blocked in [false, true]) {
      testWidgets(
        '$mode while Windows restores the VPN, kill switch $blocked',
        (tester) async {
          await pumpHomeOver(
            tester,
            phase: ConnectionPhase.connecting,
            root: const HomeShell(animate: false),
            mode: mode,
            extraOverrides: [
              serviceResumeProvider.overrideWithBuild(
                (ref, _) => ServiceResumeState.waiting,
              ),
              windowsKillSwitchProvider.overrideWithBuild(
                (ref, _) => WindowsKillSwitchState(on: blocked, reported: true),
              ),
            ],
          );
          expect(
            find.text(blocked ? 'Reconnecting' : 'VPN is off, connecting'),
            findsOneWidget,
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.windows),
      );
    }
  }

  for (final shell
      in {
        'mobile': ShellMode.mobile,
        'simple': ShellMode.desktopSimple,
        'advanced': ShellMode.desktopAdvanced,
      }.entries) {
    testWidgets(
      '${shell.key} Home reads Reconnecting and a press disconnects',
      (tester) async {
        final service = await pumpHomeOver(
          tester,
          connected: true,
          linkLost: true,
          liveServerId: 11,
          root: const HomeShell(animate: false),
          mode: shell.value,
        );

        expectReconnecting(tester);
        await expectPressDisconnects(tester, service);
      },
    );
  }

  testWidgets('the television\'s lead reads Reconnecting and OK disconnects', (
    tester,
  ) async {
    final service = await pumpHomeOver(
      tester,
      connected: true,
      linkLost: true,
      liveServerId: 11,
    );

    expectReconnecting(tester);
    await expectPressDisconnects(tester, service);
  });

  testWidgets('the tablet\'s lead reads Reconnecting and a tap disconnects', (
    tester,
  ) async {
    final service = await pumpTabletHome(
      tester,
      connected: true,
      linkLost: true,
      liveServerId: 11,
    );

    expectReconnecting(tester);
    await expectPressDisconnects(tester, service);
  });

  testWidgets('a connected session with its link up reads Connected', (
    tester,
  ) async {
    await pumpTabletHome(tester, connected: true, liveServerId: 11);

    expect(find.text(_labels.connectionInfo.state.reconnecting), findsNothing);
    expect(
      tester.widget<ConnectButton>(find.byType(ConnectButton)).reconnecting,
      isFalse,
    );
  });
}
