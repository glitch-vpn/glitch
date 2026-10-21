// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_sheet.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

Future<void> _pumpSheet(WidgetTester tester) => pumpScreen(
  tester,
  Material(
    child: SingleChildScrollView(
      child: AddConfigSheet(onSubmit: (_) async {}, onScanQr: () {}),
    ),
  ),
);

/// A golden shows these only as pixels nobody reads back: the paste row's
/// controls share one height, and the config field shows its whole placeholder.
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

  testWidgets('the config field holds every line of its placeholder', (
    tester,
  ) async {
    await _pumpSheet(tester);

    final placeholder = AppLocale.en.translations.addConfig.placeholder;
    final lines = placeholder.split('\n').length;
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text(placeholder),
    );

    // F2's padding above and below the lines, then its reserved message line:
    // gap 4 and one line.
    const lineHeight = 20.0;
    expect(
      tester.getSize(find.byType(GlitchField)).height,
      2 * GlitchField.textVerticalPadding +
          lines * lineHeight +
          4 +
          GlitchField.messageHeight,
    );
    expect(paragraph.size.height, lines * lineHeight);
  });
}
