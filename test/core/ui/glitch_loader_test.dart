// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_loader.dart';

import '../../support/pump_screen.dart';

Finder _bars() => find.descendant(
  of: find.byType(GlitchLoader),
  matching: find.byType(DecoratedBox),
);

List<double> _heights(WidgetTester tester) =>
    tester
        .renderObjectList<RenderBox>(_bars())
        .map((bar) => bar.size.height)
        .toList();

List<Rect> _rects(WidgetTester tester) =>
    _bars()
        .evaluate()
        .map((bar) => tester.getRect(find.byWidget(bar.widget)))
        .toList();

List<Matcher> _pose(double factor) => [
  for (final height in GlitchLoader.barHeights) closeTo(height * factor, 0.01),
];

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester, {
    double? height,
    GlitchLoaderAnchor anchor = GlitchLoaderAnchor.bottom,
    bool animating = false,
  }) => pumpScreen(
    tester,
    Center(child: GlitchLoader(height: height, anchor: anchor)),
    size: const Size(200, 200),
    settle: !animating,
    tickersEnabled: animating,
  );

  testWidgets('draws the design pose while its ticker is muted', (
    tester,
  ) async {
    await pump(tester);

    expect(_heights(tester), _pose(1));
    expect(
      tester.getSize(find.byType(GlitchLoader)).height,
      GlitchLoader.designHeight,
    );
  });

  testWidgets('scales the pose by the height it was given', (tester) async {
    const height = 14.0;
    await pump(tester, height: height);

    final factor = height / GlitchLoader.designHeight;
    expect(_heights(tester), _pose(factor));
    expect(tester.getSize(find.byType(GlitchLoader)).height, height);
    expect(
      tester.getSize(_bars().first).width,
      closeTo(GlitchLoader.barWidth * factor, 0.01),
    );
  });

  testWidgets('no frame of the animation reproduces the design pose', (
    tester,
  ) async {
    await pump(tester, animating: true);

    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(GlitchLoader.defaultDuration ~/ 8);
      final heights = _heights(tester);

      expect(heights, isNot(_pose(1)));
      for (final height in heights) {
        expect(height, greaterThanOrEqualTo(GlitchLoader.collapsedHeight));
        expect(height, lessThanOrEqualTo(GlitchLoader.designHeight));
      }
    }
  });

  testWidgets('stands the bars on one baseline by default', (tester) async {
    await pump(tester);

    final rects = _rects(tester);
    expect(rects.map((bar) => bar.bottom).toSet(), hasLength(1));
    expect(
      rects.first.bottom,
      tester.getRect(find.byType(GlitchLoader)).bottom,
    );
  });

  testWidgets('centres the bars on one line when anchored to centre', (
    tester,
  ) async {
    await pump(tester, anchor: GlitchLoaderAnchor.center);

    final rects = _rects(tester);
    expect(rects.map((bar) => bar.center.dy).toSet(), hasLength(1));
    expect(
      rects.first.center.dy,
      tester.getRect(find.byType(GlitchLoader)).center.dy,
    );
  });

  testWidgets('still stands every bar at full height and runs no ticker', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Center(child: GlitchLoader(still: true)),
      size: const Size(200, 200),
      settle: false,
      tickersEnabled: true,
    );
    await tester.pump(const Duration(seconds: 1));

    expect(_heights(tester), everyElement(GlitchLoader.designHeight));
    expect(tester.binding.transientCallbackCount, 0);
  });
}
