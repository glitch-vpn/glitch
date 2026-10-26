// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch/glitch_animator.dart';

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

  testWidgets('the dog takes the width of its slot, with F4 padding', (
    tester,
  ) async {
    Future<Size> sizeAt(double? width) async {
      await pumpScreen(
        tester,
        Center(
          child: ConnectButton(
            phase: ConnectionPhase.disconnected,
            label: 'Connect',
            animate: false,
            mascotWidth: width ?? ConnectButton.defaultMascotWidth,
            onPressed: () {},
          ),
        ),
      );
      return tester.getSize(find.byType(ConnectButton));
    }

    final regular = await sizeAt(null);
    expect(regular.width, ConnectButton.defaultMascotWidth);
    expect(
      regular.height,
      closeTo(
        ConnectButton.defaultMascotWidth / ConnectButton.mascotAspect +
            2 * ConnectButton.verticalPadding,
        0.01,
      ),
    );

    const compactWidth = 151.9;
    final compact = await sizeAt(compactWidth);
    expect(compact.width, compactWidth);
    expect(
      compact.height,
      closeTo(
        compactWidth / ConnectButton.mascotAspect +
            2 * ConnectButton.compactVerticalPadding,
        0.01,
      ),
    );
  });

  group('the connected dog is drawn by the theme (F4)', () {
    Future<GlitchTokens> pumpConnected(
      WidgetTester tester,
      ThemeVariant variant,
    ) async {
      await pumpScreen(
        tester,
        Center(
          child: ConnectButton(
            phase: ConnectionPhase.connected,
            label: 'Disconnect',
            animate: false,
            mascotSeed: 11,
            onPressed: () {},
          ),
        ),
        variant: variant,
      );
      return tester.element(find.byType(ConnectButton)).tokens;
    }

    Finder ring() => find.descendant(
      of: find.byKey(const ValueKey('mascot-live')),
      matching: find.byType(ImageFiltered),
    );

    GlitchAnimator live(WidgetTester tester) =>
        tester.widget<GlitchAnimator>(find.byType(GlitchAnimator));

    testWidgets('dark: the live layer alone, in fg', (tester) async {
      final tokens = await pumpConnected(tester, ThemeVariant.dark);

      expect(live(tester).baseColor, tokens.colors.fg);
      expect(ring(), findsNothing);
    });

    for (final variant in [
      ThemeVariant.lightNeutral,
      ThemeVariant.lightRose,
      ThemeVariant.lightCyan,
    ]) {
      testWidgets('${variant.name}: a green dog and outline under it', (
        tester,
      ) async {
        final tokens = await pumpConnected(tester, variant);

        expect(live(tester).baseColor, tokens.colors.accentBgGreen);
        expect(ring(), findsOneWidget);
        final fills = tester.widgetList<SvgPicture>(
          find.descendant(
            of: find.byKey(const ValueKey('mascot-live')),
            matching: find.byType(SvgPicture),
          ),
        );
        expect(
          fills.map((picture) => picture.colorFilter),
          containsAll([
            ColorFilter.mode(tokens.colors.accentGreen, BlendMode.srcIn),
            ColorFilter.mode(tokens.colors.accentBgGreen, BlendMode.srcIn),
          ]),
        );
      });
    }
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
