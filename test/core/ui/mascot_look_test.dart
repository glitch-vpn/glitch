// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/baked_svg.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/connect_looks/mascot_look.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch/glitch_animator.dart';
import 'package:glitch/core/ui/glitch_loader.dart';
import 'package:glitch/core/ui/visor_focus_ring.dart';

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
        look: const MascotLook(),
        slotWidth: MascotLook.defaultWidth,
        animate: false,
        seed: 3,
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

  testWidgets("a keyboard's focus rings the visor in every phase", (
    tester,
  ) async {
    await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (final phase in ConnectionPhase.values) {
      await pump(tester, phase: phase);
      expect(find.byType(VisorFocusRing), findsOneWidget, reason: phase.name);
    }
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
            look: const MascotLook(),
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
            look: const MascotLook(),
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
            look: const MascotLook(),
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
          tester.widget<Text>(find.text('CONNECT')).style?.shadows;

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

    testWidgets('it plays over the loader while connecting', (tester) async {
      final node = await pumpWithRemote(
        tester,
        phase: ConnectionPhase.connecting,
      );
      expect(frameLayers(tester), 1);
      node.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(frameLayers(tester), greaterThan(1));
    });

    testWidgets('it never plays while disconnecting', (tester) async {
      final node = await pumpWithRemote(
        tester,
        phase: ConnectionPhase.disconnecting,
      );
      node.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(frameLayers(tester), 1);
    });
  });
  group('still (K40): nothing moves in any state and no ticker runs', () {
    Future<FocusNode> pumpStill(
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
            look: const MascotLook(),
            slotWidth: MascotLook.defaultWidth,
            still: true,
            remoteFocus: node,
            onPressed: () {},
          ),
        ),
        mode: mode,
        settle: false,
        tickersEnabled: true,
      );
      await tester.pump(const Duration(seconds: 1));
      return node;
    }

    int frameLayers(WidgetTester tester) =>
        tester
            .widgetList<BakedSvg>(find.byType(BakedSvg))
            .where((svg) => svg.assetPath == MascotLook.headsetOutlineAsset)
            .length;

    List<Shadow>? labelShadows(WidgetTester tester, String label) =>
        tester.widget<Text>(find.text(label)).style?.shadows;

    testWidgets('the connected dog holds one frame of its glitch', (
      tester,
    ) async {
      await pumpStill(tester, phase: ConnectionPhase.connected);

      expect(
        tester.widget<GlitchAnimator>(find.byType(GlitchAnimator)).heldFrame,
        same(MascotLook.stillFrame),
      );
      expect(MascotLook.stillFrame.activeSlices, isEmpty);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('the connecting loader stands at full height', (tester) async {
      await pumpStill(tester, phase: ConnectionPhase.connecting);
      final scale =
          tester.element(find.byType(ConnectButton)).tokens.metrics.scale;

      expect(
        tester.widget<GlitchLoader>(find.byType(GlitchLoader)).still,
        true,
      );
      final heights = tester
          .renderObjectList<RenderBox>(
            find.descendant(
              of: find.byType(GlitchLoader),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((bar) => bar.size.height);
      expect(heights, everyElement(GlitchLoader.designHeight * scale));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('a remote on the television holds the label glitch', (
      tester,
    ) async {
      final node = await pumpStill(tester);
      expect(labelShadows(tester, 'CONNECT'), isNull);

      node.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(labelShadows(tester, 'CONNECT'), hasLength(3));
      expect(frameLayers(tester), 1);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('a pointer on a desktop holds it too, and leaving clears it', (
      tester,
    ) async {
      await pumpStill(tester, mode: ShellMode.desktopAdvanced);

      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: Offset.zero);
      addTearDown(pointer.removePointer);
      await pointer.moveTo(tester.getCenter(find.byType(ConnectButton)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(labelShadows(tester, 'CONNECT'), hasLength(3));
      expect(frameLayers(tester), 1);
      expect(tester.binding.transientCallbackCount, 0);

      await pointer.moveTo(const Offset(1, 1));
      await tester.pump();
      expect(labelShadows(tester, 'CONNECT'), isNull);
    });
  });
}
