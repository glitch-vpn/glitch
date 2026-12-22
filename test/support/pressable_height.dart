// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// How many pixels of the line down the middle of [control] press it, those a
/// hit area adds outside its own bounds with them.
int pressableHeight(WidgetTester tester, Finder control) {
  final ink = tester.renderObject(
    find.descendant(of: control, matching: find.byType(InkWell)),
  );
  final center = tester.getCenter(control);
  final screen =
      tester.view.physicalSize.height ~/ tester.view.devicePixelRatio;
  return [
    for (var y = 0; y < screen; y++)
      if (tester
          .hitTestOnBinding(Offset(center.dx, y + 0.5))
          .path
          .any((entry) => entry.target == ink))
        y,
  ].length;
}
