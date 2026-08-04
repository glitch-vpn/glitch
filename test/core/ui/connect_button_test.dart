import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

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
