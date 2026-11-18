// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_screen.dart';
import '../support/tv_add_harness.dart';
import '../support/tv_harness.dart';

// Adding a config on the television as K34 draws it, at 960x540 in the four
// themes: the ways to add (TV18), the typed link (TV20) and K7's step 2.2
// with Add holding the ring (TV21). The system keyboard over TV20 is Android
// TV's own and not drawn, so TV20's image shows the field above the empty half
// the keyboard covers.

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester) steps,
) {
  for (final variant in goldenTelevisionVariants.entries) {
    testWidgets('$name $label, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, variant: variant.value);
        await steps(tester);
        await settleTv(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tv_add_${name}_${variant.key}.png'),
        );
      });
    });
  }
}

void main() {
  setUpAll(loadAppFonts);

  // TV18: the D-pad on the first way.
  _frames('tv18', 'the ways to add', (tester) async {});

  // TV20: the field holds the focus with a link typed in it.
  _frames('tv20', 'type a link', (tester) async {
    await openTypeLink(tester);
    await enterLink(tester, tvAddedLink);
  });

  // TV21: the link read, Add holding the ring.
  _frames('tv21', 'step 2.2', (tester) async {
    await openTypeLink(tester);
    await enterLink(tester, tvAddedLink);
    await pressKeyboardDone(tester);
  });
}
