// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final controller = GlitchMenuController();
  final opened = <bool>[];

  Future<void> pump(WidgetTester tester) => pumpScreen(
    tester,
    Align(
      alignment: Alignment.topCenter,
      child: GlitchOptionsMenu(
        controller: controller,
        onOpenChanged: opened.add,
        items: [GlitchMenuItem(label: 'Rename', onSelected: () {})],
      ),
    ),
    tickersEnabled: true,
  );

  Rect panelRect(WidgetTester tester) => tester.getRect(
    find.ancestor(
      of: find.text('Rename'),
      matching: find.byType(GlitchMenuPanel),
    ),
  );

  setUp(opened.clear);

  testWidgets('opens from code with its right edge on the trigger, 4 below', (
    tester,
  ) async {
    await pump(tester);
    expect(controller.isAttached, isTrue);

    controller.open();
    await tester.pumpAndSettle();

    final trigger = tester.getRect(find.byType(GlitchOptionsMenu));
    final panel = panelRect(tester);
    expect(panel.top, trigger.bottom + 4);
    expect(panel.right, trigger.right);
  });

  testWidgets('a click on the trigger still puts the left edges flush', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    expect(
      panelRect(tester).left,
      tester.getRect(find.byType(GlitchOptionsMenu)).left,
    );
  });

  testWidgets('says when the panel opens and when it has closed', (
    tester,
  ) async {
    await pump(tester);

    controller.open();
    await tester.pumpAndSettle();
    expect(opened, [true]);

    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    expect(opened, [true, false]);
  });

  testWidgets('opening an open panel again does nothing', (tester) async {
    await pump(tester);

    controller.open();
    controller.open();
    await tester.pumpAndSettle();

    expect(opened, [true]);
  });
}
