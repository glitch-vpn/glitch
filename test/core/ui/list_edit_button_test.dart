// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/list_edit_button.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(WidgetTester tester, {required bool editing}) => pumpScreen(
    tester,
    Center(
      child: ListEditButton(
        editing: editing,
        editLabel: 'Edit',
        doneLabel: 'Done',
        onPressed: () {},
      ),
    ),
  );

  testWidgets('reads Edit, and Done while the mode lasts', (tester) async {
    await pump(tester, editing: false);
    expect(find.text('Edit'), findsOneWidget);

    await pump(tester, editing: true);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('is an F1 secondary compact', (tester) async {
    await pump(tester, editing: false);

    final button = tester.widget<GlitchButton>(find.byType(GlitchButton));
    expect(button.type, GlitchButtonType.secondary);
    expect(button.size, GlitchButtonSize.compact);
    expect(tester.getSize(find.byType(GlitchButton)).height, 32);
  });
}
