// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';

Finder drawerTitled(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(GlitchDrawer));

/// How far the drawer has come, 0 to 1.
double drawerCome(WidgetTester tester, String title) {
  final panel = tester.getRect(drawerTitled(title));
  final window = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  return (window - panel.left) / panel.width;
}

/// The strength of each drawer's dimming that is up, the lowest first.
List<double> drawerDimmings(WidgetTester tester) => [
  for (final element
      in find
          .byWidgetPredicate(
            (widget) => widget is ColoredBox && _isOverlay(tester, widget),
          )
          .evaluate())
    element.findAncestorWidgetOfExactType<FadeTransition>()!.opacity.value,
];

bool _isOverlay(WidgetTester tester, ColoredBox box) =>
    box.color ==
    tester.element(find.byType(GlitchDrawer).first).tokens.colors.overlay;
