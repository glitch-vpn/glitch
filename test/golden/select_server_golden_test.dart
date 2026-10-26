// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/connect_action_button.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/format/deadline.dart';
import 'package:glitch_vpn/core/format/subscription_usage.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/connection_status.dart';
import 'package:glitch_vpn/core/ui/select_server_button.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn/core/ui/subscription_status_bar.dart';

import '../support/pump_screen.dart';

// F5's select-server button and K4's status bar as the home draws them (SS1,
// SM1), then each alone in the states the bar has. Advanced draws neither: its
// table is the picker and its footer lists the subscriptions.

/// Advanced draws neither the button nor the bar.
final _shells = [
  for (final shell in goldenShells.entries)
    if (shell.value != ShellMode.desktopAdvanced) shell.key,
];

const _buttonFrame = Size(420, 300);

SubscriptionStatus _refillStatus(ShellMode mode) => SubscriptionStatus(
  providerName: 'Glitch VPN',
  usage: const SubscriptionUsage(used: 21474836480, total: 21474836480),
  deadline: DeadlineOnDate(
    dateLabel: mode.isDesktop ? '12.08.2026 22:30' : '12.08',
    kind: DeadlineKind.refill,
    tone: DeadlineTone.warning,
  ),
);

/// The home as SS1 and SM1 compose it, from the shell and the real pieces: the
/// mascot is seeded and still, since the home's own draws a fresh glitch on each
/// run. The desktop's bar is the shell's; the phone's sits under the button.
Widget _home(ShellMode mode) {
  final desktop = mode.isDesktop;
  final button = SelectServerButton(
    mode: mode,
    title: 'Amsterdam 1',
    countryCode: 'nl',
    provider: 'Glitch VPN',
    pingMilliseconds: 1200,
    onPressed: () {},
  );

  return GlitchShell(
    selected: ShellDestination.home,
    onSelected: (_) {},
    onToggleTheme: () {},
    onMinimize: desktop ? () {} : null,
    onClose: desktop ? () {} : null,
    connectAction: ConnectAction.connect,
    statusBar:
        desktop
            ? SubscriptionStatusBar(mode: mode, status: _refillStatus(mode))
            : null,
    statusBarHeight: SubscriptionStatusBar.height,
    body: Builder(
      builder:
          (context) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 24,
              children: [
                ConnectButton(
                  phase: ConnectionPhase.disconnected,
                  label: 'CONNECT',
                  mascotSeed: 11,
                  animate: false,
                ),
                ConnectionStatus(
                  mode: mode,
                  status: context.t.home.status.notConnected,
                ),
                Column(
                  spacing: 8,
                  children: [
                    SizedBox(width: SelectServerButton.maxWidth, child: button),
                    if (!desktop)
                      SubscriptionStatusBar(
                        mode: mode,
                        status: _refillStatus(mode),
                      ),
                  ],
                ),
              ],
            ),
          ),
    ),
  );
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell in _shells) {
      testWidgets('home $shell ${variant.key}', (tester) async {
        final mode = goldenShells[shell]!;
        await pumpScreen(
          tester,
          _home(mode),
          mode: mode,
          variant: variant.value,
        );
        await precacheVisibleImages(tester, settle: true);

        await expectLater(
          find.byType(GlitchShell),
          matchesGoldenFile(
            'goldens/home_select_server_${shell}_${variant.key}.png',
          ),
        );
      });
    }
  }

  // The button in the two forms and its three subjects: a server, a server Auto
  // chose, and no server chosen.
  for (final variant in goldenVariants.entries) {
    for (final shell in _shells) {
      testWidgets('button $shell ${variant.key}', (tester) async {
        final mode = goldenShells[shell]!;
        await pumpScreen(
          tester,
          framed(
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 16,
                children: [
                  SelectServerButton(
                    mode: mode,
                    title: 'Amsterdam 1',
                    countryCode: 'nl',
                    provider: 'Glitch VPN',
                    pingMilliseconds: 1200,
                    onPressed: () {},
                  ),
                  SelectServerButton(
                    mode: mode,
                    title: 'Amsterdam 1',
                    countryCode: 'nl',
                    provider: 'Mug VPN',
                    autoPicked: true,
                    pingMilliseconds: 87,
                    onPressed: () {},
                  ),
                  SelectServerButton(
                    mode: mode,
                    title: 'Server not selected',
                    showsPing: false,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
          mode: mode,
          size: _buttonFrame,
          variant: variant.value,
        );
        await precacheVisibleImages(tester, settle: true);

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/select_server_button_${shell}_${variant.key}.png',
          ),
        );
      });
    }
  }

  // Calm, running low, spent, an unlimited plan about to end, and payment
  // required: the bar's rungs, each as its shell draws it.
  final states = <SubscriptionStatus>[
    const SubscriptionStatus(
      providerName: 'Glitch VPN',
      usage: SubscriptionUsage(used: 7730941133, total: 21474836480),
      deadline: DeadlineOnDate(
        dateLabel: '24.08',
        kind: DeadlineKind.expiry,
        tone: DeadlineTone.calm,
      ),
    ),
    const SubscriptionStatus(
      providerName: 'Glitch VPN',
      usage: SubscriptionUsage(used: 17179869184, total: 21474836480),
      deadline: DeadlineInDays(days: 5, tone: DeadlineTone.warning),
    ),
    const SubscriptionStatus(
      providerName: 'Glitch VPN',
      usage: SubscriptionUsage(used: 21474836480, total: 21474836480),
      deadline: DeadlineOnDate(
        dateLabel: '12.08',
        kind: DeadlineKind.refill,
        tone: DeadlineTone.warning,
      ),
    ),
    const SubscriptionStatus(
      providerName: 'Glitch VPN',
      usage: SubscriptionUsage(used: 0),
      deadline: DeadlineInDays(days: 2, tone: DeadlineTone.danger),
    ),
    const SubscriptionStatus(
      providerName: 'Glitch VPN',
      usage: SubscriptionUsage(used: 0),
      stateLine: 'Payment required. Contact the provider',
    ),
  ];

  for (final variant in goldenVariants.entries) {
    for (final shell in _shells) {
      testWidgets('status bar $shell ${variant.key}', (tester) async {
        final mode = goldenShells[shell]!;
        await pumpScreen(
          tester,
          framed(
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                for (final status in states)
                  SubscriptionStatusBar(
                    mode: mode,
                    status: status,
                    sessionDuration:
                        mode == ShellMode.desktopSimple ? '23m 58s' : null,
                  ),
              ],
            ),
          ),
          mode: mode,
          size: Size(mode.frame.width, 360),
          variant: variant.value,
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/status_bar_${shell}_${variant.key}.png'),
        );
      });
    }
  }
}
