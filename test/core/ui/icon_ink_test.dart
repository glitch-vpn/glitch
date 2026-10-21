// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_metrics.dart';
import 'package:glitch_vpn/core/theme/glitch_icons.g.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';

import '../../support/pump_screen.dart';

/// Figma sizes an icon by the artwork itself: a vector the design calls 18 tall
/// measures 18. A font glyph is sized by its em box instead, and Material
/// Symbols draw inside a smaller live area, so the same number renders visibly
/// smaller. This measures the painted ink so the correction is a number we
/// verified rather than one we assumed.
void main() {
  setUpAll(loadAppFonts);

  const boundary = Key('ink');
  const fontSize = 240.0;

  Future<Rect> inkBounds(
    WidgetTester tester,
    IconData icon, {
    double size = fontSize,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: boundary,
            child: Icon(icon, size: size, color: const Color(0xFFFFFFFF)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final render =
        tester.renderObject(find.byKey(boundary)) as RenderRepaintBoundary;
    final image = await tester.runAsync(() => render.toImage());
    final data = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
    );

    var minX = image!.width, minY = image.height, maxX = -1, maxY = -1;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final alpha = data!.getUint8((y * image.width + x) * 4 + 3);
        if (alpha < 8) continue;
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
      }
    }
    image.dispose();

    return Rect.fromLTRB(minX.toDouble(), minY.toDouble(), maxX + 1, maxY + 1);
  }

  /// The generated class holds no list of its glyphs, so the codepoints are
  /// read from its source, and the vectors the font was built from say how many
  /// there must be.
  List<IconData> fontGlyphs() {
    final declaration = RegExp(
      r'static const IconData (\w+) = IconData\(\s*0x([0-9a-fA-F]+)',
    );
    final source =
        File('lib/core/theme/glitch_icons.g.dart').readAsStringSync();
    final glyphs = [
      for (final match in declaration.allMatches(source))
        // A test is not tree-shaken, so a codepoint read at run time is safe.
        IconData(
          // ignore: non_const_argument_for_const_parameter
          int.parse(match.group(2)!, radix: 16),
          fontFamily: GlitchIcons.iconFontFamily,
        ),
    ];
    final vectors =
        Directory(
          'assets/icons_src',
        ).listSync().where((entry) => entry.path.endsWith('.svg')).length;
    expect(glyphs, hasLength(vectors));

    return glyphs;
  }

  testWidgets('every glyph in the font fills the em box by the same fraction', (
    tester,
  ) async {
    for (final icon in fontGlyphs()) {
      final bounds = await inkBounds(tester, icon);
      final longest =
          bounds.width > bounds.height ? bounds.width : bounds.height;

      expect(
        fontSize / longest,
        closeTo(GlitchMetrics.iconEmScale, 0.02),
        reason:
            'glyph 0x${icon.codePoint.toRadixString(16)} measures '
            '${bounds.width}x${bounds.height}',
      );
    }
  });

  testWidgets('a size taken from the design lands on that many pixels', (
    tester,
  ) async {
    // Measured well above a UI size: antialiasing spreads the ink by about a
    // pixel on each edge, which at 18 is the same order as the thing being
    // measured.
    const design = 120.0;
    const metrics = GlitchMetrics();

    final bounds = await inkBounds(
      tester,
      const AppIcons().settings,
      size: metrics.icon(design),
    );

    expect(bounds.height, closeTo(design, 1.5));
  });
}
