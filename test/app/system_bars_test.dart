// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/system_bars.dart';

import '../support/pump_screen.dart';

void main() {
  goldenVariants.forEach((name, variant) {
    testWidgets('the navigation bar is transparent with icons for $name', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const GlitchNavigationBar(child: SizedBox.shrink()),
        variant: variant,
      );

      final style =
          tester
              .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
                find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
              )
              .value;

      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
      expect(style.statusBarColor, isNull);
      expect(
        style.systemNavigationBarIconBrightness,
        name == 'dark' ? Brightness.light : Brightness.dark,
      );
    });
  });
}
