// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/inline_name_field.dart';

import '../support/pump_screen.dart';

// F2's rename · phone, SM11: the field takes the row and the cross and the
// check stand outside it, 16 apart and 16 from it. A golden cannot see the 48
// hit areas, which `test/core/ui/inline_name_field_test.dart` taps.
void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('inline rename mobile ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InlineNameField(
              initialValue: 'Home router',
              onSubmitted: (_) {},
              onCancelled: () {},
            ),
          ),
        ),
        mode: ShellMode.mobile,
        size: const Size(390, 80),
        variant: variant.value,
        tickersEnabled: true,
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 300));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/inline_rename_mobile_${variant.key}.png'),
      );
    });
  }
}
