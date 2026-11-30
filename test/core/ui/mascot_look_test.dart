// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/baked_svg.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/mascot_look.dart';
import 'package:glitch_vpn/data/live_session.dart';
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
        look: const MascotLook(label: 'Connect'),
        slotWidth: MascotLook.defaultWidth,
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
    expect(visor(tester), MascotLook.pressedOverlay);

    await press.up();
    await tester.pumpAndSettle();
    expect(visor(tester), 0.0);
  });

  testWidgets('a press dragged off the button clears it', (tester) async {
    await pump(tester);

    final center = tester.getCenter(find.byType(ConnectButton));
    final press = await tester.startGesture(center);
    await tester.pumpAndSettle();
    expect(visor(tester), MascotLook.pressedOverlay);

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
            look: const MascotLook(label: 'Connect'),
            animate: false,
            slotWidth: width ?? MascotLook.defaultWidth,
            onPressed: () {},
          ),
        ),
      );
      return tester.getSize(find.byType(ConnectButton));
    }

    final regular = await sizeAt(null);
    expect(regular.width, MascotLook.defaultWidth);
    expect(
      regular.height,
      closeTo(
        MascotLook.defaultWidth / MascotLook.aspect +
            2 * MascotLook.verticalPadding,
        0.01,
      ),
    );

    const compactWidth = 151.9;
    final compact = await sizeAt(compactWidth);
    expect(compact.width, compactWidth);
    expect(
      compact.height,
      closeTo(
        compactWidth / MascotLook.aspect +
            2 * MascotLook.compactVerticalPadding,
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
            look: const MascotLook(label: 'Disconnect'),
            slotWidth: MascotLook.defaultWidth,
            animate: false,
            seed: 11,
            onPressed: () {},
          ),
        ),
        variant: variant,
      );
      return tester.element(find.byType(ConnectButton)).tokens;
    }

    Finder dogs() => find.descendant(
      of: find.byKey(const ValueKey('mascot-live')),
      matching: find.byType(BakedSvg),
    );

    GlitchAnimator live(WidgetTester tester) =>
        tester.widget<GlitchAnimator>(find.byType(GlitchAnimator));

    testWidgets('dark: the live layer alone, in fg', (tester) async {
      final tokens = await pumpConnected(tester, ThemeVariant.dark);

      expect(live(tester).baseColor, tokens.colors.fg);
      expect(dogs(), findsNothing);
    });

    for (final variant in [
      ThemeVariant.lightNeutral,
      ThemeVariant.lightRose,
      ThemeVariant.lightCyan,
    ]) {
      testWidgets('${variant.name}: a green dog under it, with no outline', (
        tester,
      ) async {
        final tokens = await pumpConnected(tester, variant);

        expect(live(tester).baseColor, tokens.colors.accentBgGreen);
        final layers = tester.widgetList<BakedSvg>(dogs());
        expect(layers.map((svg) => svg.color), [tokens.colors.accentBgGreen]);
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

  group('F4 hover: the frame cycles and the label glitches once', () {
    Future<FocusNode> pumpWithRemote(
      WidgetTester tester, {
      ShellMode mode = ShellMode.television,
      ConnectionPhase phase = ConnectionPhase.disconnected,
    }) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpScreen(
        tester,
        Center(
          child: ConnectButton(
            phase: phase,
            look: const MascotLook(label: 'Connect'),
            slotWidth: MascotLook.defaultWidth,
            animate: false,
            remoteFocus: node,
            onPressed: () {},
          ),
        ),
        mode: mode,
        // The frame cycle repeats and never settles, and the test drives it.
        settle: false,
        tickersEnabled: true,
      );
      return node;
    }

    int frameLayers(WidgetTester tester) =>
        tester
            .widgetList<BakedSvg>(find.byType(BakedSvg))
            .where((svg) => svg.assetPath == MascotLook.headsetOutlineAsset)
            .length;

    testWidgets('the frame cycles while the focus stands, and rests after', (
      tester,
    ) async {
      final node = await pumpWithRemote(tester);
      expect(frameLayers(tester), 1);

      node.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(frameLayers(tester), greaterThan(1));

      node.unfocus();
      await tester.pump();
      expect(frameLayers(tester), 1);
    });

    testWidgets('the label glitches once as the focus arrives', (tester) async {
      final node = await pumpWithRemote(tester);
      List<Shadow>? shadows() =>
          tester.widget<Text>(find.text('Connect')).style?.shadows;

      expect(shadows(), isNull);
      node.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(shadows(), isNotEmpty);

      await tester.pump(MascotLook.labelGlitch);
      await tester.pump();
      expect(shadows(), isNull);
    });

    testWidgets('a pointer plays it on a desktop, and stops on leaving', (
      tester,
    ) async {
      await pumpWithRemote(tester, mode: ShellMode.desktopAdvanced);
      expect(frameLayers(tester), 1);

      // Not hoverOver: it settles, and the cycle never does.
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: Offset.zero);
      addTearDown(pointer.removePointer);
      await pointer.moveTo(tester.getCenter(find.byType(ConnectButton)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(frameLayers(tester), greaterThan(1));

      await pointer.moveTo(const Offset(1, 1));
      await tester.pump();
      expect(frameLayers(tester), 1);
    });

    testWidgets(
      'the focus of a remote on a tablet keeps the ring and nothing more',
      (tester) async {
        final node = await pumpWithRemote(
          tester,
          mode: ShellMode.desktopAdvanced,
        );
        node.requestFocus();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(frameLayers(tester), 1);
      },
    );

    testWidgets('it never plays while connecting', (tester) async {
      final node = await pumpWithRemote(
        tester,
        phase: ConnectionPhase.connecting,
      );
      node.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(frameLayers(tester), 1);
    });
  });
}
