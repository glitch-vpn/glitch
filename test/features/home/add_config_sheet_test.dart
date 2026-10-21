// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_sheet.dart';

import '../../support/pump_screen.dart';

Future<void> _pumpSheet(WidgetTester tester) => pumpScreen(
  tester,
  Material(
    child: SingleChildScrollView(
      child: AddConfigSheet(onSubmit: (_) async {}, onScanQr: () {}),
    ),
  ),
);

/// A golden shows the row's heights only as pixels nobody reads back: these
/// hold that every control of the paste row is one height.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('the paste, scan and clear controls are 40 high', (tester) async {
    await _pumpSheet(tester);

    final buttons = find.descendant(
      of: find.byType(AddConfigSheet),
      matching: find.byType(GlitchButton),
    );
    final heights = {
      for (final button in tester.widgetList(buttons).take(3))
        tester.getSize(find.byWidget(button)).height,
    };

    expect(heights, {40.0});
  });
}
