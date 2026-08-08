// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final items = [
    GlitchMenuItem(label: 'Rename', onSelected: () {}),
    GlitchMenuItem(label: 'Delete', onSelected: () {}),
  ];

  Widget at(Alignment alignment) =>
      Align(alignment: alignment, child: GlitchOptionsMenu(items: items));

  Rect menuRect(WidgetTester tester) => tester.getRect(
    find
        .descendant(
          of: find.byType(CustomSingleChildLayout),
          matching: find.byType(Material),
        )
        .first,
  );

  Future<Rect> openAndMeasure(WidgetTester tester) async {
    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();
    return tester.getRect(find.text('Rename').hitTestable());
  }

  testWidgets('an item is the design box plus its padding', (tester) async {
    await pumpScreen(tester, at(Alignment.topRight));
    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    final scale =
        tester.element(find.byType(GlitchOptionsMenu)).tokens.metrics.scale;

    expect(
      tester
          .getSize(
            find
                .ancestor(
                  of: find.text('Rename'),
                  matching: find.byType(InkWell),
                )
                .first,
          )
          .height,
      (GlitchOptionsMenu.itemHeight +
              GlitchOptionsMenu.itemVerticalPadding * 2) *
          scale,
    );
  });

  testWidgets('opens below a trigger that has room under it', (tester) async {
    await pumpScreen(tester, at(Alignment.topRight));

    final trigger = tester.getRect(find.byType(GlitchOptionsMenu));
    final menu = await openAndMeasure(tester);

    expect(menu.top, greaterThanOrEqualTo(trigger.bottom));
  });

  testWidgets('flips above a trigger at the bottom of the window', (
    tester,
  ) async {
    await pumpScreen(tester, at(Alignment.bottomRight));

    final trigger = tester.getRect(find.byType(GlitchOptionsMenu));
    final menu = await openAndMeasure(tester);

    expect(menu.bottom, lessThanOrEqualTo(trigger.top));
  });

  testWidgets('flips to the right of a trigger at the left edge', (
    tester,
  ) async {
    await pumpScreen(tester, at(const Alignment(-0.9, -1)));

    final trigger = tester.getRect(find.byType(GlitchOptionsMenu));
    expect(trigger.left, greaterThan(0));

    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    expect(menuRect(tester).left, trigger.left);
  });

  for (final corner
      in const {
        'bottom left': Alignment.bottomLeft,
        'top right': Alignment.topRight,
        'bottom right': Alignment.bottomRight,
        'top left': Alignment.topLeft,
      }.entries) {
    testWidgets('stays inside the window from the ${corner.key}', (
      tester,
    ) async {
      await pumpScreen(tester, at(corner.value));
      await tester.tap(find.byType(GlitchOptionsMenu));
      await tester.pumpAndSettle();

      final window = tester.view.physicalSize / tester.view.devicePixelRatio;
      final menu = menuRect(tester);

      expect(menu.left, greaterThanOrEqualTo(0));
      expect(menu.right, lessThanOrEqualTo(window.width));
      expect(menu.top, greaterThanOrEqualTo(0));
      expect(menu.bottom, lessThanOrEqualTo(window.height));
    });
  }
}
