// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/format/subscription_usage.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/core/ui/traffic_bar.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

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
          providerName: 'Example VPN',
          usage: SubscriptionUsage(used: 36 * gb ~/ 5, total: 20 * gb),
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
      expect(find.text('Example VPN'), findsNothing);
    });

    testWidgets('turns gold at 70 percent and danger once spent', (
      tester,
    ) async {
      await _pump(
        tester,
        const SubscriptionStatus(
          providerName: 'Example VPN',
          usage: SubscriptionUsage(used: 16 * gb, total: 20 * gb),
          deadline: DeadlineCountdown(
            unit: CountdownUnit.days,
            count: 5,
            tone: DeadlineTone.warning,
          ),
        ),
      );
      expect(_colorOf(tester, '16 GB / 20 GB'), _colors(tester).warningFg);
      expect(
        _colorOf(tester, _labels.subscription.expiresIn.days(n: 5)),
        _colors(tester).warningFg,
      );

      await _pump(
        tester,
        const SubscriptionStatus(
          providerName: 'Example VPN',
          usage: SubscriptionUsage(used: 20 * gb, total: 20 * gb),
          deadline: DeadlineCountdown(
            unit: CountdownUnit.days,
            count: 3,
            tone: DeadlineTone.danger,
          ),
        ),
      );
      expect(_colorOf(tester, '20 GB / 20 GB'), _colors(tester).dangerFg);
      expect(
        _colorOf(tester, _labels.subscription.expiresIn.days(n: 3)),
        _colors(tester).dangerFg,
      );
    });

    testWidgets('has no bar for an unlimited plan, only its end', (
      tester,
    ) async {
      await _pump(
        tester,
        const SubscriptionStatus(
          providerName: 'Example VPN',
          usage: SubscriptionUsage(used: 0),
          deadline: DeadlineOnDate(
            dateLabel: '24.08.2026',
            kind: DeadlineKind.expiry,
            tone: DeadlineTone.calm,
          ),
        ),
      );

      expect(find.byType(TrafficBar), findsNothing);
      expect(find.text('Expires: 24.08.2026'), findsOneWidget);
    });

    testWidgets('says payment is required in place of the figures', (
      tester,
    ) async {
      await _pump(
        tester,
        SubscriptionStatus(
          providerName: 'Example VPN',
          usage: const SubscriptionUsage(used: 5 * gb, total: 20 * gb),
          stateLine: _labels.subscription.paymentRequired,
        ),
      );

      expect(find.text(_labels.subscription.paymentRequired), findsOneWidget);
      expect(find.byType(TrafficBar), findsNothing);
      expect(
        _colorOf(tester, _labels.subscription.paymentRequired),
        _colors(tester).dangerFg,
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
          providerName: 'Example VPN',
          usage: const SubscriptionUsage(used: 20 * gb, total: 20 * gb),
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
      expect(_colorOf(tester, '23m 58s'), _colors(tester).accentGreenFg);
      expect(find.text('Example VPN'), findsOneWidget);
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
          providerName: 'Example VPN',
          usage: SubscriptionUsage(used: 0),
        ),
        mode: ShellMode.desktopSimple,
      );

      expect(find.text('Example VPN'), findsOneWidget);
      expect(find.text('23m 58s'), findsNothing);
    });

    testWidgets('says payment is required in place of the figures', (
      tester,
    ) async {
      await _pump(
        tester,
        SubscriptionStatus(
          providerName: 'Example VPN',
          usage: const SubscriptionUsage(used: 0),
          stateLine: _labels.subscription.paymentRequired,
        ),
        mode: ShellMode.desktopSimple,
      );

      expect(find.text(_labels.subscription.paymentRequired), findsOneWidget);
      expect(find.byType(TrafficBar), findsNothing);
    });
  });

  group('the Details panel', () {
    Future<void> pumpDetails(
      WidgetTester tester, {
      VoidCallback? onCopyIpv4,
      VoidCallback? onCopyIpv6,
    }) => pumpScreen(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: SubscriptionStatusDetails(
          ipv4: '203.0.113.7',
          ipv6: '2001:db8::1',
          downloaded: '4.2 MB',
          uploaded: '429.1 KB',
          onCopyIpv4: onCopyIpv4,
          onCopyIpv6: onCopyIpv6,
        ),
      ),
      mode: ShellMode.desktopSimple,
    );

    testWidgets('widens the protocol column to hold the certificate mark', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const Align(
          alignment: Alignment.bottomCenter,
          child: SubscriptionStatusDetails(
            ipv4: '203.0.113.7',
            ipv6: '2001:db8:381:76cb::',
            downloaded: '4.2 MB',
            uploaded: '429.1 KB',
            protocol: ServerProtocol.hysteria2,
            rawLink: 'hysteria2://p@h:443?insecure=1',
          ),
        ),
        mode: ShellMode.desktopSimple,
        locale: AppLocale.ru,
      );

      for (final text in ['hysteria2', 'TLS без проверки']) {
        expect(
          tester
              .renderObject<RenderParagraph>(
                find.text(text, findRichText: true),
              )
              .didExceedMaxLines,
          isFalse,
          reason: text,
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('gives each address a copy control', (tester) async {
      final copied = <String>[];
      await pumpDetails(
        tester,
        onCopyIpv4: () => copied.add('v4'),
        onCopyIpv6: () => copied.add('v6'),
      );

      expect(find.byType(GlitchButton), findsNWidgets(2));
      expect(
        find.bySemanticsLabel(_labels.accessibility.copy),
        findsNWidgets(2),
      );

      await tester.tap(find.byType(GlitchButton).first);
      await tester.pump();
      await tester.tap(find.byType(GlitchButton).last);
      await tester.pump();

      expect(copied, ['v4', 'v6']);
    });

    testWidgets('confirms a copy on the control itself, with no toast', (
      tester,
    ) async {
      await pumpDetails(tester, onCopyIpv4: () {}, onCopyIpv6: () {});
      const icons = AppIcons();

      await tester.tap(find.byType(GlitchButton).first);
      await tester.pump();

      expect(find.byIcon(icons.check), findsOneWidget);
      expect(find.byType(GlitchToast), findsNothing);

      await tester.pump(GlitchButton.copiedDuration);
      await tester.pumpAndSettle();
      expect(find.byIcon(icons.check), findsNothing);
    });

    testWidgets('disables the control of an address not reported yet', (
      tester,
    ) async {
      await pumpDetails(tester, onCopyIpv4: () {});

      final controls = tester.widgetList<GlitchButton>(
        find.byType(GlitchButton),
      );
      expect(controls.map((button) => button.onPressed != null), [true, false]);
    });
  });
}
