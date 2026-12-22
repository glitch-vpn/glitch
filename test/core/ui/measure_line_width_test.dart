// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/measure_line_width.dart';

import '../../support/pump_screen.dart';

/// Counts the times a painter asks it for a size, which is once a layout.
class _CountingScaler extends TextScaler {
  final asked = <double>[];

  @override
  double scale(double fontSize) {
    asked.add(fontSize);
    return fontSize * 1.5;
  }

  @override
  double get textScaleFactor => 1.5;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a line is shaped once while its text, style, scale and locale '
      'stay', (tester) async {
    await pumpScreen(tester, const Material(child: Text('host')));
    final host = tester.element(find.text('host'));
    final scaler = _CountingScaler();
    late BuildContext context;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQuery.of(host).copyWith(textScaler: scaler),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (inner) {
              context = inner;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    const style = TextStyle(fontFamily: 'Fira Sans', fontSize: 12);

    final width = measureLineWidth(context, 'Connected', style);
    final asked = scaler.asked.length;
    expect(asked, greaterThan(0));
    expect(measureLineWidth(context, 'Connected', style), width);
    expect(scaler.asked, hasLength(asked));

    expect(
      measureLineWidth(context, 'Connected', style.copyWith(fontSize: 24)),
      greaterThan(width),
    );
    expect(measureLineWidth(context, 'Connecting…', style), isNot(width));
  });

  // Turkish has no fi ligature, so its line is wider.
  testWidgets('a line is measured in the language it is painted in', (
    tester,
  ) async {
    const text = 'fi fi fi fi fi fi fi fi';
    // Any letter spacing turns ligatures off.
    const style = TextStyle(
      fontFamily: 'Fira Sans',
      fontSize: 40,
      letterSpacing: 0,
    );
    Future<double> measured(Locale locale) async {
      await pumpScreen(
        tester,
        Material(
          child: Builder(
            builder:
                (context) => Localizations.override(
                  context: context,
                  locale: locale,
                  child: const UnconstrainedBox(
                    child: Text(text, style: style),
                  ),
                ),
          ),
        ),
        size: const Size(1200, 400),
      );
      final width = measureLineWidth(
        tester.element(find.text(text)),
        text,
        style,
      );
      expect(width, tester.getSize(find.text(text)).width.ceil());
      return width;
    }

    final english = await measured(const Locale('en'));
    expect(await measured(const Locale('tr')), greaterThan(english));
  });
}
