// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/theme_variant.dart';

import 'pump_screen.dart';
import 'tv_harness.dart';

/// One golden of a design frame in each theme of [variants]: [pump] draws the
/// frame under Android, as a stick or a tablet runs it, and the image is
/// `goldens/<file>_<name>_<theme>.png` of the [subject] app. [settleDPad]
/// settles the frames the remote's last key started before the picture.
void goldenFrames({
  required String file,
  required String name,
  required String label,
  required Future<void> Function(WidgetTester tester, ThemeVariant variant)
  pump,
  Map<String, ThemeVariant> variants = goldenTelevisionVariants,
  Type subject = MaterialApp,
  bool settleDPad = false,
  TargetPlatform platform = TargetPlatform.android,
}) {
  for (final variant in variants.entries) {
    testWidgets('$name $label, ${variant.key}', (tester) async {
      await underPlatform(platform, () async {
        await pump(tester, variant.value);
        if (settleDPad) await settleTv(tester);
        await expectLater(
          find.byType(subject),
          matchesGoldenFile('goldens/${file}_${name}_${variant.key}.png'),
        );
      });
    });
  }
}
