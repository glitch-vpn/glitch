// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/country_flag.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final globe = find.byWidgetPredicate(
    (widget) => widget is Icon && widget.icon == const AppIcons().globe,
  );

  GlitchMetrics metricsOf(WidgetTester tester) =>
      tester.element(find.byType(CountryFlag)).tokens.metrics;
  double scaleOf(WidgetTester tester) => metricsOf(tester).scale;

  testWidgets('a server without a country draws the public glyph, not a box', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Center(child: CountryFlag.row(countryCode: null)),
    );

    expect(globe, findsOneWidget);
    expect(find.byType(Image), findsNothing);
    final scale = scaleOf(tester);
    expect(
      tester.getSize(find.byType(CountryFlag)).width,
      CountryFlag.rowWidth * scale,
    );
    expect(
      tester.widget<Icon>(globe).size,
      metricsOf(tester).icon(CountryFlag.rowGlyphSize),
    );
  });

  testWidgets('the card slot draws the larger glyph in the wider slot', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Center(child: CountryFlag.card(countryCode: null)),
    );

    final scale = scaleOf(tester);
    expect(
      tester.widget<Icon>(globe).size,
      metricsOf(tester).icon(CountryFlag.cardGlyphSize),
    );
    expect(
      tester.getSize(find.byType(CountryFlag)).width,
      CountryFlag.cardWidth * scale,
    );
  });

  testWidgets('a server with a country draws its flag and no glyph', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Center(child: CountryFlag.row(countryCode: 'nl')),
    );

    expect(globe, findsNothing);
  });

  testWidgets('a code with no picture leaves the slot blank at its size', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Center(child: CountryFlag.card(countryCode: 'zz')),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(globe, findsNothing);
    expect(
      tester.getSize(find.byType(CountryFlag)).width,
      CountryFlag.cardWidth * metricsOf(tester).scale,
    );
  });
}
