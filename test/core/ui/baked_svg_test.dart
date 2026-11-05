// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/baked_svg.dart';

import '../../support/captured_pixels.dart';

const _asset = 'assets/images/dog.svg';
const _color = Color(0xFFE5484D);
const _boxWidth = 88.0;
const _boxHeight = 100.0;
const _margin = 8.0;
const _devicePixelRatio = 1.0;

final _boundaryKey = GlobalKey();

Future<void> _pump(WidgetTester tester, Widget subject) async {
  tester.view
    ..physicalSize = const Size(400, 400)
    ..devicePixelRatio = _devicePixelRatio;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(devicePixelRatio: _devicePixelRatio),
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: _boundaryKey,
            child: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: Padding(
                padding: const EdgeInsets.all(_margin),
                child: SizedBox(
                  width: _boxWidth,
                  height: _boxHeight,
                  child: subject,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Rasterising and asset loading need a real event loop, which the harness
/// only gives inside runAsync.
Future<void> _letItLand(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  await tester.pump();
}

Future<CapturedPixels> _capture(WidgetTester tester) => capturePixels(
  tester,
  _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary,
);

Widget _vector(double grow, Color color) {
  final vector = SvgPicture.asset(
    _asset,
    width: _boxWidth,
    height: _boxHeight,
    fit: BoxFit.fitHeight,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
  if (grow == 0) return vector;
  return ImageFiltered(
    imageFilter: ui.ImageFilter.dilate(radiusX: grow, radiusY: grow),
    child: vector,
  );
}

/// How many pixels differ by more than the antialiased edge between the
/// vector and the image allows for.
int _differing(CapturedPixels a, CapturedPixels b) {
  var count = 0;
  for (var y = 0; y < a.height; y++) {
    for (var x = 0; x < a.width; x++) {
      final left = a.at(x, y);
      final right = b.at(x, y);
      final far =
          (left.r - right.r).abs() > 0.1 ||
          (left.g - right.g).abs() > 0.1 ||
          (left.b - right.b).abs() > 0.1;
      if (far) count++;
    }
  }
  return count;
}

void main() {
  for (final grow in [0.0, 2.0]) {
    testWidgets('draws the vector it replaces, grown by $grow', (tester) async {
      await _pump(tester, _vector(grow, _color));
      await _letItLand(tester);
      final vector = await _capture(tester);

      await _pump(
        tester,
        BakedSvg(
          assetPath: _asset,
          color: _color,
          grow: grow,
          fit: BoxFit.fitHeight,
        ),
      );
      await _letItLand(tester);
      expect(
        find.byType(SvgPicture),
        findsNothing,
        reason: 'the image never landed, so this compares the vector to itself',
      );
      final baked = await _capture(tester);

      final centre = vector.at(vector.width ~/ 2, vector.height ~/ 2);
      expect(centre.r, greaterThan(0.8));
      expect(
        _differing(vector, baked),
        lessThan(vector.width * vector.height * 0.01),
      );
    });
  }

  testWidgets('cuts the image again when the colour changes', (tester) async {
    const blue = Color(0xFF1E6BFF);
    Widget subject(Color color) =>
        BakedSvg(assetPath: _asset, color: color, fit: BoxFit.fitHeight);

    await _pump(tester, subject(_color));
    await _letItLand(tester);
    final first = await _capture(tester);

    await _pump(tester, subject(blue));
    await _letItLand(tester);
    final second = await _capture(tester);

    int inColor(CapturedPixels pixels, Color color) {
      var count = 0;
      for (var y = 0; y < pixels.height; y++) {
        for (var x = 0; x < pixels.width; x++) {
          if (pixels.at(x, y) == color) count++;
        }
      }
      return count;
    }

    expect(inColor(first, _color), greaterThan(500));
    expect(inColor(first, blue), 0);
    expect(inColor(second, blue), greaterThan(500));
    expect(inColor(second, _color), 0);
  });
}
