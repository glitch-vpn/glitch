// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_typography.dart';
import 'package:glitch_vpn/core/ui/measure_line_width.dart';
import 'package:glitch_vpn/core/ui/text_row_extent.dart';

import '../../support/pump_screen.dart';

void main() {
  const designHeight = 48.0;
  const ratios = [1.0, 2.625, 3.0];
  const scales = [1.0, 1.15, 1.3, 1.6, 2.0];

  setUpAll(loadAppFonts);

  Future<BuildContext> pumpLine(
    WidgetTester tester, {
    required double scale,
    required double ratio,
    required TextStyle style,
  }) async {
    tester.view
      ..devicePixelRatio = ratio
      ..physicalSize = Size(400 * ratio, 200 * ratio);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Align(
            alignment: Alignment.topLeft,
            child: Text('Mg', style: style),
          ),
        ),
      ),
    );
    return tester.element(find.text('Mg'));
  }

  for (final ratio in ratios) {
    testWidgets('a line is a whole logical pixel at $ratio device pixels', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final style = const GlitchTypography().codeS;

      for (final scale in scales) {
        final context = await pumpLine(
          tester,
          scale: scale,
          ratio: ratio,
          style: style,
        );
        final painted = tester.getSize(find.text('Mg')).height;
        final measured = lineHeightOf(context, style);
        final line = (style.fontSize! * style.height! * scale).roundToDouble();
        final designLine = (style.fontSize! * style.height!).roundToDouble();
        expect(measured, painted);
        expect(measured, line);
        expect(
          textRowExtent(
            context: context,
            designHeight: designHeight,
            style: style,
            lines: 2,
          ),
          designHeight + 2 * (line - designLine),
        );
      }
    });
  }

  testWidgets('text ×1.0 keeps the design height at every pixel ratio', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const style = TextStyle(fontSize: 12, height: 16 / 12);

    for (final ratio in ratios) {
      final context = await pumpLine(
        tester,
        scale: 1,
        ratio: ratio,
        style: style,
      );
      expect(
        textRowExtent(
          context: context,
          designHeight: designHeight,
          style: style,
          lines: 2,
        ),
        designHeight,
      );
    }
  });

  testWidgets('the extent grows as the text scale grows', (tester) async {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const style = TextStyle(fontSize: 12, height: 16 / 12);
    final extents = <double>[];

    for (final scale in scales) {
      final context = await pumpLine(
        tester,
        scale: scale,
        ratio: 2.625,
        style: style,
      );
      extents.add(
        textRowExtent(
          context: context,
          designHeight: designHeight,
          style: style,
          lines: 2,
        ),
      );
    }

    for (var index = 1; index < extents.length; index++) {
      expect(extents[index], greaterThan(extents[index - 1]));
    }
  });

  testWidgets('two lines grow by twice what one line grows', (tester) async {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const style = TextStyle(fontSize: 12, height: 16 / 12);
    final context = await pumpLine(tester, scale: 1.6, ratio: 3, style: style);
    final one =
        textRowExtent(
          context: context,
          designHeight: designHeight,
          style: style,
          lines: 1,
        ) -
        designHeight;
    final two =
        textRowExtent(
          context: context,
          designHeight: designHeight,
          style: style,
          lines: 2,
        ) -
        designHeight;
    expect(two, one * 2);
  });
}
