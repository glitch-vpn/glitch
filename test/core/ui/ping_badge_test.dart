// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/badges/ping_badge.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

Future<void> _pump(
  WidgetTester tester,
  int? milliseconds, {
  AppLocale locale = AppLocale.en,
}) => pumpScreen(
  tester,
  Center(child: PingBadge(milliseconds: milliseconds)),
  locale: locale,
);

/// The colour of the first run of the badge's text, which is the number.
Color? _numberColor(WidgetTester tester) {
  final text = tester.widget<Text>(find.byType(Text));
  return text.textSpan?.style?.color ?? text.style?.color;
}

void main() {
  setUpAll(loadAppFonts);

  group('the grades', () {
    test('end at 150 and 500', () {
      expect(PingGrade.forLatency(150), PingGrade.low);
      expect(PingGrade.forLatency(151), PingGrade.medium);
      expect(PingGrade.forLatency(500), PingGrade.medium);
      expect(PingGrade.forLatency(501), PingGrade.high);
    });

    test('read a server that was not measured as the worst', () {
      expect(PingGrade.forLatency(null), PingGrade.unknown);
      expect(PingGrade.forLatency(-1), PingGrade.unknown);
    });
  });

  testWidgets('draws a low ping green', (tester) async {
    await _pump(tester, 87);

    expect(
      _numberColor(tester),
      tester.element(find.byType(PingBadge)).tokens.colors.accentGreen,
    );
  });

  testWidgets('draws a slow ping in danger, not in the error pink', (
    tester,
  ) async {
    await _pump(tester, 720);

    final colors = tester.element(find.byType(PingBadge)).tokens.colors;
    expect(_numberColor(tester), colors.dangerFg);
    expect(_numberColor(tester), isNot(colors.accentPink));
  });

  testWidgets('says n/a in danger for a server never measured', (tester) async {
    await _pump(tester, null);

    expect(find.text(AppLocale.en.translations.ping.unavailable), findsOne);
    expect(
      _numberColor(tester),
      tester.element(find.byType(PingBadge)).tokens.colors.dangerFg,
    );
  });

  testWidgets('writes the unit in the language in force', (tester) async {
    await _pump(tester, 87, locale: AppLocale.ru);
    final russian = (await tester.runAsync(AppLocale.ru.build))!;

    expect(find.textContaining(russian.ping.unit), findsOneWidget);
  });
}
