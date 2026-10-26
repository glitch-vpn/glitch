// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';

/// What a [RenderRepaintBoundary] painted, read back pixel by pixel: for a test
/// of a property a golden cannot assert to the exact pixel.
class CapturedPixels {
  CapturedPixels._(this.width, this.height, this._rgba);

  final int width;
  final int height;
  final ByteData _rgba;

  /// The pixel at [x], [y] in the boundary's own coordinates.
  Color at(int x, int y) {
    final offset = (y * width + x) * 4;
    return Color.fromARGB(
      _rgba.getUint8(offset + 3),
      _rgba.getUint8(offset),
      _rgba.getUint8(offset + 1),
      _rgba.getUint8(offset + 2),
    );
  }
}

Future<CapturedPixels> capturePixels(
  WidgetTester tester,
  RenderRepaintBoundary boundary,
) async {
  final image = await tester.runAsync(boundary.toImage);
  final rgba = await tester.runAsync(
    () => image!.toByteData(format: ImageByteFormat.rawRgba),
  );
  final captured = CapturedPixels._(image!.width, image.height, rgba!);
  image.dispose();
  return captured;
}
