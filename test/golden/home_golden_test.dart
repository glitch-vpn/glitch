// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/mascot_look.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/core/ui/connection_status.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/pump_screen.dart';

void _noop() {}

void main() {
  setUpAll(loadAppFonts);

  for (final phase in ConnectionPhase.values) {
    testWidgets('connect button ${phase.name}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Center(
            child: ConnectButton(
              phase: phase,
              look: MascotLook(
                label:
                    phase == ConnectionPhase.connected
                        ? 'DISCONNECT'
                        : 'CONNECT',
              ),
              slotWidth: MascotLook.defaultWidth,
              seed: 11,
              animate: false,
            ),
          ),
        ),
        size: const Size(393, 400),
        settle:
            phase != ConnectionPhase.connecting &&
            phase != ConnectionPhase.disconnecting,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/connect_${phase.name}.png'),
      );
    });
  }

  // K9 `collecting`, SM9 and its desktop twin: the mascot at rest, dimmed, and
  // «Collecting information» under it with its three dots, standing still because
  // the tickers are muted. The name and traffic lines keep their place, empty.
  for (final shell
      in {
        'mobile': ShellMode.mobile,
        'simple': ShellMode.desktopSimple,
      }.entries) {
    for (final variant in goldenVariants.entries) {
      testWidgets('home start ${shell.key} ${variant.key}', (tester) async {
        await pumpScreen(
          tester,
          framed(
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  const ConnectButton(
                    phase: ConnectionPhase.disconnected,
                    look: MascotLook(label: 'CONNECT'),
                    slotWidth: MascotLook.defaultWidth,
                    dimmed: true,
                    seed: 11,
                    animate: false,
                  ),
                  ConnectionStatus(
                    mode: shell.value,
                    status: AppLocale.en.translations.home.status.collecting,
                    collecting: true,
                  ),
                ],
              ),
            ),
          ),
          mode: shell.value,
          size: const Size(393, 500),
          variant: variant.value,
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/home_start_${shell.key}_${variant.key}.png',
          ),
        );
      });
    }
  }

  testWidgets('balancer strategy menu marks its choice with a check', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      framed(
        Align(
          alignment: Alignment.topRight,
          child: GlitchOptionsMenu(
            size: 32,
            items: [
              GlitchMenuItem(label: 'Default', onSelected: () {}),
              GlitchMenuItem(
                label: 'Leastping',
                checked: true,
                onSelected: () {},
              ),
              GlitchMenuItem(label: 'Random', onSelected: () {}),
              GlitchMenuItem(label: 'Round robin', onSelected: () {}),
            ],
          ),
        ),
      ),
      // The tap starts an ink ripple; with tickers muted it freezes at whatever
      // phase the frame caught, which is not reproducible.
      tickersEnabled: true,
    );

    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    // The trigger's glyph and the current choice's check.
    expect(find.byType(Icon), findsNWidgets(2));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/balancer_menu_open.png'),
    );
  });

  for (final variant in goldenVariants.entries) {
    testWidgets('toast ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                GlitchToast(
                  type: GlitchToastType.success,
                  title: 'Configuration added',
                  message: 'Amsterdam 1 added',
                ),
                SizedBox(height: 16),
                GlitchToast(
                  type: GlitchToastType.warning,
                  title: 'Server not selected',
                  progress: 0.6,
                ),
                SizedBox(height: 16),
                GlitchToast(
                  type: GlitchToastType.error,
                  message: 'Servers are managed by "Glitch VPN"',
                  progress: 0.2,
                ),
                SizedBox(height: 16),
                GlitchToast(
                  type: GlitchToastType.warning,
                  title: 'Deleting server',
                  message: 'Server deleted',
                  progress: 0.8,
                  actionLabel: 'Undo',
                  onAction: _noop,
                ),
                SizedBox(height: 16),
                GlitchToast(
                  type: GlitchToastType.error,
                  message:
                      'No engine carries every protocol of this group. '
                      'Xray-Core cannot run hysteria2 or tuic servers, and '
                      'Mihomo cannot run xhttp, so pick one engine that can '
                      'carry the servers the group holds, or remove the '
                      'servers it cannot, and connect again to apply it.',
                  progress: 0.5,
                  actionLabel: 'Retry',
                  onAction: _noop,
                ),
              ],
            ),
          ),
        ),
        size: const Size(393, 720),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/toast_${variant.key}.png'),
      );
    });
  }
}
