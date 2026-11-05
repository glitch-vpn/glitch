// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_screen.dart';
import '../support/split_tunneling_host.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      // Under Direct: Chrome ticked, Telegram held by the other list, and a
      // hand-typed package the listing lacks folded in.
      testWidgets('split tunneling ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await openSplitTunneling(
          tester,
          mode: shell.value,
          variant: variant.value,
        );

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/split_tunneling_${shell.key}_${variant.key}.png',
          ),
        );
      });
    }
  }
}
