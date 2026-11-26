// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/process_picker_host.dart';
import '../support/pump_screen.dart';

/// The Windows process picker in the split-tunnelling drawer on the advanced
/// shell: NP5 (Installed, a held name first), NP25 (a typed name offered) and
/// NP26 (Running).
void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets(
      // Design golden: NP5 goldens/process_picker_installed_advanced
      'process picker installed advanced ${variant.key}',
      (tester) async {
        await openWindowsSplitTunneling(tester, variant: variant.value);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/process_picker_installed_advanced_${variant.key}.png',
          ),
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      // Design golden: NP25 goldens/process_picker_typed_advanced
      'process picker typed advanced ${variant.key}',
      (tester) async {
        await openWindowsSplitTunneling(tester, variant: variant.value);
        await tester.enterText(find.byType(EditableText).first, 'curl.exe');
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/process_picker_typed_advanced_${variant.key}.png',
          ),
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      // Design golden: NP26 goldens/process_picker_running_advanced
      'process picker running advanced ${variant.key}',
      (tester) async {
        await openWindowsSplitTunneling(tester, variant: variant.value);
        await tester.tap(find.text('Running'));
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/process_picker_running_advanced_${variant.key}.png',
          ),
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );
  }
}
