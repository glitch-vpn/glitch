// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/list_row_extent.dart';

void main() {
  const style = TextStyle(fontSize: 12, height: 16 / 12);
  const designHeight = 48.0;

  double extent(double scale, {int lines = 2}) => listRowExtent(
    designHeight: designHeight,
    textScaler: TextScaler.linear(scale),
    style: style,
    lines: lines,
    devicePixelRatio: 1,
  );

  test('text ×1.0 keeps the design height', () {
    expect(
      listRowExtent(
        designHeight: designHeight,
        textScaler: TextScaler.noScaling,
        style: style,
        lines: 2,
        devicePixelRatio: 1,
      ),
      designHeight,
    );
    expect(extent(1), designHeight);
  });

  test('the extent grows as the text scale grows', () {
    const scales = [1.0, 1.15, 1.3, 1.6, 2.0];
    final extents = [for (final scale in scales) extent(scale)];
    for (var index = 1; index < extents.length; index++) {
      expect(extents[index], greaterThan(extents[index - 1]));
    }
  });

  test('two lines grow by twice what one line grows', () {
    final one = extent(1.6, lines: 1) - designHeight;
    final two = extent(1.6, lines: 2) - designHeight;
    expect(two, one * 2);
  });
}
