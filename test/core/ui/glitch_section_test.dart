// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_section.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a section upper-cases its title over its rows', (tester) async {
    await pumpScreen(
      tester,
      const GlitchSection(
        title: 'Routing profile',
        children: [Text('first'), Text('second')],
      ),
    );

    expect(find.text('ROUTING PROFILE'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('first')).dy,
      greaterThan(tester.getBottomLeft(find.text('ROUTING PROFILE')).dy),
    );
    expect(
      tester.getTopLeft(find.text('second')).dy,
      greaterThan(tester.getBottomLeft(find.text('first')).dy),
    );
  });
}
