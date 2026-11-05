// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_interaction.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/core/ui/glitch_tap_target.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  GlitchInteraction? seen;
  final reader = Builder(
    builder: (context) {
      seen = GlitchInteraction.of(context);
      return const SizedBox(width: 120, height: 40);
    },
  );

  Future<void> hoverAndPress(WidgetTester tester, Finder target) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(target));
    await tester.pump();
    expect(seen?.hovered, isTrue);
    expect(seen?.pressed, isFalse);

    await mouse.down(tester.getCenter(target));
    await tester.pump();
    expect(seen?.pressed, isTrue);

    await mouse.up();
    await tester.pump();
    expect(seen?.pressed, isFalse);
  }

  testWidgets('a tap target tells the control inside it hover and press', (
    tester,
  ) async {
    seen = null;
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: GlitchTapTarget(onTap: () {}, child: reader),
      ),
    );

    await hoverAndPress(tester, find.byType(GlitchTapTarget));
  });

  testWidgets('a surface tells the control inside it hover and press', (
    tester,
  ) async {
    seen = null;
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: GlitchSurface(
          calm: Colors.black,
          onTap: () {},
          decoration: (fill, _) => BoxDecoration(color: fill),
          child: reader,
        ),
      ),
    );

    await hoverAndPress(tester, find.byType(GlitchSurface));
  });

  testWidgets('outside a surface the interaction is calm', (tester) async {
    seen = null;
    await pumpScreen(tester, reader);

    expect(seen, GlitchInteraction.calm);
  });
}
