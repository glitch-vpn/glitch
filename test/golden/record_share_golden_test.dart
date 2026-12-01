// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_info_page.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../support/copy_button.dart';
import '../support/fake_vpn_service.dart';
import '../support/inspector_host.dart';
import '../support/pump_screen.dart';

/// K31 over the Info page: IP4 and IP5 (the drawer over Logs and over the
/// Routing Inspector, names shown and hidden) and IM6 and IM7 (the sheet over
/// the phone's Logs screen). The page behind is the one the other Info goldens
/// draw; this suite is about the container.
void main() {
  setUpAll(loadAppFonts);

  VpnLog line(int second, VpnLogLevel level, String text) => VpnLog(
    at: DateTime.utc(2026, 11, 11, 12, 47, 4 + second),
    level: level,
    component: 'mihomo',
    message: text,
  );

  final lines = [
    line(
      0,
      VpnLogLevel.info,
      '[TCP] 192.0.2.44:51234(chrome.exe) --> www.example.com:443 match '
      'ProcessName(chrome.exe) using proxy',
    ),
    line(
      1,
      VpnLogLevel.info,
      '[UDP] 192.0.2.44:51235(com.android.chrome) --> a.example.com:443 '
      'match PackageName(com.android.chrome) using DIRECT',
    ),
    line(
      2,
      VpnLogLevel.warn,
      '[TCP] dial vpn (match ProcessName/chrome.exe) 192.0.2.44:51236'
      '(chrome.exe) --> b.example.com:443 error: i/o timeout',
    ),
    line(3, VpnLogLevel.error, 'dial tcp 203.0.113.10:443: i/o timeout'),
  ];

  const info = ConnectionInfo(
    phase: ConnectionPhase.disconnected,
    node: null,
    stats: null,
    ipv4: AddressUnavailable(AddressPhrase.pending),
    ipv6: AddressUnavailable(AddressPhrase.pending),
  );

  Future<void> openShare(
    WidgetTester tester, {
    required ShellMode mode,
    required ThemeVariant variant,
    required bool inspector,
    required bool hideAppNames,
  }) async {
    final vpn = FakeVpnService()..loggedLines.addAll(lines);
    await pumpScreen(
      tester,
      const Material(
        type: MaterialType.transparency,
        child: ConnectionInfoPage(),
      ),
      mode: mode,
      size: mode == ShellMode.mobile ? null : const Size(1124, 690),
      variant: variant,
      overrides: [
        ...inspectorOverrides(vpn),
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(info),
      ],
      settle: false,
      // The tabs and the container are widget state, which a tap drives.
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (inspector) {
      await tester.tap(find.text('Routing Inspector'));
      await pumpFrames(tester);
      await startInspectorRecording(tester);
      vpn.emitConnection(
        connectionEvent(
          millisecond: 448,
          host: 'www.example.com',
          rule: 'ProcessName(chrome.exe)',
        ),
      );
      vpn.emitConnection(
        connectionEvent(
          millisecond: 733,
          network: 'udp',
          host: 'a.example.com',
          outbound: 'direct',
          rule: 'PackageName(com.android.chrome)',
        ),
      );
      await pumpFrames(tester);
    } else if (!mode.isDesktopScope) {
      await tester.tap(find.text('Logs'));
      await pumpFrames(tester);
    }
    await tester.tap(findIconButton('Share'));
    await pumpFrames(tester);
    if (hideAppNames) {
      await tester.tap(find.text('Hide app names'));
      await pumpFrames(tester);
    }
    await precacheVisibleImages(tester, settle: false);
    await tester.pump(const Duration(milliseconds: 300));
  }

  final states = {'visible': false, 'hidden': true};

  for (final variant in goldenVariants.entries) {
    for (final state in states.entries) {
      // Design golden: IP4 goldens/share_logs_advanced_visible
      testWidgets('share logs advanced ${state.key} ${variant.key}', (
        tester,
      ) async {
        await openShare(
          tester,
          mode: ShellMode.desktopAdvanced,
          variant: variant.value,
          inspector: false,
          hideAppNames: state.value,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/share_logs_advanced_${state.key}_${variant.key}.png',
          ),
        );
      });

      // Design golden: IP5 goldens/share_inspector_advanced_hidden
      testWidgets('share inspector advanced ${state.key} ${variant.key}', (
        tester,
      ) async {
        await openShare(
          tester,
          mode: ShellMode.desktopAdvanced,
          variant: variant.value,
          inspector: true,
          hideAppNames: state.value,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/share_inspector_advanced_${state.key}_${variant.key}.png',
          ),
        );
      });

      // Design golden: IM6 goldens/share_logs_mobile_visible
      // Design golden: IM7 goldens/share_logs_mobile_hidden
      testWidgets('share logs mobile ${state.key} ${variant.key}', (
        tester,
      ) async {
        await openShare(
          tester,
          mode: ShellMode.mobile,
          variant: variant.value,
          inspector: false,
          hideAppNames: state.value,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/share_logs_mobile_${state.key}_${variant.key}.png',
          ),
        );
      });
    }
  }
}
