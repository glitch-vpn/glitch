// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/format/deadline.dart';
import 'package:glitch_vpn/core/format/subscription_usage.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/subscription_status_bar.dart';
import 'package:glitch_vpn/core/ui/traffic_bar.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;
const _gb = 1024 * 1024 * 1024;

Future<void> _pump(
  WidgetTester tester,
  SubscriptionStatus status, {
  ShellMode mode = ShellMode.mobile,
  String? sessionDuration,
  VoidCallback? onToggleDetails,
}) => pumpScreen(
  tester,
  Align(
    alignment: Alignment.bottomCenter,
    child: SubscriptionStatusBar(
      mode: mode,
      status: status,
      sessionDuration: sessionDuration,
      onToggleDetails: onToggleDetails,
    ),
  ),
  mode: mode,
);

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

GlitchColors _colors(WidgetTester tester) =>
    tester.element(find.byType(SubscriptionStatusBar)).tokens.colors;

void main() {
  setUpAll(loadAppFonts);

  group('the phone line', () {
    testWidgets('draws the traffic and the refill in muted text while calm', (
      tester,
    ) async {
      await _pump(
        tester,
        const SubscriptionStatus(
          providerName: 'Glitch VPN',
          usage: SubscriptionUsage(used: 36 * _gb ~/ 5, total: 20 * _gb),
          deadline: DeadlineOnDate(
            dateLabel: '12.08',
            kind: DeadlineKind.refill,
            tone: DeadlineTone.calm,
          ),
        ),
      );

      expect(find.text('7.2 GB / 20 GB'), findsOneWidget);
      expect(find.text('refill 12.08'), findsOneWidget);
      expect(find.byType(TrafficBar), findsOneWidget);
      expect(_colorOf(tester, '7.2 GB / 20 GB'), _colors(tester).mutedFg);
      expect(find.text('Glitch VPN'), findsNothing);
    });

    testWidgets('turns gold at 70 percent and danger once spent', (
      tester,
    ) async {
      await _pump(
        tester,
        const SubscriptionStatus(
          providerName: 'Glitch VPN',
          usage: SubscriptionUsage(used: 16 * _gb, total: 20 * _gb),
          deadline: DeadlineInDays(days: 5, tone: DeadlineTone.warning),
        ),
      );
      expect(_colorOf(tester, '16 GB / 20 GB'), _colors(tester).accentYellow);
      expect(
        _colorOf(tester, 'expires in 5 days'),
        _colors(tester).accentYellow,
      );

      await _pump(
        tester,
        const SubscriptionStatus(
          providerName: 'Glitch VPN',
          usage: SubscriptionUsage(used: 20 * _gb, total: 20 * _gb),
          deadline: DeadlineInDays(days: 3, tone: DeadlineTone.danger),
        ),
      );
      expect(_colorOf(tester, '20 GB / 20 GB'), _colors(tester).danger);
      expect(_colorOf(tester, 'expires in 3 days'), _colors(tester).danger);
    });

    testWidgets('has no bar for an unlimited plan, only its end', (
      tester,
    ) async {
      await _pump(
        tester,
        const SubscriptionStatus(
          providerName: 'Glitch VPN',
          usage: SubscriptionUsage(used: 0),
          deadline: DeadlineOnDate(
            dateLabel: '24.08',
            kind: DeadlineKind.expiry,
            tone: DeadlineTone.calm,
          ),
        ),
      );

      expect(find.byType(TrafficBar), findsNothing);
      expect(find.text('expires on 24.08'), findsOneWidget);
    });

    testWidgets('says payment is required in place of the figures', (
      tester,
    ) async {
      await _pump(
        tester,
        SubscriptionStatus(
          providerName: 'Glitch VPN',
          usage: const SubscriptionUsage(used: 5 * _gb, total: 20 * _gb),
          stateLine: _labels.subscription.paymentRequired,
        ),
      );

      expect(find.text(_labels.subscription.paymentRequired), findsOneWidget);
      expect(find.byType(TrafficBar), findsNothing);
      expect(
        _colorOf(tester, _labels.subscription.paymentRequired),
        _colors(tester).danger,
      );
    });
  });

  group('the desktop bar', () {
    testWidgets('leads with the session and the provider, ends in Details', (
      tester,
    ) async {
      var toggles = 0;
      await _pump(
        tester,
        SubscriptionStatus(
          providerName: 'Glitch VPN',
          usage: const SubscriptionUsage(used: 20 * _gb, total: 20 * _gb),
          deadline: DeadlineOnDate(
            dateLabel: '12.08.2026 22:30',
            kind: DeadlineKind.refill,
            tone: DeadlineTone.warning,
          ),
        ),
        mode: ShellMode.desktopSimple,
        sessionDuration: '23m 58s',
        onToggleDetails: () => toggles++,
      );

      expect(find.text('23m 58s'), findsOneWidget);
      expect(_colorOf(tester, '23m 58s'), _colors(tester).accentGreen);
      expect(find.text('Glitch VPN'), findsOneWidget);
      expect(find.text('resets on: 12.08.2026 22:30'), findsOneWidget);
      expect(
        tester.getSize(find.byType(SubscriptionStatusBar)).height,
        SubscriptionStatusBar.height,
      );

      await tester.tap(find.text(_labels.serverSelection.details));
      expect(toggles, 1);
    });

    testWidgets('starts at the provider while no session runs', (tester) async {
      await _pump(
        tester,
        const SubscriptionStatus(
          providerName: 'Glitch VPN',
          usage: SubscriptionUsage(used: 0),
        ),
        mode: ShellMode.desktopSimple,
      );

      expect(find.text('Glitch VPN'), findsOneWidget);
      expect(find.text('23m 58s'), findsNothing);
    });

    testWidgets('says payment is required in place of the figures', (
      tester,
    ) async {
      await _pump(
        tester,
        SubscriptionStatus(
          providerName: 'Glitch VPN',
          usage: const SubscriptionUsage(used: 0),
          stateLine: _labels.subscription.paymentRequired,
        ),
        mode: ShellMode.desktopSimple,
      );

      expect(find.text(_labels.subscription.paymentRequired), findsOneWidget);
      expect(find.byType(TrafficBar), findsNothing);
    });
  });
}
