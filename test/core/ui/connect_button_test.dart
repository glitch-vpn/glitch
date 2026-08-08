// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/glyph_slot.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();

  Future<void> pump(
    WidgetTester tester, {
    ConnectionPhase phase = ConnectionPhase.disconnected,
  }) => pumpScreen(
    tester,
    Center(
      child: ConnectButton(
        phase: phase,
        label: 'Connect',
        animate: false,
        onPressed: () {},
      ),
    ),
  );

  double visor(WidgetTester tester) =>
      tester
          .widget<AnimatedOpacity>(
            find.descendant(
              of: find.byType(ConnectButton),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;

  testWidgets('the visor lights on press and clears on release', (
    tester,
  ) async {
    await pump(tester);
    expect(visor(tester), 0.0);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(ConnectButton)),
    );
    await tester.pumpAndSettle();
    expect(visor(tester), ConnectButton.pressedOverlay);

    await press.up();
    await tester.pumpAndSettle();
    expect(visor(tester), 0.0);
  });

  testWidgets('a press dragged off the button clears it', (tester) async {
    await pump(tester);

    final center = tester.getCenter(find.byType(ConnectButton));
    final press = await tester.startGesture(center);
    await tester.pumpAndSettle();
    expect(visor(tester), ConnectButton.pressedOverlay);

    await press.moveTo(center + const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(visor(tester), 0.0);

    await press.up();
    await tester.pumpAndSettle();
  });

  /// No golden renders the balancer variant of the server label, so the globe's
  /// two boxes are only visible to an assertion.
  testWidgets('the balancer globe takes its design box, not its em box', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Center(
        child: ConnectButton(
          phase: ConnectionPhase.disconnected,
          label: 'Connect',
          animate: false,
          selectedServer: SelectedServerLabel(name: 'Balancer', balancer: true),
        ),
      ),
    );
    final metrics = tester.element(find.byType(ConnectButton)).tokens.metrics;

    expect(
      tester.getSize(find.byType(GlyphSlot)),
      const Size(
        ConnectButton.balancerIconSize,
        ConnectButton.balancerIconSize,
      ),
    );
    expect(
      tester.getSize(find.byIcon(icons.globe)).width,
      metrics.icon(ConnectButton.balancerIconSize),
    );
  });

  testWidgets('a busy button takes neither hover nor press', (tester) async {
    await pump(tester, phase: ConnectionPhase.connecting);

    await hoverOver(tester, find.byType(ConnectButton));
    expect(visor(tester), 0.0);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(ConnectButton)),
    );
    await tester.pumpAndSettle();
    expect(visor(tester), 0.0);

    await press.up();
    await tester.pumpAndSettle();
  });
}
