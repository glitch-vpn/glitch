// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/format/subscription_usage.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/connect_looks/mascot_look.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/features/home/presentation/phone_home_layout.dart';

import '../support/pump_screen.dart';

// F5's select-server button and K4's status bar as the home draws them (SS1,
// SM1, SM2, SM6, SM7), then each alone in the states the bar has. Advanced draws neither: its
// table is the picker and its footer lists the subscriptions.

/// Advanced draws neither the button nor the bar.
final _shells = [
  for (final shell in goldenShells.entries)
    if (shell.value != ShellMode.desktopAdvanced) shell.key,
];

const _buttonFrame = Size(420, 300);

SubscriptionStatus _refillStatus(ShellMode mode) => SubscriptionStatus(
  providerName: 'Example VPN',
  usage: const SubscriptionUsage(used: 21474836480, total: 21474836480),
  deadline: DeadlineOnDate(
    dateLabel: mode.isDesktopScope ? '12.08.2026 22:30' : '12.08',
    kind: DeadlineKind.refill,
    tone: DeadlineTone.warning,
  ),
);

/// The home as SS1 and SM1 compose it, from the shell and the real pieces: the
/// mascot is seeded and still, since the home's own draws a fresh glitch on each
/// run. The desktop's bar is the shell's; the phone's sits under the button, in
/// the column the phone home hangs from the bottom of the body. [subscription]
/// false is a server of the user's own (SM6, SM7): no bar, nothing reserved.
Widget _home(
  ShellMode mode, {
  bool connected = false,
  bool subscription = true,
}) {
  final desktopScope = mode.isDesktopScope;
  final button = SelectServerButton(
    mode: mode,
    title: 'Amsterdam 1',
    countryCode: subscription ? 'nl' : null,
    provider: subscription ? 'Example VPN' : 'My own servers',
    pingMilliseconds: connected ? 87 : 1200,
    onPressed: () {},
  );
  final bar = SubscriptionStatusBar(mode: mode, status: _refillStatus(mode));

  return GlitchShell(
    selected: ShellDestination.home,
    onSelected: (_) {},
    onToggleTheme: () {},
    onMinimize: desktopScope ? () {} : null,
    onClose: desktopScope ? () {} : null,
    statusBar: desktopScope ? bar : null,
    statusBarHeight: SubscriptionStatusBar.height,
    body: Builder(
      builder: (context) {
        final hero = Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 24,
          children: [
            ConnectButton(
              phase:
                  connected
                      ? ConnectionPhase.connected
                      : ConnectionPhase.disconnected,
              look: const MascotLook(),
              slotWidth: MascotLook.defaultWidth,
              seed: 11,
              animate: false,
            ),
            ConnectionStatus(
              mode: mode,
              status:
                  connected
                      ? context.t.connectionInfo.state.connected
                      : context.t.home.status.notConnected,
              location: connected ? 'Amsterdam 1' : null,
              session:
                  connected
                      ? const SessionFigures(
                        duration: '00:23:58',
                        downloaded: '4.2 MB',
                        uploaded: '429.1 KB',
                      )
                      : null,
            ),
          ],
        );

        if (!desktopScope) {
          return PhoneHomeLayout(
            hero: (_) => hero,
            selectButton: button,
            statusBar: subscription ? bar : null,
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 24,
            children: [
              hero,
              SizedBox(width: SelectServerButton.maxWidth, child: button),
            ],
          ),
        );
      },
    ),
  );
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell in _shells) {
      // Design golden: SS1 goldens/home_select_server_simple
      // Design golden: SM1 goldens/home_select_server_mobile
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

  // The phone's four homes: connected or not, with a subscription's bar or a
  // server of the user's own. SM1, the idle one with a bar, is drawn above.
  for (final variant in goldenVariants.entries) {
    for (final connected in [false, true]) {
      for (final subscription in [false, true]) {
        // Design golden: SM2 goldens/home_select_server_mobile_connected_subscription
        // Design golden: SM6 goldens/home_select_server_mobile_idle_own
        // Design golden: SM7 goldens/home_select_server_mobile_connected_own
        if (!connected && subscription) continue;
        final state =
            '${connected ? 'connected' : 'idle'}'
            '_${subscription ? 'subscription' : 'own'}';
        testWidgets(
          'home mobile ${state.replaceAll('_', ' ')} ${variant.key}',
          (tester) async {
            await pumpScreen(
              tester,
              _home(
                ShellMode.mobile,
                connected: connected,
                subscription: subscription,
              ),
              mode: ShellMode.mobile,
              variant: variant.value,
            );
            await precacheVisibleImages(tester, settle: true);

            await expectLater(
              find.byType(GlitchShell),
              matchesGoldenFile(
                'goldens/home_select_server_mobile_${state}_${variant.key}.png',
              ),
            );
          },
        );
      }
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
                    title: 'Rotterdam 1',
                    countryCode: 'nl',
                    provider: 'Example VPN',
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
      providerName: 'Example VPN',
      usage: SubscriptionUsage(used: 7730941133, total: 21474836480),
      deadline: DeadlineOnDate(
        dateLabel: '24.08.2026',
        kind: DeadlineKind.expiry,
        tone: DeadlineTone.calm,
      ),
    ),
    const SubscriptionStatus(
      providerName: 'Example VPN',
      usage: SubscriptionUsage(used: 17179869184, total: 21474836480),
      deadline: DeadlineCountdown(
        unit: CountdownUnit.days,
        count: 5,
        tone: DeadlineTone.warning,
      ),
    ),
    const SubscriptionStatus(
      providerName: 'Example VPN',
      usage: SubscriptionUsage(used: 21474836480, total: 21474836480),
      deadline: DeadlineOnDate(
        dateLabel: '12.08',
        kind: DeadlineKind.refill,
        tone: DeadlineTone.warning,
      ),
    ),
    const SubscriptionStatus(
      providerName: 'Example VPN',
      usage: SubscriptionUsage(used: 0),
      deadline: DeadlineCountdown(
        unit: CountdownUnit.days,
        count: 2,
        tone: DeadlineTone.danger,
      ),
    ),
    const SubscriptionStatus(
      providerName: 'Example VPN',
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
